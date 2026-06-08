import CryptoKit
import Foundation

private struct LuciEnvironment {
    var sessionId: String?
    var scriptName: String?
    var ubusPath: String?
    var diagnostic: String = ""

    var hasAnyValue: Bool {
        sessionId != nil || scriptName != nil || ubusPath != nil
    }
}

private struct LegacyRpcExecResult {
    var status: ReplyStatus
    var code: Int = 0
    var stdout: String = ""
    var stderr: String = ""
    var detail: String = ""

    func mapPayload(command: UbusCommand, transform: (LegacyRpcExecResult) -> JSONValue) -> UbusResult {
        guard status == .ok else {
            return UbusResult(status: status, detail: detail)
        }
        if code != 0, stdout.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let fallback = detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? "legacy /rpc/sys process.exec for \(command.objectName).\(command.method) exited with code \(code)."
                : detail
            let message = stderr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? fallback : stderr
            return UbusResult(status: .error, detail: message)
        }
        return UbusResult(status: .ok, json: [
            "jsonrpc": .string("2.0"),
            "id": .number(1),
            "result": .array([.number(0), transform(self)])
        ])
    }
}

private struct LegacyRpcError: Error {
    var status: ReplyStatus
    var message: String
}

final class OpenWrtClient {
    private let device: Device
    private let identity: Identity?
    private let session: URLSession
    private let delegate: SessionDelegate
    private var ubusSessionId: String?
    private var ubusAuthDetail = ""
    private var luciAuthDetail = ""
    private var luciScriptName = "/cgi-bin/luci"
    private var luciUbusPath = "/ubus/"

    init(device: Device, identity: Identity?, onCertificatePinned: @escaping (String) -> Void = { _ in }) {
        self.device = device
        self.identity = identity
        self.delegate = SessionDelegate(device: device, onCertificatePinned: onCertificatePinned)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 10
        configuration.timeoutIntervalForResource = 60
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        self.session = URLSession(configuration: configuration, delegate: delegate, delegateQueue: nil)
    }

    func checkConnectivity() async -> DeviceConnectivityResult {
        let baseURL = device.baseURLString()
        let luciURL = baseURL + "/cgi-bin/luci/"
        let baseProbe = await probeConnectivity(path: "/", timeoutSeconds: 6)

        guard baseProbe.error == nil else {
            return DeviceConnectivityResult(
                baseURL: baseURL,
                baseStatusCode: baseProbe.statusCode,
                baseError: baseProbe.error,
                luciURL: luciURL,
                luciStatusCode: nil,
                luciError: "Skipped because the target web page was not reachable.",
                status: baseProbe.status,
                luciDetected: false,
                message: "Could not reach the target web page."
            )
        }

        let luciProbe = await probeConnectivity(path: "/cgi-bin/luci/", timeoutSeconds: 6)
        let luciStatusCode = luciProbe.statusCode
        let luciDetected = luciProbe.error == nil
            && ([200, 302, 401, 403].contains(luciStatusCode ?? -1)
                || luciProbe.body.localizedCaseInsensitiveContains("LuCI")
                || luciProbe.body.localizedCaseInsensitiveContains("OpenWrt"))
        let message: String
        let status: ReplyStatus
        if luciDetected {
            message = "Web server reachable. LuCI was found at /cgi-bin/luci/."
            status = .ok
        } else if let error = luciProbe.error {
            message = "Web server reachable, but the LuCI page could not be reached: \(error)"
            status = luciProbe.status
        } else if luciStatusCode == 404 {
            message = "Web server reachable, but /cgi-bin/luci/ returned 404."
            status = .notFound
        } else {
            message = "Web server reachable, but LuCI was not detected at /cgi-bin/luci/."
            status = .notFound
        }

        return DeviceConnectivityResult(
            baseURL: baseURL,
            baseStatusCode: baseProbe.statusCode,
            baseError: nil,
            luciURL: luciURL,
            luciStatusCode: luciStatusCode,
            luciError: luciProbe.error,
            status: status,
            luciDetected: luciDetected,
            message: message
        )
    }

    private func probeConnectivity(path: String, timeoutSeconds: Int) async -> (statusCode: Int?, body: String, error: String?, status: ReplyStatus) {
        do {
            let response = try await probe(path: path, timeoutSeconds: timeoutSeconds)
            return (response.statusCode, response.body, nil, .ok)
        } catch let error as URLError {
            return (nil, "", diagnostic(for: error), status(for: error).status)
        } catch {
            return (nil, "", error.localizedDescription, .error)
        }
    }

    private func diagnostic(for error: URLError) -> String {
        var parts = [
            "\(error.code) (\(error.code.rawValue))",
            error.localizedDescription
        ]
        if let failureURL = error.failureURLString, !failureURL.isEmpty {
            parts.append("URL: \(failureURL)")
        }
        let nsError = error as NSError
        if let underlying = nsError.userInfo[NSUnderlyingErrorKey] as? NSError,
           !underlying.localizedDescription.isEmpty {
            parts.append("Underlying: \(underlying.localizedDescription)")
        }
        return parts.joined(separator: " - ")
    }

    func authenticate() async -> AuthResult {
        do {
            var request = try request(path: "/cgi-bin/luci/")
            request.httpMethod = "POST"
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            request.httpBody = formBody([
                "luci_username": identity?.username ?? "",
                "luci_password": identity?.password ?? ""
            ])
            let (_, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { return AuthResult(status: .error) }
            guard http.statusCode == 302 else { return AuthResult(status: .forbidden) }

            let sessionId = luciSessionCookie(from: http)

            if let sessionId, !sessionId.isEmpty {
                ubusSessionId = await authenticateUbusSession()
                let environment = await luciEnvironment(
                    cookieSessionId: sessionId,
                    redirectLocation: headerValue(http, "Location"),
                    loginCookieNames: luciSessionCookieNames(from: http)
                )
                if let scriptName = environment.scriptName?.ifBlank(nil) {
                    luciScriptName = scriptName
                }
                if let ubusPath = environment.ubusPath?.ifBlank(nil) {
                    luciUbusPath = ubusPath
                }
                luciAuthDetail = environment.diagnostic
                let pageSessionId = environment.sessionId ?? ""
                return AuthResult(status: .ok, session: pageSessionId.isEmpty ? sessionId : pageSessionId)
            }
            luciAuthDetail = "LuCI login did not return a sysauth cookie."
            return AuthResult(status: .forbidden)
        } catch let error as URLError {
            luciAuthDetail = "LuCI login failed: \(diagnostic(for: error))"
            return status(for: error)
        } catch {
            luciAuthDetail = "LuCI login failed: \(error.localizedDescription)"
            return AuthResult(status: .error)
        }
    }

    private func authenticateUbusSession() async -> String? {
        do {
            var request = try request(path: "/ubus/", timeoutSeconds: 10)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            let body: [String: Any] = [
                "jsonrpc": "2.0",
                "id": 1,
                "method": "call",
                "params": [
                    "00000000000000000000000000000000",
                    "session",
                    "login",
                    [
                        "username": identity?.username ?? "",
                        "password": identity?.password ?? ""
                    ]
                ]
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                ubusAuthDetail = "ubus session.login failed: no HTTP response."
                return nil
            }
            guard http.statusCode == 200 else {
                let body = String(data: data, encoding: .utf8) ?? ""
                ubusAuthDetail = "ubus session.login failed: HTTP \(http.statusCode): \(body.truncatedForDiagnostic)"
                return nil
            }
            guard let raw = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                let body = String(data: data, encoding: .utf8) ?? ""
                ubusAuthDetail = "ubus session.login failed: response was not JSON: \(body.truncatedForDiagnostic)"
                return nil
            }
            let json = JSONValue(any: raw).objectValue ?? [:]
            if let error = json["error"]?.objectValue {
                let code = error["code"]?.intValue.map(String.init) ?? "unknown"
                let message = error["message"]?.stringValue ?? "Unknown JSON-RPC error"
                ubusAuthDetail = "ubus session.login failed with JSON-RPC error \(code): \(message)."
                return nil
            }
            guard let result = json["result"]?.arrayValue,
                  result.first?.intValue == 0,
                  result.count > 1,
                  let sessionId = result[1].objectValue?["ubus_rpc_session"]?.stringValue,
                  !sessionId.isEmpty else {
                ubusAuthDetail = "ubus session.login did not return ubus_rpc_session: \(JSONValue.object(json).prettyPrinted.truncatedForDiagnostic)"
                return nil
            }
            ubusAuthDetail = "ubus session.login succeeded."
            return sessionId
        } catch {
            ubusAuthDetail = "ubus session.login failed: \(error.localizedDescription)"
            return nil
        }
    }

