package com.hg.openwrtmanager.compose.openwrt

import com.hg.openwrtmanager.compose.model.AuthResult
import com.hg.openwrtmanager.compose.model.Device
import com.hg.openwrtmanager.compose.model.Identity
import com.hg.openwrtmanager.compose.model.ReplyStatus
import com.hg.openwrtmanager.compose.model.UbusCommand
import com.hg.openwrtmanager.compose.model.UbusResult
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import org.json.JSONTokener
import java.io.BufferedReader
import java.io.IOException
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.SocketTimeoutException
import java.net.URL
import java.security.MessageDigest
import java.security.cert.X509Certificate
import javax.net.ssl.HostnameVerifier
import javax.net.ssl.HttpsURLConnection
import javax.net.ssl.SSLContext
import javax.net.ssl.X509TrustManager

class OpenWrtClient(
    private val device: Device,
    private val identity: Identity?,
    private val onCertificatePinned: (String) -> Unit = {},
) {
    suspend fun authenticate(): AuthResult = withContext(Dispatchers.IO) {
        try {
            val connection = openConnection("${device.baseUrl()}/cgi-bin/luci/")
            connection.instanceFollowRedirects = false
            connection.requestMethod = "POST"
            connection.setRequestProperty("Content-Type", "application/x-www-form-urlencoded")
            connection.doOutput = true
            val body = "luci_username=${encode(identity?.username.orEmpty())}" +
                "&luci_password=${encode(identity?.password.orEmpty())}"
            connection.writeBody(body)
            val code = connection.responseCode
            if (code == HttpURLConnection.HTTP_MOVED_TEMP) {
                val cookie = connection.headerFields["Set-Cookie"]
                    ?.flatMap { it.split(";") }
                    ?.firstOrNull { it.trim().startsWith("sysauth") }
                    ?.substringAfter("=")
                    ?.trim()
                if (!cookie.isNullOrBlank()) AuthResult(ReplyStatus.Ok, cookie)
                else AuthResult(ReplyStatus.Forbidden)
            } else {
                AuthResult(ReplyStatus.Forbidden)
            }
        } catch (_: javax.net.ssl.SSLHandshakeException) {
            AuthResult(ReplyStatus.HandshakeError)
        } catch (_: SocketTimeoutException) {
            AuthResult(ReplyStatus.Timeout)
        } catch (_: IOException) {
            AuthResult(ReplyStatus.NetworkError)
        } catch (_: Exception) {
            AuthResult(ReplyStatus.Error)
        }
    }

    suspend fun callUbus(session: String, commands: List<UbusCommand>, timeoutSeconds: Int = 3): List<UbusResult> =
        withContext(Dispatchers.IO) {
            try {
                val requestArray = JSONArray()
                commands.forEachIndexed { index, command ->
                    val params = JSONArray()
                        .put(session)
                        .put(command.objectName)
                        .put(command.method)
                        .put(command.params)
                    requestArray.put(
                        JSONObject()
                            .put("jsonrpc", "2.0")
                            .put("id", index + 1)
                            .put("method", "call")
                            .put("params", params)
                    )
                }

                val connection = openConnection("${device.baseUrl()}/cgi-bin/luci/admin/ubus", timeoutSeconds)
                connection.requestMethod = "POST"
                connection.setRequestProperty("Content-Type", "application/json")
                connection.doOutput = true
                connection.writeBody(requestArray.toString())

                when (connection.responseCode) {
                    HttpURLConnection.HTTP_OK -> {
                        val response = JSONArray(connection.readResponse())
                        commands.indices.map { idx ->
                            val item = (0 until response.length())
                                .map { response.getJSONObject(it) }
                                .firstOrNull { it.optInt("id") == idx + 1 }
                            UbusResult(ReplyStatus.Ok, item)
                        }
                    }
                    HttpURLConnection.HTTP_FORBIDDEN -> listOf(UbusResult(ReplyStatus.Forbidden))
                    HttpURLConnection.HTTP_NOT_FOUND -> listOf(UbusResult(ReplyStatus.NotFound))
                    else -> listOf(UbusResult(ReplyStatus.Error))
                }
            } catch (_: SocketTimeoutException) {
                listOf(UbusResult(ReplyStatus.Timeout))
            } catch (_: IOException) {
                listOf(UbusResult(ReplyStatus.NetworkError))
            } catch (_: Exception) {
                listOf(UbusResult(ReplyStatus.Error))
            }
        }

    suspend fun executeCgiExec(session: String, command: String): String = withContext(Dispatchers.IO) {
        try {
            val connection = openConnection("${device.baseUrl()}/cgi-bin/cgi-exec", 10)
            connection.requestMethod = "POST"
            connection.setRequestProperty("Content-Type", "application/x-www-form-urlencoded")
            connection.doOutput = true
            connection.writeBody("sessionid=$session&command=${encode(command)}")
            if (connection.responseCode == HttpURLConnection.HTTP_OK) {
                connection.readResponse()
            } else {
                "Error running command $command: HTTP ${connection.responseCode}"
            }
        } catch (ex: Exception) {
            "Error running command $command: ${ex.message}"
        }
    }

    suspend fun getLuciJson(
        session: String,
        path: String,
        params: Map<String, String> = emptyMap(),
        timeoutSeconds: Int = 8,
    ): Any? = withContext(Dispatchers.IO) {
        try {
            val text = getLuciText(session, path, params, timeoutSeconds)
            if (text.isBlank()) null else JSONTokener(text).nextValue()
        } catch (_: Exception) {
            null
        }
    }

    suspend fun getLuciText(
        session: String,
        path: String,
        params: Map<String, String> = emptyMap(),
        timeoutSeconds: Int = 8,
    ): String = withContext(Dispatchers.IO) {
        try {
            val query = params.entries.joinToString("&") { "${encode(it.key)}=${encode(it.value)}" }
            val normalizedPath = path.trimStart('/')
            val suffix = if (query.isBlank()) "" else "?$query"
            val url = "${device.baseUrl()}/cgi-bin/luci/$normalizedPath$suffix"
            val connection = openConnection(url, timeoutSeconds)
            connection.instanceFollowRedirects = false
            connection.requestMethod = "GET"
            connection.setRequestProperty("Cookie", luciCookieHeader(session))
            connection.setRequestProperty("Accept", "application/json,text/plain,*/*")
            if (connection.responseCode == HttpURLConnection.HTTP_OK) connection.readResponse() else ""
        } catch (_: Exception) {
            ""
        }
    }

    suspend fun postLuciJson(
        session: String,
        path: String,
        params: Map<String, String> = emptyMap(),
        timeoutSeconds: Int = 8,
    ): Any? = withContext(Dispatchers.IO) {
        try {
            val text = postLuciText(session, path, params, timeoutSeconds)
            if (text.isBlank()) null else JSONTokener(text).nextValue()
        } catch (_: Exception) {
            null
        }
    }

    suspend fun postLuciText(
        session: String,
        path: String,
        params: Map<String, String> = emptyMap(),
        timeoutSeconds: Int = 8,
    ): String = withContext(Dispatchers.IO) {
        try {
            val body = params.entries.joinToString("&") { "${encode(it.key)}=${encode(it.value)}" }
            val normalizedPath = path.trimStart('/')
            val url = "${device.baseUrl()}/cgi-bin/luci/$normalizedPath"
            val connection = openConnection(url, timeoutSeconds)
            connection.instanceFollowRedirects = false
            connection.requestMethod = "POST"
            connection.setRequestProperty("Cookie", luciCookieHeader(session))
            connection.setRequestProperty("Content-Type", "application/x-www-form-urlencoded")
            connection.setRequestProperty("Accept", "application/json,text/plain,*/*")
            connection.doOutput = true
            connection.writeBody(body)
            when (connection.responseCode) {
                HttpURLConnection.HTTP_OK,
                HttpURLConnection.HTTP_MOVED_TEMP,
                HttpURLConnection.HTTP_SEE_OTHER -> connection.readResponse()
                else -> ""
            }
        } catch (_: Exception) {
            ""
        }
    }

    private fun luciCookieHeader(session: String): String =
        "sysauth=$session; sysauth_http=$session; sysauth_https=$session"

    private fun openConnection(url: String, timeoutSeconds: Int = 10): HttpURLConnection {
        val connection = (URL(url).openConnection() as HttpURLConnection).apply {
            connectTimeout = timeoutSeconds * 1000
            readTimeout = timeoutSeconds * 1000
            useCaches = false
        }
        if (connection is HttpsURLConnection && device.ignoreBadCertificate) {
            connection.sslSocketFactory = pinnedTrustContext().socketFactory
            connection.hostnameVerifier = HostnameVerifier { _, _ -> true }
        }
        return connection
    }

    private fun pinnedTrustContext(): SSLContext {
        val trustManager = object : X509TrustManager {
            override fun getAcceptedIssuers(): Array<X509Certificate> = emptyArray()
            override fun checkClientTrusted(chain: Array<X509Certificate>, authType: String) = Unit
            override fun checkServerTrusted(chain: Array<X509Certificate>, authType: String) {
                val cert = chain.firstOrNull() ?: return
                val sha1 = cert.sha1()
                val pinned = device.pinnedCertificateHash
                if (pinned.isNullOrBlank()) {
                    onCertificatePinned(sha1)
                } else if (!pinned.equals(sha1, ignoreCase = true)) {
                    throw javax.net.ssl.SSLHandshakeException("Pinned certificate changed")
                }
            }
        }
        return SSLContext.getInstance("TLS").apply {
            init(null, arrayOf(trustManager), null)
        }
    }

    private fun HttpURLConnection.writeBody(body: String) {
        OutputStreamWriter(outputStream, Charsets.UTF_8).use { it.write(body) }
    }

    private fun HttpURLConnection.readResponse(): String {
        val stream = if (responseCode >= 400) errorStream else inputStream
        return BufferedReader(stream.reader(Charsets.UTF_8)).use { it.readText() }
    }

    private fun encode(value: String): String = java.net.URLEncoder.encode(value, "UTF-8")

    private fun X509Certificate.sha1(): String {
        val digest = MessageDigest.getInstance("SHA-1").digest(encoded)
        return digest.joinToString("") { "%02x".format(it) }
    }
}