    private func luciEnvironment(cookieSessionId: String, redirectLocation: String, loginCookieNames: [String]) async -> LuciEnvironment {
        var diagnostics: [String] = []
        var paths: [String] = []
        if let redirectPath = luciPath(fromRedirectLocation: redirectLocation), !redirectPath.isEmpty {
            paths.append(redirectPath)
        }
        paths.append(contentsOf: [
            "/cgi-bin/luci/admin/status/overview",
            "/cgi-bin/luci/admin/status",
            "/cgi-bin/luci/"
        ])

        for path in paths.removingDuplicates() {
            do {
                var request = try request(path: path, timeoutSeconds: 10)
                request.httpMethod = "GET"
                request.setValue(luciCookieHeader(cookieSessionId), forHTTPHeaderField: "Cookie")
                request.setValue("text/html,application/xhtml+xml,*/*", forHTTPHeaderField: "Accept")
                let (data, response) = try await session.data(for: request)
                guard let http = response as? HTTPURLResponse else {
                    diagnostics.append("\(path): no HTTP response")
                    continue
                }
                guard http.statusCode == 200 else {
                    diagnostics.append("\(path): HTTP \(http.statusCode)")
                    continue
                }
                let html = String(data: data, encoding: .utf8) ?? ""
                let environment = parseLuciEnvironment(html)
                if environment.hasAnyValue {
                    let sessionMessage = environment.sessionId?.isEmpty == false
                        ? "LuCI page sessionid found."
                        : "LuCI page sessionid was not found; using login cookie session."
                    let scriptMessage = environment.scriptName.map { "scriptname=\($0)" } ?? "scriptname unavailable"
                    let ubusMessage = environment.ubusPath.map { "ubuspath=\($0)" } ?? "ubuspath unavailable"
                    let loginMessage = luciLoginDiagnostic(redirectLocation: redirectLocation, cookieNames: loginCookieNames)
                    return LuciEnvironment(
                        sessionId: environment.sessionId,
                        scriptName: environment.scriptName,
                        ubusPath: environment.ubusPath,
                        diagnostic: "\(sessionMessage) LuCI environment loaded from \(path); \(scriptMessage); \(ubusMessage). \(loginMessage)"
                    )
                }
                diagnostics.append(luciPageProbeDiagnostic(path: path, response: http, html: html))
            } catch {
                diagnostics.append("\(path): \(error.localizedDescription)")
                continue
            }
        }
        let loginMessage = luciLoginDiagnostic(redirectLocation: redirectLocation, cookieNames: loginCookieNames)
        return LuciEnvironment(
            diagnostic: "LuCI page sessionid was not found; using login cookie session. \(loginMessage) Environment probes: \(diagnostics.joined(separator: "; "))"
        )
    }

    func callUbus(_ sessionId: String, commands: [UbusCommand], timeoutSeconds: Int = 3) async -> [UbusResult] {
        let attempts = ubusAttempts(luciSessionId: sessionId)
        var lastResults: [UbusResult] = []
        var diagnostics: [String] = []
        for attempt in attempts {
            let results = await callUbus(
                sessionId,
                rpcSessionId: attempt.rpcSessionId,
                commands: commands,
                path: attempt.path,
                label: attempt.label,
                appendCommandPath: attempt.appendCommandPath,
                timeoutSeconds: timeoutSeconds
            )
            let retryable = results.allSatisfy { $0.isRetryableUbusEndpointFailure }
                || (attempt.path == "/ubus/" && results.contains { $0.isRetryableUbusEndpointFailure })
            if !retryable {
                return results
            }
            diagnostics.append(contentsOf: results.compactMap { result in
                result.detail.isEmpty ? nil : "\(attempt.label): \(result.detail)"
            })
            lastResults = results
        }
        let cgiExecResults = await callUbusViaCgiExec(sessionId: sessionId, commands: commands, timeoutSeconds: timeoutSeconds)
        if hasCompleteSuccess(cgiExecResults, commandCount: commands.count) {
            return cgiExecResults
        }
        diagnostics.append(contentsOf: cgiExecResults.compactMap { result in
            result.detail.isEmpty ? nil : "legacy cgi-exec ubus: \(result.detail)"
        })
        let legacyRpcResults = await callUbusViaLegacyRpc(sessionId: sessionId, commands: commands, timeoutSeconds: timeoutSeconds)
        if hasCompleteSuccess(legacyRpcResults, commandCount: commands.count) {
            return legacyRpcResults
        }
        diagnostics.append(contentsOf: legacyRpcResults.compactMap { result in
            result.detail.isEmpty ? nil : "legacy /rpc/sys: \(result.detail)"
        })
        let legacyOverviewResults = await callUbusViaLegacyOverviewStatus(sessionId: sessionId, commands: commands, timeoutSeconds: timeoutSeconds)
        if legacyOverviewResults.contains(where: { $0.status == .ok }) {
            return legacyOverviewResults
        }
        diagnostics.append(contentsOf: legacyOverviewResults.compactMap { result in
            result.detail.isEmpty ? nil : "LuCI legacy overview status: \(result.detail)"
        })
        let htmlResults = await callUbusViaLuciHtml(sessionId: sessionId, commands: commands, timeoutSeconds: timeoutSeconds)
        if htmlResults.contains(where: { $0.status == .ok }) {
            return htmlResults
        }
        diagnostics.append(contentsOf: htmlResults.compactMap { result in
            result.detail.isEmpty ? nil : "LuCI HTML overview: \(result.detail)"
        })
        lastResults = legacyRpcResults.isEmpty ? cgiExecResults : legacyRpcResults
        if !diagnostics.isEmpty {
            return [UbusResult(status: lastResults.first?.status ?? .error, detail: diagnostics.joined(separator: "\n\n"))]
        }
        return lastResults.isEmpty ? [UbusResult(status: .notFound, detail: "No ubus endpoint found.")] : lastResults
    }

    private func hasCompleteSuccess(_ results: [UbusResult], commandCount: Int) -> Bool {
        results.count == commandCount && results.allSatisfy { $0.status == .ok }
    }

    private func ubusAttempts(luciSessionId: String) -> [(path: String, rpcSessionId: String, label: String, appendCommandPath: Bool)] {
        var attempts: [(path: String, rpcSessionId: String, label: String, appendCommandPath: Bool)] = []
        if !luciUbusPath.isEmpty {
            attempts.append((luciUbusPath, luciSessionId, "LuCI env ubuspath session", false))
        }
        let adminUbusPath = normalizedLuciScriptName() + "/admin/ubus"
        attempts.append(contentsOf: [
            (path: adminUbusPath, rpcSessionId: luciSessionId, label: "LuCI rpc.js session", appendCommandPath: true),
            (path: adminUbusPath, rpcSessionId: "00000000000000000000000000000000", label: "LuCI rpc.js anonymous bridge", appendCommandPath: true),
            (path: adminUbusPath, rpcSessionId: luciSessionId, label: "LuCI admin/ubus session", appendCommandPath: false),
            (path: adminUbusPath, rpcSessionId: "00000000000000000000000000000000", label: "LuCI admin/ubus anonymous bridge", appendCommandPath: false)
        ])
        if let ubusSessionId, !ubusSessionId.isEmpty {
            attempts.append(("/ubus/", ubusSessionId, "direct ubus session.login", false))
        }
        attempts.append(("/ubus/", luciSessionId, "direct LuCI session cookie", false))
        return attempts
    }

    private func callUbus(
        _ sessionId: String,
        rpcSessionId: String,
        commands: [UbusCommand],
        path: String,
        label: String,
        appendCommandPath: Bool,
        timeoutSeconds: Int
    ) async -> [UbusResult] {
        do {
            let rpcPath = appendCommandPath ? path + luciRpcPathSuffix(commands) : path
            var request = try request(path: rpcPath, timeoutSeconds: timeoutSeconds)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
            let array = commands.enumerated().map { index, command -> [String: Any] in
                [
                    "jsonrpc": "2.0",
                    "id": index + 1,
                    "method": "call",
                    "params": [
                        rpcSessionId,
                        command.objectName,
                        command.method,
                        command.params.mapValues { $0.anyValue }
                    ]
                ]
            }
            request.httpBody = try JSONSerialization.data(withJSONObject: array)
            let (data, response) = try await session.data(for: request)
            let bodyText = String(data: data, encoding: .utf8) ?? ""
            guard let http = response as? HTTPURLResponse else {
                return [UbusResult(status: .error, detail: "No HTTP response from \(path).")]
            }
            switch http.statusCode {
            case 200:
                let object = try JSONSerialization.jsonObject(with: data)
                let raw: [[String: Any]]
                if let array = object as? [[String: Any]] {
                    raw = array
                } else if let dictionary = object as? [String: Any] {
                    raw = [dictionary]
                } else {
                    return [UbusResult(status: .error, detail: "HTTP 200 from \(rpcPath), but the response was not a JSON-RPC frame: \(bodyText.truncatedForDiagnostic)")]
                }
                return commands.indices.map { idx in
                    let item = raw.first { ($0["id"] as? Int) == idx + 1 }
                    guard let item else {
                        return UbusResult(status: .error, detail: "Missing JSON-RPC result for command \(idx + 1): \(commands[idx].objectName).\(commands[idx].method)")
                    }
                    let json = JSONValue(any: item).objectValue ?? [:]
                    if let error = json["error"]?.objectValue {
                        let code = error["code"]?.intValue.map(String.init) ?? "unknown"
                        let message = error["message"]?.stringValue ?? "Unknown JSON-RPC error"
                        return UbusResult(
                            status: .error,
                            json: json,
                            detail: "ubus command \(commands[idx].objectName).\(commands[idx].method) failed using \(label) at \(rpcPath) with JSON-RPC error \(code): \(message).\n\(luciAuthDetail)\n\(ubusAuthDetail)"
                        )
                    }
                    let result = UbusResult(status: .ok, json: json)
                    if let code = result.resultCode, code != 0 {
                        return UbusResult(
                            status: .error,
                            json: json,
                            detail: "ubus command \(commands[idx].objectName).\(commands[idx].method) returned code \(code) using \(label) at \(rpcPath).\n\(luciAuthDetail)\n\(ubusAuthDetail)"
                        )
                    }
                    return result
                }
            case 403:
                return [UbusResult(status: .forbidden, detail: "HTTP 403 from \(rpcPath).")]
            case 404:
                return [UbusResult(status: .notFound, detail: "HTTP 404 from \(rpcPath).")]
            default:
                return [UbusResult(status: .error, detail: "HTTP \(http.statusCode) from \(rpcPath): \(bodyText.truncatedForDiagnostic)")]
            }
        } catch let error as URLError {
            return [UbusResult(status: status(for: error).status, detail: diagnostic(for: error))]
        } catch {
            return [UbusResult(status: .error, detail: error.localizedDescription)]
        }
    }

    private func callUbusViaCgiExec(sessionId: String, commands: [UbusCommand], timeoutSeconds: Int) async -> [UbusResult] {
        guard !commands.isEmpty else { return [] }

        var results: [UbusResult] = []
        for command in commands {
            let commandLine: String
            let responsePayload: (String) -> JSONValue?

            if let fileRead = cgiExecFileReadCommand(command) {
                commandLine = fileRead
                responsePayload = { .object(["data": .string($0)]) }
            } else if let fileExec = cgiExecFileExecCommand(command) {
                commandLine = fileExec
                responsePayload = { .object(["stdout": .string($0), "stderr": .string("")]) }
            } else if let ubusExec = cgiExecUbusCommand(command) {
                commandLine = ubusExec
                responsePayload = { [self] in self.parseJSON($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
            } else {
                results.append(UbusResult(
                    status: .error,
                    detail: "Cannot encode legacy cgi-exec command for \(command.objectName).\(command.method)."
                ))
                continue
            }

            do {
                var request = try request(path: "/cgi-bin/cgi-exec", timeoutSeconds: max(timeoutSeconds, 10))
                request.httpMethod = "POST"
                request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
                request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
                request.setValue("text/plain,*/*", forHTTPHeaderField: "Accept")
                request.httpBody = formBody([
                    "sessionid": sessionId,
                    "command": commandLine,
                    "stderr": "1"
                ])

                let (data, response) = try await session.data(for: request)
                let text = String(data: data, encoding: .utf8) ?? ""
                guard let http = response as? HTTPURLResponse else {
                    results.append(UbusResult(status: .error, detail: "No HTTP response from /cgi-bin/cgi-exec."))
                    continue
                }
                guard http.statusCode == 200 else {
                    results.append(UbusResult(
                        status: http.statusCode == 404 ? .notFound : .error,
                        detail: "HTTP \(http.statusCode) from /cgi-bin/cgi-exec while running \(command.objectName).\(command.method): \(text.truncatedForDiagnostic)"
                    ))
                    continue
                }

                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard let payload = responsePayload(text) else {
                    results.append(UbusResult(
                        status: .error,
                        detail: "cgi-exec command \(command.objectName).\(command.method) did not return usable data: \(trimmed.truncatedForDiagnostic)"
                    ))
                    continue
                }

                results.append(UbusResult(status: .ok, json: [
                    "jsonrpc": .string("2.0"),
                    "id": .number(Double(results.count + 1)),
                    "result": .array([.number(0), payload])
                ]))
            } catch let error as URLError {
                results.append(UbusResult(status: status(for: error).status, detail: diagnostic(for: error)))
            } catch {
                results.append(UbusResult(status: .error, detail: error.localizedDescription))
            }
        }
        return results
    }

    private func cgiExecUbusCommand(_ command: UbusCommand) -> String? {
        let params = command.params.mapValues { $0.anyValue }
        guard JSONSerialization.isValidJSONObject(params),
              let data = try? JSONSerialization.data(withJSONObject: params, options: [.sortedKeys]),
              let jsonText = String(data: data, encoding: .utf8) else {
            return nil
        }
        let arguments = [
            "call",
            command.objectName,
            command.method,
            jsonText
        ].map { $0.shellSingleQuoted }.joined(separator: " ")
        return "if command -v ubus >/dev/null 2>&1; then ubus \(arguments); elif [ -x /bin/ubus ]; then /bin/ubus \(arguments); else /sbin/ubus \(arguments); fi"
    }

    private func cgiExecFileReadCommand(_ command: UbusCommand) -> String? {
        guard command.objectName == "file", command.method == "read",
              let path = command.params["path"]?.stringValue, !path.isEmpty else {
            return nil
        }
        return "/bin/cat \(path.shellSingleQuoted) 2>/dev/null || cat \(path.shellSingleQuoted)"
    }

    private func cgiExecFileExecCommand(_ command: UbusCommand) -> String? {
        guard command.objectName == "file", command.method == "exec",
              let executable = command.params["command"]?.stringValue, !executable.isEmpty else {
            return nil
        }
        let params = command.params["params"]?.arrayValue?.compactMap(\.stringValue) ?? []
        return ([executable] + params)
            .map { $0.shellSingleQuoted }
            .joined(separator: " ")
    }

    private func callUbusViaLegacyRpc(sessionId: String, commands: [UbusCommand], timeoutSeconds: Int) async -> [UbusResult] {
        guard !commands.isEmpty else { return [] }

        var results: [UbusResult] = []
        for command in commands {
            let result = await legacyRpcResult(sessionId: sessionId, command: command, timeoutSeconds: timeoutSeconds)
            results.append(result)
        }
        return results
    }

    private func legacyRpcResult(sessionId: String, command: UbusCommand, timeoutSeconds: Int) async -> UbusResult {
        if command.objectName == "file", command.method == "read",
           let path = command.params["path"]?.stringValue, !path.isEmpty {
            let exec = await legacyRpcProcessExec(sessionId: sessionId, arguments: ["/bin/cat", path], timeoutSeconds: timeoutSeconds)
            return exec.mapPayload(command: command) { .object(["data": .string($0.stdout)]) }
        }

        if command.objectName == "file", command.method == "exec",
           let executable = command.params["command"]?.stringValue, !executable.isEmpty {
            let params = command.params["params"]?.arrayValue?.compactMap(\.stringValue) ?? []
            let exec = await legacyRpcProcessExec(sessionId: sessionId, arguments: [executable] + params, timeoutSeconds: timeoutSeconds)
            return exec.mapPayload(command: command) { .object(["stdout": .string($0.stdout), "stderr": .string($0.stderr)]) }
        }

        if command.objectName == "uci", command.method == "get",
           let config = command.params["config"]?.stringValue, !config.isEmpty {
            return await legacyRpcUciGet(sessionId: sessionId, config: config, command: command, timeoutSeconds: timeoutSeconds)
        }

        if let ubus = cgiExecUbusCommand(command) {
            let exec = await legacyRpcProcessExec(sessionId: sessionId, arguments: ["/bin/sh", "-c", ubus], timeoutSeconds: max(timeoutSeconds, 10))
            if exec.status == .ok, let payload = parseJSON(exec.stdout.trimmingCharacters(in: .whitespacesAndNewlines)) {
                return legacyWrappedResult(payload)
            }
            if let synthesized = await legacySynthesizedResult(sessionId: sessionId, command: command, failedExec: exec, timeoutSeconds: timeoutSeconds) {
                return synthesized
            }
            return UbusResult(
                status: exec.status,
                detail: exec.detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? "legacy /rpc/sys process.exec for \(command.objectName).\(command.method) did not return JSON: \([exec.stdout, exec.stderr].filter { !$0.isEmpty }.joined(separator: "\n").truncatedForDiagnostic)"
                    : exec.detail
            )
        }

        return UbusResult(status: .notFound, detail: "No legacy /rpc/sys mapping for \(command.objectName).\(command.method).")
    }

    private func legacySynthesizedResult(sessionId: String, command: UbusCommand, failedExec: LegacyRpcExecResult, timeoutSeconds: Int) async -> UbusResult? {
        switch (command.objectName, command.method) {
        case ("system", "info"):
            let exec = await legacyRpcProcessExec(sessionId: sessionId, arguments: ["/bin/sh", "-c", legacySystemInfoScript], timeoutSeconds: timeoutSeconds)
            return exec.mapPayload(command: command) { legacySystemInfoPayload($0.stdout) }
        case ("system", "board"):
            let exec = await legacyRpcProcessExec(sessionId: sessionId, arguments: ["/bin/sh", "-c", legacySystemBoardScript], timeoutSeconds: timeoutSeconds)
            return exec.mapPayload(command: command) { legacySystemBoardPayload($0.stdout) }
        case ("luci", "getUnixtime"):
            let exec = await legacyRpcProcessExec(sessionId: sessionId, arguments: ["/bin/date", "+%s"], timeoutSeconds: timeoutSeconds)
            return exec.mapPayload(command: command) { .number(Double($0.stdout.trimmingCharacters(in: .whitespacesAndNewlines)) ?? Date().timeIntervalSince1970) }
        case ("luci", "getVersion"):
            return legacyWrappedResult(.object([:]))
        case ("luci", "getMountPoints"), ("luci", "getBuiltinEthernetPorts"), ("luci", "getOdhcp6cStats"):
            return legacyWrappedResult(.array([]))
        case ("luci-rpc", "getDHCPLeases"):
            let exec = await legacyRpcProcessExec(sessionId: sessionId, arguments: ["/bin/sh", "-c", "cat /tmp/dhcp.leases /var/dhcp.leases 2>/dev/null"], timeoutSeconds: timeoutSeconds)
            return exec.mapPayload(command: command) { legacyDhcpLeasesPayload($0.stdout) }
        case ("luci-rpc", "getHostHints"):
            return await legacyRpcSysCall(sessionId: sessionId, method: "net.host_hints", params: [], command: command, timeoutSeconds: timeoutSeconds)
        case ("luci-rpc", "getNetworkDevices"):
            let exec = await legacyRpcProcessExec(sessionId: sessionId, arguments: ["/bin/sh", "-c", legacyNetworkDevicesScript], timeoutSeconds: max(timeoutSeconds, 10))
            return exec.mapPayload(command: command) { legacyNetworkDevicesPayload($0.stdout) }
        case ("luci-rpc", "getWirelessDevices"):
            return legacyWrappedResult(.object([:]))
        case ("network.interface", "dump"):
            let exec = await legacyRpcProcessExec(sessionId: sessionId, arguments: ["/bin/sh", "-c", legacyNetworkInterfaceDumpScript], timeoutSeconds: max(timeoutSeconds, 10))
            return exec.mapPayload(command: command) { legacyNetworkInterfaceDumpPayload($0.stdout) }
        default:
            return nil
        }
    }

    private func legacyRpcUciGet(sessionId: String, config: String, command: UbusCommand, timeoutSeconds: Int) async -> UbusResult {
        do {
            let result = try await legacyRpcCall(sessionId: sessionId, path: "/rpc/uci", method: "get_all", params: [.string(config)], timeoutSeconds: timeoutSeconds)
            return legacyWrappedResult(.object(["values": result]))
        } catch {
            return UbusResult(status: .error, detail: "legacy /rpc/uci get_all \(config) failed: \(error.localizedDescription)")
        }
    }

    private func legacyRpcSysCall(sessionId: String, method: String, params: [JSONValue], command: UbusCommand, timeoutSeconds: Int) async -> UbusResult {
        do {
            let result = try await legacyRpcCall(sessionId: sessionId, path: "/rpc/sys", method: method, params: params, timeoutSeconds: timeoutSeconds)
            return legacyWrappedResult(result)
        } catch {
            return UbusResult(status: .error, detail: "legacy /rpc/sys \(method) for \(command.objectName).\(command.method) failed: \(error.localizedDescription)")
        }
    }

    private func legacyRpcProcessExec(sessionId: String, arguments: [String], timeoutSeconds: Int) async -> LegacyRpcExecResult {
        do {
            let result = try await legacyRpcCall(
                sessionId: sessionId,
                path: "/rpc/sys",
                method: "process.exec",
                params: [.array(arguments.map { .string($0) }), .bool(true), .bool(true)],
                timeoutSeconds: max(timeoutSeconds, 10)
            )
            let object = result.objectValue ?? [:]
            return LegacyRpcExecResult(
                status: .ok,
                code: object["code"]?.intValue ?? 0,
                stdout: object["stdout"]?.stringValue ?? "",
                stderr: object["stderr"]?.stringValue ?? ""
            )
        } catch let error as LegacyRpcError {
            return LegacyRpcExecResult(status: error.status, detail: error.message)
        } catch {
            return LegacyRpcExecResult(status: .error, detail: error.localizedDescription)
        }
    }

    private func legacyRpcCall(sessionId: String, path: String, method: String, params: [JSONValue], timeoutSeconds: Int) async throws -> JSONValue {
        var request = try request(path: path + "?auth=\(sessionId.formURLEncoded)", timeoutSeconds: timeoutSeconds)
        request.httpMethod = "POST"
        request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json,text/plain,*/*", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "jsonrpc": "2.0",
            "id": 1,
            "method": method,
            "params": params.map { $0.anyValue }
        ])

        let (data, response) = try await session.data(for: request)
        let bodyText = String(data: data, encoding: .utf8) ?? ""
        guard let http = response as? HTTPURLResponse else {
            throw LegacyRpcError(status: .error, message: "No HTTP response from \(path).")
        }
        guard http.statusCode == 200 else {
            throw LegacyRpcError(status: http.statusCode == 404 ? .notFound : .error, message: "HTTP \(http.statusCode) from \(path): \(bodyText.truncatedForDiagnostic)")
        }
        guard let object = parseJSON(bodyText)?.objectValue else {
            throw LegacyRpcError(status: .error, message: "Response from \(path) was not JSON: \(bodyText.truncatedForDiagnostic)")
        }
        if let error = object["error"], error != .null {
            throw LegacyRpcError(status: .error, message: "JSON-RPC error from \(path): \(error.prettyPrinted.truncatedForDiagnostic)")
        }
        return object["result"] ?? .null
    }

    private func legacyWrappedResult(_ payload: JSONValue) -> UbusResult {
        UbusResult(status: .ok, json: [
            "jsonrpc": .string("2.0"),
            "id": .number(1),
            "result": .array([.number(0), payload])
        ])
    }

    private var legacySystemInfoScript: String {
        """
        echo __UPTIME__
        cat /proc/uptime 2>/dev/null
        echo __LOAD__
        cat /proc/loadavg 2>/dev/null
        echo __MEMINFO__
        cat /proc/meminfo 2>/dev/null
        echo __DF__
        df -k / /tmp 2>/dev/null
        """
    }

    private var legacySystemBoardScript: String {
        """
        echo __HOSTNAME__
        cat /proc/sys/kernel/hostname 2>/dev/null
        echo __KERNEL__
        uname -r 2>/dev/null
        echo __SYSTEM__
        uname -m 2>/dev/null
        echo __MODEL__
        cat /tmp/sysinfo/model /proc/device-tree/model 2>/dev/null | head -n 1
        echo __RELEASE__
        cat /etc/openwrt_release 2>/dev/null
        """
    }

    private var legacyNetworkDevicesScript: String {
        """
        for d in /sys/class/net/*; do
          n=${d##*/}
          [ "$n" = lo ] && continue
          echo "__DEV__ $n"
          for f in address carrier speed duplex operstate statistics/rx_bytes statistics/rx_packets statistics/tx_bytes statistics/tx_packets; do
            v=$(cat "$d/$f" 2>/dev/null)
            [ -n "$v" ] && echo "$f=$v"
          done
        done
        """
    }

    private var legacyNetworkInterfaceDumpScript: String {
        """
        for i in $(ubus list 'network.interface.*' 2>/dev/null | sed 's/^network\\.interface\\.//'); do
          echo "__IFACE__ $i"
          ifstatus "$i" 2>/dev/null
        done
        """
    }

    private func legacySystemInfoPayload(_ text: String) -> JSONValue {
        let sections = legacyMarkedSections(text)
        let meminfo = legacyMeminfo(sections["MEMINFO"] ?? "")
        let load: [JSONValue] = (sections["LOAD"] ?? "")
            .split(whereSeparator: { $0.isWhitespace })
            .prefix(3)
            .map { JSONValue.number((Double($0) ?? 0) * 65536.0) }
        let uptime = (sections["UPTIME"] ?? "")
            .split(whereSeparator: { $0.isWhitespace })
            .first
            .flatMap { Double($0) }
            .map(Int.init) ?? 0

        var object: [String: JSONValue] = [
            "uptime": .number(Double(uptime)),
            "load": .array(load),
            "memory": .object([
                "total": .number(Double(meminfo["MemTotal"] ?? 0)),
                "free": .number(Double(meminfo["MemFree"] ?? 0)),
                "available": .number(Double(meminfo["MemAvailable"] ?? ((meminfo["MemFree"] ?? 0) + (meminfo["Buffers"] ?? 0) + (meminfo["Cached"] ?? 0)))),
                "buffered": .number(Double(meminfo["Buffers"] ?? 0)),
                "cached": .number(Double(meminfo["Cached"] ?? 0))
            ]),
            "swap": .object([
                "total": .number(Double(meminfo["SwapTotal"] ?? 0)),
                "free": .number(Double(meminfo["SwapFree"] ?? 0))
            ])
        ]

        let df = legacyDf(sections["DF"] ?? "")
        if let root = df["/"] {
            object["root"] = .object(root)
        }
        if let tmp = df["/tmp"] {
            object["tmp"] = .object(tmp)
        }
        return .object(object)
    }

    private func legacySystemBoardPayload(_ text: String) -> JSONValue {
        let sections = legacyMarkedSections(text)
        let release = legacyOpenWrtRelease(sections["RELEASE"] ?? "")
        return .object([
            "hostname": .string((sections["HOSTNAME"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)),
            "kernel": .string((sections["KERNEL"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)),
            "system": .string((sections["SYSTEM"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)),
            "model": .string((sections["MODEL"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)),
            "release": .object(release)
        ])
    }

    private func legacyDhcpLeasesPayload(_ text: String) -> JSONValue {
        let leases = text
            .components(separatedBy: .newlines)
            .compactMap { line -> JSONValue? in
                let parts = line.split(whereSeparator: { $0.isWhitespace }).map(String.init)
                guard parts.count >= 4 else { return nil }
                return .object([
                    "expires": .number(Double(parts[0]) ?? 0),
                    "macaddr": .string(parts[1]),
                    "ipaddr": .string(parts[2]),
                    "hostname": .string(parts[3] == "*" ? "" : parts[3])
                ])
            }
        return .object(["dhcp_leases": .array(leases)])
    }

    private func legacyNetworkDevicesPayload(_ text: String) -> JSONValue {
        var devices: [String: JSONValue] = [:]
        var current = ""
        var values: [String: String] = [:]

        func flush() {
            guard !current.isEmpty else { return }
            let stats: [String: JSONValue] = [
                "rx_bytes": legacyNumber(values["statistics/rx_bytes"]),
                "rx_packets": legacyNumber(values["statistics/rx_packets"]),
                "tx_bytes": legacyNumber(values["statistics/tx_bytes"]),
                "tx_packets": legacyNumber(values["statistics/tx_packets"])
            ]
            devices[current] = .object([
                "macaddr": .string(values["address"] ?? ""),
                "carrier": legacyNumber(values["carrier"]),
                "speed": legacyNumber(values["speed"]),
                "duplex": .string(values["duplex"] ?? ""),
                "operstate": .string(values["operstate"] ?? ""),
                "stats": .object(stats)
            ])
        }

        for line in text.components(separatedBy: .newlines) {
            if line.hasPrefix("__DEV__ ") {
                flush()
                current = String(line.dropFirst("__DEV__ ".count)).trimmingCharacters(in: .whitespacesAndNewlines)
                values = [:]
            } else if let separator = line.firstIndex(of: "=") {
                values[String(line[..<separator])] = String(line[line.index(after: separator)...])
            }
        }
        flush()
        return .object(devices)
    }

    private func legacyNetworkInterfaceDumpPayload(_ text: String) -> JSONValue {
        var interfaces: [JSONValue] = []
        var current = ""
        var buffer: [String] = []

        func flush() {
            guard !current.isEmpty else { return }
            let jsonText = buffer.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
            var object = parseJSON(jsonText)?.objectValue ?? [:]
            object["interface"] = .string(current)
            interfaces.append(.object(object))
        }

        for line in text.components(separatedBy: .newlines) {
            if line.hasPrefix("__IFACE__ ") {
                flush()
                current = String(line.dropFirst("__IFACE__ ".count)).trimmingCharacters(in: .whitespacesAndNewlines)
                buffer = []
            } else {
                buffer.append(line)
            }
        }
        flush()
        return .object(["interface": .array(interfaces)])
    }

    private func callUbusViaLegacyOverviewStatus(sessionId: String, commands: [UbusCommand], timeoutSeconds: Int) async -> [UbusResult] {
        guard legacyOverviewStatusCanSatisfy(commands) else { return [] }

        let paths = [
            normalizedLuciScriptName() + "/admin/status/overview",
            "/cgi-bin/luci/admin/status/overview",
            "/cgi-bin/luci/admin/status"
        ].removingDuplicates()

        var diagnostics: [String] = []
        for path in paths {
            do {
                let query = "status=1&_=\(Int(Date().timeIntervalSince1970 * 1000))"
                var request = try request(path: "\(path)?\(query)", timeoutSeconds: max(timeoutSeconds, 10))
                request.httpMethod = "GET"
                request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
                request.setValue("application/json,text/plain,*/*", forHTTPHeaderField: "Accept")
                request.setValue(device.baseURLString() + path, forHTTPHeaderField: "Referer")

                let (data, response) = try await session.data(for: request)
                let text = String(data: data, encoding: .utf8) ?? ""
                guard let http = response as? HTTPURLResponse else {
                    diagnostics.append("\(path)?status=1: no HTTP response")
                    continue
                }
                guard http.statusCode == 200 else {
                    diagnostics.append("\(path)?status=1: HTTP \(http.statusCode): \(text.truncatedForDiagnostic)")
                    continue
                }
                if text.contains("luci_username") || text.localizedCaseInsensitiveContains("<html") {
                    diagnostics.append("\(path)?status=1: response was not JSON: \(text.truncatedForDiagnostic)")
                    continue
                }
                guard let status = parseJSON(text.trimmingCharacters(in: .whitespacesAndNewlines)) else {
                    diagnostics.append("\(path)?status=1: response was not parseable JSON: \(text.truncatedForDiagnostic)")
                    continue
                }

                var payload: [String: JSONValue] = [
                    "legacyOverviewStatus": status,
                    "legacyOverviewPath": .string(path)
                ]
                if let html = await legacyOverviewHtml(sessionId: sessionId, path: path, timeoutSeconds: timeoutSeconds) {
                    payload["htmlOverviewText"] = .string(html.text)
                    payload["htmlTitle"] = .string(html.title)
                    payload["htmlPath"] = .string(path)
                }
                if let hosts = await legacyOverviewHosts(sessionId: sessionId, path: path, timeoutSeconds: timeoutSeconds) {
                    payload["legacyOverviewHosts"] = hosts
                }
                return [legacyWrappedResult(.object(payload))]
            } catch let error as URLError {
                diagnostics.append("\(path)?status=1: \(diagnostic(for: error))")
            } catch {
                diagnostics.append("\(path)?status=1: \(error.localizedDescription)")
            }
        }

        return [UbusResult(status: .notFound, detail: diagnostics.joined(separator: "\n"))]
    }

    private func legacyOverviewHtml(sessionId: String, path: String, timeoutSeconds: Int) async -> (text: String, title: String)? {
        do {
            var request = try request(path: path, timeoutSeconds: max(timeoutSeconds, 10))
            request.httpMethod = "GET"
            request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
            request.setValue("text/html,application/xhtml+xml,*/*", forHTTPHeaderField: "Accept")
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return nil }
            let html = String(data: data, encoding: .utf8) ?? ""
            guard !html.contains("luci_username") else { return nil }
            let text = readableText(fromHTML: html)
            guard !text.isEmpty else { return nil }
            return (text, htmlTitle(html))
        } catch {
            return nil
        }
    }

    private func legacyOverviewStatusCanSatisfy(_ commands: [UbusCommand]) -> Bool {
        guard !commands.isEmpty else { return false }
        let keys = commands.map { "\($0.objectName).\($0.method)" }
        let keySet = Set(keys)

        if keys == ["system.info"]
            || keys == ["luci-rpc.getDHCPLeases"]
            || keys == ["luci.getConntrackList"] {
            return true
        }

        if keys == ["luci-rpc.getNetworkDevices", "network.interface.dump"] {
            return true
        }

        if keys == [
            "network.interface.dump",
            "luci-rpc.getNetworkDevices",
            "luci.getOdhcp6cStats",
            "file.read",
            "file.read"
        ] {
            return true
        }

        let systemInfoPrefix = [
            "system.info",
            "system.board",
            "luci-rpc.getDHCPLeases",
            "luci.getVersion",
            "luci.getUnixtime",
            "luci.getMountPoints",
            "luci.getBuiltinEthernetPorts",
            "luci-rpc.getNetworkDevices",
            "luci-rpc.getWirelessDevices",
            "network.interface.dump",
            "luci.getOdhcp6cStats"
        ]
        if keys.count == 16, Array(keys.prefix(systemInfoPrefix.count)) == systemInfoPrefix {
            return true
        }

        let wifiPrefix = [
            "luci-rpc.getHostHints",
            "luci-rpc.getWirelessDevices",
            "luci-rpc.getDHCPLeases",
            "uci.get",
            "luci-rpc.getNetworkDevices"
        ]
        if keys.count >= wifiPrefix.count,
           Array(keys.prefix(wifiPrefix.count)) == wifiPrefix,
           keySet.subtracting(Set(wifiPrefix + ["iwinfo.assoclist"])).isEmpty {
            return true
        }

        return false
    }

    private func legacyOverviewHosts(sessionId: String, path: String, timeoutSeconds: Int) async -> JSONValue? {
        do {
            var request = try request(path: "\(path)?hosts=1&_=\(Int(Date().timeIntervalSince1970 * 1000))", timeoutSeconds: max(timeoutSeconds, 10))
            request.httpMethod = "GET"
            request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
            request.setValue("application/json,text/plain,*/*", forHTTPHeaderField: "Accept")
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return nil }
            let text = String(data: data, encoding: .utf8) ?? ""
            return parseJSON(text.trimmingCharacters(in: .whitespacesAndNewlines))
        } catch {
            return nil
        }
    }

    private func callUbusViaLuciHtml(sessionId: String, commands: [UbusCommand], timeoutSeconds: Int) async -> [UbusResult] {
        guard !commands.isEmpty else { return [] }

        let paths = [
            normalizedLuciScriptName() + "/admin/status/overview",
            "/cgi-bin/luci/admin/status/overview",
            "/cgi-bin/luci/admin/status"
        ].removingDuplicates()

        var diagnostics: [String] = []
        for path in paths {
            do {
                var request = try request(path: path, timeoutSeconds: max(timeoutSeconds, 10))
                request.httpMethod = "GET"
                request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
                request.setValue("text/html,application/xhtml+xml,*/*", forHTTPHeaderField: "Accept")
                let (data, response) = try await session.data(for: request)
                let html = String(data: data, encoding: .utf8) ?? ""
                guard let http = response as? HTTPURLResponse else {
                    diagnostics.append("\(path): no HTTP response")
                    continue
                }
                guard http.statusCode == 200 else {
                    diagnostics.append("\(path): HTTP \(http.statusCode)")
                    continue
                }
                if html.contains("luci_username") {
                    diagnostics.append("\(path): returned login form")
                    continue
                }

                let text = readableText(fromHTML: html)
                guard !text.isEmpty else {
                    diagnostics.append("\(path): HTML contained no readable overview text")
                    continue
                }

                return [legacyWrappedResult(.object([
                    "htmlOverviewText": .string(text),
                    "htmlTitle": .string(htmlTitle(html)),
                    "htmlPath": .string(path)
                ]))]
            } catch {
                diagnostics.append("\(path): \(error.localizedDescription)")
            }
        }

        return [UbusResult(status: .notFound, detail: diagnostics.joined(separator: "\n"))]
    }

    private func readableText(fromHTML html: String) -> String {
        var text = htmlElementContent(id: "maincontent", in: html) ?? html
        text = text.replacingOccurrences(of: #"(?is)<script\b[^>]*>.*?</script>"#, with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?is)<style\b[^>]*>.*?</style>"#, with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?is)<(br|hr)\b[^>]*>"#, with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?is)</(p|div|tr|table|thead|tbody|section|fieldset|h[1-6]|li|dt|dd)>"#, with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?is)<t[dh]\b[^>]*>"#, with: "  ", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?is)<[^>]+>"#, with: " ", options: .regularExpression)
        text = decodeHTMLText(text)
        text = text.replacingOccurrences(of: #"[ \t\f]+"#, with: " ", options: .regularExpression)
        text = text.replacingOccurrences(of: #"\n[ \t]+"#, with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: #"[ \t]+\n"#, with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: #"\n{3,}"#, with: "\n\n", options: .regularExpression)
        return text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .removingAdjacentDuplicates()
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func htmlElementContent(id: String, in html: String) -> String? {
        let pattern = #"(?is)<([a-zA-Z][a-zA-Z0-9:-]*)\b[^>]*\bid\s*=\s*(['"])\#(id)\2[^>]*>"#
        guard let startRegex = try? NSRegularExpression(pattern: pattern),
              let match = startRegex.firstMatch(in: html, range: NSRange(html.startIndex..<html.endIndex, in: html)),
              let tagRange = Range(match.range(at: 1), in: html),
              let startRange = Range(match.range, in: html) else {
            return nil
        }

        let tagName = String(html[tagRange])
        let contentStart = startRange.upperBound
        let tail = String(html[contentStart...])
        let tagPattern = #"(?is)<\s*(/?)\s*\#(tagName)\b[^>]*>"#
        guard let tagRegex = try? NSRegularExpression(pattern: tagPattern) else {
            return nil
        }

        var depth = 1
        for tagMatch in tagRegex.matches(in: tail, range: NSRange(tail.startIndex..<tail.endIndex, in: tail)) {
            guard let range = Range(tagMatch.range, in: tail) else { continue }
            let tag = String(tail[range])
            let isClosing = Range(tagMatch.range(at: 1), in: tail).map { !tail[$0].isEmpty } ?? false
            let isSelfClosing = tag.hasSuffix("/>") || tag.hasSuffix("/ >")
            if isClosing {
                depth -= 1
                if depth == 0 {
                    return String(tail[..<range.lowerBound])
                }
            } else if !isSelfClosing {
                depth += 1
            }
        }

        return String(html[contentStart...])
    }

    private func decodeHTMLText(_ value: String) -> String {
        var text = value
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&#160;", with: " ")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#34;", with: "\"")
            .replacingOccurrences(of: "&apos;", with: "'")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&amp;", with: "&")

        if let regex = try? NSRegularExpression(pattern: #"&#x([0-9a-fA-F]+);|&#([0-9]+);"#) {
            let original = text
            var decoded = ""
            var cursor = original.startIndex
            for match in regex.matches(in: original, range: NSRange(original.startIndex..<original.endIndex, in: original)) {
                guard let range = Range(match.range, in: original) else { continue }
                decoded += original[cursor..<range.lowerBound]
                let hexRange = Range(match.range(at: 1), in: original)
                let decRange = Range(match.range(at: 2), in: original)
                let number = hexRange.flatMap { UInt32(original[$0], radix: 16) }
                    ?? decRange.flatMap { UInt32(original[$0], radix: 10) }
                if let number, let scalar = UnicodeScalar(number) {
                    decoded.append(Character(scalar))
                } else {
                    decoded += original[range]
                }
                cursor = range.upperBound
            }
            decoded += original[cursor...]
            text = decoded
        }
        return text
    }

    private func legacyMarkedSections(_ text: String) -> [String: String] {
        var result: [String: [String]] = [:]
        var current = ""
        for line in text.components(separatedBy: .newlines) {
            if line.hasPrefix("__"), line.hasSuffix("__"), line.count > 4 {
                current = line.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
                result[current] = []
            } else if !current.isEmpty {
                result[current, default: []].append(line)
            }
        }
        return result.mapValues { $0.joined(separator: "\n") }
    }

    private func legacyMeminfo(_ text: String) -> [String: Int] {
        var result: [String: Int] = [:]
        for line in text.components(separatedBy: .newlines) {
            let parts = line.replacingOccurrences(of: ":", with: "").split(whereSeparator: { $0.isWhitespace })
            guard parts.count >= 2, let value = Int(parts[1]) else { continue }
            result[String(parts[0])] = value * 1024
        }
        return result
    }

    private func legacyDf(_ text: String) -> [String: [String: JSONValue]] {
        var result: [String: [String: JSONValue]] = [:]
        for line in text.components(separatedBy: .newlines).dropFirst() {
            let parts = line.split(whereSeparator: { $0.isWhitespace }).map(String.init)
            guard parts.count >= 6,
                  let total = Int(parts[1]),
                  let used = Int(parts[2]),
                  let free = Int(parts[3]) else { continue }
            result[parts[5]] = [
                "total": .number(Double(total)),
                "used": .number(Double(used)),
                "free": .number(Double(free))
            ]
        }
        return result
    }

    private func legacyOpenWrtRelease(_ text: String) -> [String: JSONValue] {
        var values: [String: String] = [:]
        for line in text.components(separatedBy: .newlines) {
            guard let separator = line.firstIndex(of: "=") else { continue }
            let key = String(line[..<separator])
                .replacingOccurrences(of: "DISTRIB_", with: "")
                .lowercased()
            let value = String(line[line.index(after: separator)...])
                .trimmingCharacters(in: CharacterSet(charactersIn: "'\""))
            values[key] = value
        }
        return values.mapValues { .string($0) }
    }

    private func legacyNumber(_ text: String?) -> JSONValue {
        .number(Double(text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "") ?? 0)
    }

    func executeCgiExec(sessionId: String, command: String, includeStderr: Bool = false, timeoutSeconds: Int = 10) async -> String {
        do {
            var request = try request(path: "/cgi-bin/cgi-exec", timeoutSeconds: timeoutSeconds)
            request.httpMethod = "POST"
            request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            request.setValue("text/plain,*/*", forHTTPHeaderField: "Accept")
            request.httpBody = formBody([
                "sessionid": sessionId,
                "command": command,
                "stderr": includeStderr ? "1" : "0"
            ])
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { return "Error running command \(command)" }
            if http.statusCode == 200 {
                return String(data: data, encoding: .utf8) ?? ""
            }
            return "Error running command \(command): HTTP \(http.statusCode)"
        } catch {
            return "Error running command \(command): \(error.localizedDescription)"
        }
    }

    func executeCgiExecDirect(
        sessionId: String,
        command: String,
        arguments: [String] = [],
        includeStderr: Bool = false,
        timeoutSeconds: Int = 10
    ) async -> String {
        let commandLine = ([command] + arguments)
            .map { $0.luciCgiExecEscaped }
            .joined(separator: " ")
        return await executeCgiExec(
            sessionId: sessionId,
            command: commandLine,
            includeStderr: includeStderr,
            timeoutSeconds: timeoutSeconds
        )
    }

    func executeCgiExecDirectStreaming(
        sessionId: String,
        command: String,
        arguments: [String] = [],
        includeStderr: Bool = false,
        timeoutSeconds: Int = 30,
        onUpdate: @escaping @Sendable (String) async -> Void
    ) async -> String {
        let commandLine = ([command] + arguments)
            .map { $0.luciCgiExecEscaped }
            .joined(separator: " ")
        do {
            var request = try request(path: "/cgi-bin/cgi-exec", timeoutSeconds: timeoutSeconds)
            request.httpMethod = "POST"
            request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            request.setValue("text/plain,*/*", forHTTPHeaderField: "Accept")
            request.httpBody = formBody([
                "sessionid": sessionId,
                "command": commandLine,
                "stderr": includeStderr ? "1" : "0"
            ])

            let (bytes, response) = try await session.bytes(for: request)
            guard let http = response as? HTTPURLResponse else {
                return "Error running command \(commandLine)"
            }
            guard http.statusCode == 200 else {
                return "Error running command \(commandLine): HTTP \(http.statusCode)"
            }

            var data = Data()
            var lastText = ""
            for try await byte in bytes {
                data.append(byte)
                let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) ?? ""
                if text != lastText {
                    lastText = text
                    await onUpdate(text)
                }
            }
            return lastText
        } catch {
            return "Error running command \(commandLine): \(error.localizedDescription)"
        }
    }

    func getLuciJSON(sessionId: String, path: String, params: [String: String] = [:], timeoutSeconds: Int = 8) async -> JSONValue? {
        let text = await getLuciText(sessionId: sessionId, path: path, params: params, timeoutSeconds: timeoutSeconds)
        return parseJSON(text)
    }

    func getLuciText(sessionId: String, path: String, params: [String: String] = [:], timeoutSeconds: Int = 8) async -> String {
        do {
            let normalizedPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            var suffix = ""
            if !params.isEmpty {
                suffix = "?" + formQuery(params)
            }
            var request = try request(path: "/cgi-bin/luci/\(normalizedPath)\(suffix)", timeoutSeconds: timeoutSeconds)
            request.httpMethod = "GET"
            request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
            request.setValue("application/json,text/plain,*/*", forHTTPHeaderField: "Accept")
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return "" }
            return String(data: data, encoding: .utf8) ?? ""
        } catch {
            return ""
        }
    }

    func postLuciJSON(sessionId: String, path: String, params: [String: String] = [:], timeoutSeconds: Int = 8) async -> JSONValue? {
        let text = await postLuciText(sessionId: sessionId, path: path, params: params, timeoutSeconds: timeoutSeconds)
        return parseJSON(text)
    }

    func postLuciText(sessionId: String, path: String, params: [String: String] = [:], timeoutSeconds: Int = 8) async -> String {
        do {
            let normalizedPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            var request = try request(path: "/cgi-bin/luci/\(normalizedPath)", timeoutSeconds: timeoutSeconds)
            request.httpMethod = "POST"
            request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            request.setValue("application/json,text/plain,*/*", forHTTPHeaderField: "Accept")
            request.httpBody = formBody(params)
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, [200, 302, 303].contains(http.statusCode) else { return "" }
            return String(data: data, encoding: .utf8) ?? ""
        } catch {
            return ""
        }
    }

    func postLuciData(sessionId: String, path: String, params: [String: String] = [:], timeoutSeconds: Int = 8) async -> (data: Data, filename: String?)? {
        do {
            let normalizedPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            var request = try request(path: "/cgi-bin/luci/\(normalizedPath)", timeoutSeconds: timeoutSeconds)
            request.httpMethod = "POST"
            request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            request.setValue("application/octet-stream,*/*", forHTTPHeaderField: "Accept")
            request.httpBody = formBody(params)
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, [200, 302, 303].contains(http.statusCode) else { return nil }
            let filename = headerValue(http, "X-Backup-Filename").ifBlank(filenameFromContentDisposition(headerValue(http, "Content-Disposition")))
            return (data, filename)
        } catch {
            return nil
        }
    }

    func uploadCgiFile(sessionId: String, remotePath: String, filename: String, data: Data, timeoutSeconds: Int = 120) async -> String {
        do {
            let boundary = "Boundary-\(UUID().uuidString)"
            var request = try request(path: "/cgi-bin/cgi-upload", timeoutSeconds: timeoutSeconds)
            request.httpMethod = "POST"
            request.setValue(luciCookieHeader(sessionId), forHTTPHeaderField: "Cookie")
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            request.setValue("application/json,text/plain,*/*", forHTTPHeaderField: "Accept")
            request.httpBody = multipartBody(
                boundary: boundary,
                fields: ["sessionid": sessionId, "filename": remotePath],
                fileField: "filedata",
                filename: filename,
                data: data
            )
            let (reply, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { return "Upload failed" }
            let text = String(data: reply, encoding: .utf8) ?? ""
            guard http.statusCode == 200 else { return "Upload failed: HTTP \(http.statusCode)\n\(text)" }
            return text
        } catch {
            return "Upload failed: \(error.localizedDescription)"
        }
    }

    func downloadCgiFile(sessionId: String, path: String, filename: String? = nil, timeoutSeconds: Int = 60) async -> (data: Data, filename: String?)? {
        var params = ["sessionid": sessionId, "path": path]
        if let filename, !filename.isEmpty {
            params["filename"] = filename
        }
        return await postLuciData(sessionId: sessionId, path: "cgi-download", params: params, timeoutSeconds: timeoutSeconds)
    }

    private func request(path: String, timeoutSeconds: Int = 10) throws -> URLRequest {
        guard let url = URL(string: device.baseURLString() + path) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url, timeoutInterval: TimeInterval(timeoutSeconds))
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        return request
    }

    private func probe(path: String, timeoutSeconds: Int) async throws -> (statusCode: Int, body: String) {
        var request = try request(path: path, timeoutSeconds: timeoutSeconds)
        request.httpMethod = "GET"
        request.setValue("text/html,application/xhtml+xml,text/plain,*/*", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        return (http.statusCode, String(data: data, encoding: .utf8) ?? "")
    }

    private func luciCookieHeader(_ sessionId: String) -> String {
        "sysauth=\(sessionId); sysauth_http=\(sessionId); sysauth_https=\(sessionId)"
    }

    private func luciSessionCookie(from response: HTTPURLResponse) -> String? {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: response.allHeaderFields.reduce(into: [String: String]()) { result, item in
            result["\(item.key)"] = "\(item.value)"
        }, for: response.url ?? URL(string: device.baseURLString())!)
        return cookies.first { ["sysauth_http", "sysauth_https", "sysauth"].contains($0.name) }?.value
            ?? headerValue(response, "Set-Cookie")
                .components(separatedBy: ";")
                .flatMap { $0.components(separatedBy: ",") }
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .first { $0.hasPrefix("sysauth_http=") || $0.hasPrefix("sysauth_https=") || $0.hasPrefix("sysauth=") }?
                .components(separatedBy: "=")
                .dropFirst()
                .joined(separator: "=")
    }

    private func luciSessionCookieNames(from response: HTTPURLResponse) -> [String] {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: response.allHeaderFields.reduce(into: [String: String]()) { result, item in
            result["\(item.key)"] = "\(item.value)"
        }, for: response.url ?? URL(string: device.baseURLString())!)
        let parsedNames = cookies.map(\.name)
        let headerNames = headerValue(response, "Set-Cookie")
            .components(separatedBy: ";")
            .flatMap { $0.components(separatedBy: ",") }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .compactMap { part -> String? in
                let name = part.components(separatedBy: "=").first ?? ""
                return ["sysauth_http", "sysauth_https", "sysauth"].contains(name) ? name : nil
            }
        return (parsedNames + headerNames).removingDuplicates()
    }

    private func luciLoginDiagnostic(redirectLocation: String, cookieNames: [String]) -> String {
        let names = cookieNames.isEmpty ? "none" : cookieNames.joined(separator: ",")
        let location = redirectLocation.ifBlank("empty")
        return "Login redirect=\(location); cookies=\(names)."
    }

    private func luciPageProbeDiagnostic(path: String, response: HTTPURLResponse, html: String) -> String {
        let title = htmlTitle(html).ifBlank("none")
        let flags = [
            html.contains("new LuCI") ? "new-luci" : nil,
            html.contains("sessionid") ? "sessionid-text" : nil,
            html.contains("luci_username") ? "login-form" : nil,
            html.localizedCaseInsensitiveContains("Unable to dispatch") ? "dispatch-error" : nil,
            html.localizedCaseInsensitiveContains("Bad Request") ? "bad-request" : nil
        ].compactMap { $0 }.joined(separator: ",").ifBlank("none")
        return "\(path): HTTP \(response.statusCode), title=\(title), flags=\(flags), body=\(html.truncatedForDiagnostic)"
    }

    private func htmlTitle(_ html: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: #"<title[^>]*>(.*?)</title>"#, options: [.caseInsensitive, .dotMatchesLineSeparators]),
              let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..<html.endIndex, in: html)),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: html) else {
            return ""
        }
        return String(html[range])
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func parseLuciEnvironment(_ html: String) -> LuciEnvironment {
        LuciEnvironment(
            sessionId: parseLuciEnvironmentString("sessionid", html),
            scriptName: parseLuciEnvironmentString("scriptname", html),
            ubusPath: parseLuciEnvironmentString("ubuspath", html)
        )
    }

    private func parseLuciEnvironmentString(_ key: String, _ html: String) -> String? {
        let patterns = [
            #""\#(key)"\s*:\s*"([^"]*)""#,
            #"\b\#(key)\s*:\s*"([^"]*)""#
        ]
        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..<html.endIndex, in: html)),
                  match.numberOfRanges > 1,
                  let range = Range(match.range(at: 1), in: html) else {
                continue
            }
            return decodeJSONStringFragment(String(html[range]))
        }
        return nil
    }

    private func decodeJSONStringFragment(_ value: String) -> String {
        let literal = "\"\(value)\""
        guard let data = literal.data(using: .utf8),
              let decoded = try? JSONSerialization.jsonObject(with: data) as? String else {
            return value.replacingOccurrences(of: #"\/"#, with: "/")
        }
        return decoded
    }

    private func luciPath(fromRedirectLocation location: String) -> String? {
        let trimmed = location.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if let url = URL(string: trimmed), let scheme = url.scheme, !scheme.isEmpty {
            return url.path + (url.query.map { "?\($0)" } ?? "")
        }
        if trimmed.hasPrefix("/") {
            return trimmed
        }
        return normalizedLuciScriptName() + "/" + trimmed.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    private func normalizedLuciScriptName() -> String {
        let trimmed = luciScriptName.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return trimmed.isEmpty ? "/cgi-bin/luci" : "/" + trimmed
    }

    private func luciRpcPathSuffix(_ commands: [UbusCommand]) -> String {
        guard !commands.isEmpty else { return "" }
        return "/" + commands.map { "\($0.objectName).\($0.method)" }.joined(separator: ";")
    }

    private func formBody(_ params: [String: String]) -> Data {
        formQuery(params).data(using: .utf8) ?? Data()
    }

    private func formQuery(_ params: [String: String]) -> String {
        params.map { "\($0.key.formURLEncoded)=\($0.value.formURLEncoded)" }.joined(separator: "&")
    }

    private func multipartBody(boundary: String, fields: [String: String], fileField: String, filename: String, data: Data) -> Data {
        var body = Data()
        for (key, value) in fields {
            body.appendString("--\(boundary)\r\n")
            body.appendString("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            body.appendString("\(value)\r\n")
        }
        body.appendString("--\(boundary)\r\n")
        body.appendString("Content-Disposition: form-data; name=\"\(fileField)\"; filename=\"\(filename)\"\r\n")
        body.appendString("Content-Type: application/octet-stream\r\n\r\n")
        body.append(data)
        body.appendString("\r\n--\(boundary)--\r\n")
        return body
    }

    private func parseJSON(_ text: String) -> JSONValue? {
        guard let data = text.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) else {
            return nil
        }
        return JSONValue(any: object)
    }

    private func headerValue(_ response: HTTPURLResponse, _ name: String) -> String {
        response.allHeaderFields.first { "\($0.key)".caseInsensitiveCompare(name) == .orderedSame }
            .map { "\($0.value)" } ?? ""
    }

    private func filenameFromContentDisposition(_ value: String) -> String {
        value.components(separatedBy: ";")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { $0.lowercased().hasPrefix("filename=") }?
            .dropFirst("filename=".count)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
            ?? ""
    }

    private func status(for error: URLError) -> AuthResult {
        switch error.code {
        case .timedOut:
            AuthResult(status: .timeout)
        case .serverCertificateUntrusted, .serverCertificateHasBadDate, .serverCertificateHasUnknownRoot, .serverCertificateNotYetValid, .secureConnectionFailed:
            AuthResult(status: .handshakeError)
        default:
            AuthResult(status: .networkError)
        }
    }
}

private final class SessionDelegate: NSObject, URLSessionTaskDelegate {
    private let device: Device
    private let onCertificatePinned: (String) -> Void

    init(device: Device, onCertificatePinned: @escaping (String) -> Void) {
        self.device = device
        self.onCertificatePinned = onCertificatePinned
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping (URLRequest?) -> Void
    ) {
        completionHandler(nil)
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        guard device.ignoreBadCertificate,
              challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let trust = challenge.protectionSpace.serverTrust else {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        let chain = SecTrustCopyCertificateChain(trust) as? [SecCertificate]
        if let certificate = chain?.first {
            let data = SecCertificateCopyData(certificate) as Data
            let sha1 = Insecure.SHA1.hash(data: data).map { String(format: "%02x", $0) }.joined()
            if let pinned = device.pinnedCertificateHash, !pinned.isEmpty, pinned.caseInsensitiveCompare(sha1) != .orderedSame {
                completionHandler(.cancelAuthenticationChallenge, nil)
                return
            }
            if device.pinnedCertificateHash?.isEmpty != false {
                onCertificatePinned(sha1)
            }
        }

        completionHandler(.useCredential, URLCredential(trust: trust))
    }
}

private extension String {
    var formURLEncoded: String {
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
        return addingPercentEncoding(withAllowedCharacters: allowed) ?? self
    }

    var luciCgiExecEscaped: String {
        var escaped = ""
        for character in self {
            if character == "\\" {
                escaped += "\\\\"
            } else if character.isWhitespace {
                escaped += "\\\(character)"
            } else {
                escaped.append(character)
            }
        }
        return escaped
    }

    var shellSingleQuoted: String {
        "'" + replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    func ifBlank(_ fallback: String?) -> String? {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? fallback : self
    }

    var truncatedForDiagnostic: String {
        let cleaned = replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleaned.count > 240 else { return cleaned }
        return String(cleaned.prefix(240)) + "..."
    }
}

private extension Data {
    mutating func appendString(_ string: String) {
        append(string.data(using: .utf8) ?? Data())
    }
}

private extension Array where Element: Hashable {
    func removingDuplicates() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }

    func removingAdjacentDuplicates() -> [Element] {
        var result: [Element] = []
        for element in self where result.last != element {
            result.append(element)
        }
        return result
    }
}
