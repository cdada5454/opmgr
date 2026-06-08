import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct CardInfo: Identifiable {
    var id = UUID().uuidString
    var title: String
    var message: String
}

@MainActor
enum InfoCardTapSuppression {
    private static var suppressUntil = Date.distantPast

    static func mark(duration: TimeInterval = 1.2) {
        suppressUntil = Date().addingTimeInterval(duration)
    }

    static func shouldSuppressTap() -> Bool {
        Date() < suppressUntil
    }
}

struct InfoCardButton<Label: View>: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var message: String
    var action: () -> Void
    @ViewBuilder var label: () -> Label
    @State private var cardInfo: CardInfo?
    @State private var suppressNextTap = false

    var body: some View {
        label()
            .contentShape(Rectangle())
            .onTapGesture {
                if suppressNextTap || InfoCardTapSuppression.shouldSuppressTap() {
                    suppressNextTap = false
                    return
                }
                action()
            }
            .onLongPressGesture(minimumDuration: 0.55) {
                suppressNextTap = true
                InfoCardTapSuppression.mark()
                cardInfo = CardInfo(title: title, message: message)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    suppressNextTap = false
                }
            }
            .accessibilityAddTraits(.isButton)
            .alert(item: $cardInfo) { info in
                Alert(
                    title: Text(verbatim: info.title.appLocalized(language)),
                    message: Text(verbatim: info.message.appLocalized(language)),
                    dismissButton: .default(Text(verbatim: "OK".appLocalized(language)))
                )
            }
    }
}
extension View {
    func navigationBarLongPress(title: String, perform action: @escaping () -> Void) -> some View {
        background(NavigationBarLongPressInstaller(title: title, action: action))
    }
}

struct NavigationBarLongPressInstaller: UIViewControllerRepresentable {
    var title: String
    var action: () -> Void

    func makeUIViewController(context: Context) -> Controller {
        let controller = Controller()
        controller.onResolveNavigationController = {
            context.coordinator.attachIfNeeded(to: controller.navigationController)
        }
        return controller
    }

    func updateUIViewController(_ uiViewController: Controller, context: Context) {
        context.coordinator.title = title
        context.coordinator.action = action
        context.coordinator.attachIfNeeded(to: uiViewController.navigationController)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(title: title, action: action)
    }

    final class Controller: UIViewController {
        var onResolveNavigationController: (() -> Void)?

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            onResolveNavigationController?()
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            onResolveNavigationController?()
        }

        override func didMove(toParent parent: UIViewController?) {
            super.didMove(toParent: parent)
            DispatchQueue.main.async { [weak self] in
                self?.onResolveNavigationController?()
            }
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var title: String
        var action: () -> Void
        private weak var navigationController: UINavigationController?
        private let hitView = UIView(frame: .zero)
        private lazy var recognizer: UILongPressGestureRecognizer = {
            let recognizer = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
            recognizer.minimumPressDuration = 0.45
            recognizer.cancelsTouchesInView = false
            recognizer.delegate = self
            return recognizer
        }()

        init(title: String, action: @escaping () -> Void) {
            self.title = title
            self.action = action
            super.init()
            hitView.backgroundColor = .clear
            hitView.isUserInteractionEnabled = true
            hitView.addGestureRecognizer(recognizer)
        }

        deinit {
            hitView.removeFromSuperview()
        }

        func attachIfNeeded(to navigationController: UINavigationController?) {
            if self.navigationController !== navigationController {
                hitView.removeFromSuperview()
                self.navigationController = navigationController
                navigationController?.view.addSubview(hitView)
            } else if hitView.superview == nil {
                navigationController?.view.addSubview(hitView)
            }
            updateHitFrame()
        }

        @objc private func handleLongPress(_ recognizer: UILongPressGestureRecognizer) {
            guard recognizer.state == .began else { return }
            action()
        }

        private func updateHitFrame() {
            guard let navigationController,
                  let rootView = navigationController.view,
                  let navigationBar = navigationController.navigationBar as UINavigationBar? else {
                hitView.frame = .zero
                return
            }
            let frame = bestTitleFrame(in: navigationBar, rootView: rootView)
                ?? fallbackTitleFrame(navigationBar: navigationBar, rootView: rootView)
            hitView.frame = frame.insetBy(dx: -10, dy: -8)
            rootView.bringSubviewToFront(hitView)
        }

        private func bestTitleFrame(in navigationBar: UINavigationBar, rootView: UIView) -> CGRect? {
            let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
            let labels = titleLabels(in: navigationBar, navigationBar: navigationBar)
            let matchingLabels = labels.filter { label in
                let labelText = (label.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                return labelText == normalizedTitle || normalizedTitle.isEmpty
            }
            let candidates = matchingLabels.isEmpty ? labels : matchingLabels
            return candidates
                .map { $0.convert($0.bounds, to: rootView) }
                .max { lhs, rhs in
                    lhs.width * lhs.height < rhs.width * rhs.height
                }
        }

        private func titleLabels(in view: UIView, navigationBar: UINavigationBar) -> [UILabel] {
            var labels: [UILabel] = []
            if let label = view as? UILabel, isNavigationTitleLabel(label, in: navigationBar) {
                labels.append(label)
            }
            labels.append(contentsOf: view.subviews.flatMap { titleLabels(in: $0, navigationBar: navigationBar) })
            return labels
        }

        private func isNavigationTitleLabel(_ label: UILabel, in navigationBar: UINavigationBar) -> Bool {
            guard !label.isHidden, label.alpha > 0.01 else { return false }
            let frame = label.convert(label.bounds, to: navigationBar)
            guard frame.width > 8, frame.height > 8 else { return false }
            let text = (label.text ?? "").ifBlank("")
            guard !text.isEmpty else { return false }
            return label.font.pointSize >= 16
        }

        private func fallbackTitleFrame(navigationBar: UINavigationBar, rootView: UIView) -> CGRect {
            let font = UIFont.preferredFont(forTextStyle: .largeTitle)
            let width = min(
                max((title as NSString).size(withAttributes: [.font: font]).width, 44),
                max(navigationBar.bounds.width - 32, 44)
            )
            let height = min(max(font.lineHeight, 36), 48)
            let x: CGFloat = 16
            let y = max(navigationBar.bounds.height - height - 6, 0)
            return navigationBar.convert(CGRect(x: x, y: y, width: width, height: height), to: rootView)
        }
    }
}
extension View {
    @ViewBuilder
    func opmgrSurface(cornerRadius: CGFloat = 8) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            self.glassEffect(.regular, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            self
                .background(Color.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                )
        }
    }

    @ViewBuilder
    func opmgrTintedSurface(_ color: Color, cornerRadius: CGFloat = 8) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            self.glassEffect(.regular.tint(color), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            self.background(color, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }

    @ViewBuilder
    func opmgrFloatingSurface() -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            self.glassEffect(.regular, in: Capsule())
        } else {
            self.background(.thinMaterial, in: Capsule())
        }
    }

    @ViewBuilder
    func opmgrTransparentCapsule() -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            self.glassEffect(.regular.interactive(), in: Capsule())
        } else {
            self.background(.ultraThinMaterial, in: Capsule())
        }
    }

    @ViewBuilder
    func opmgrRowButtonStyle() -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            self.buttonStyle(.glass)
        } else {
            self.buttonStyle(.plain)
        }
    }

    @ViewBuilder
    func opmgrSecondaryButtonStyle() -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            self.buttonStyle(.glass)
        } else {
            self.buttonStyle(.bordered)
        }
    }

    @ViewBuilder
    func opmgrProminentButtonStyle() -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            self.buttonStyle(.glassProminent)
        } else {
            self.buttonStyle(.borderedProminent)
        }
    }

    @ViewBuilder
    func routerTextInput() -> some View {
        #if os(iOS)
        self.textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(.URL)
        #else
        self.autocorrectionDisabled()
        #endif
    }

    @ViewBuilder
    func numericInput() -> some View {
        #if os(iOS)
        self.keyboardType(.numberPad)
        #else
        self
        #endif
    }
}

extension String {
    var uciBool: Bool {
        ["1", "true", "yes", "on", "enabled"].contains(trimmingCharacters(in: .whitespacesAndNewlines).lowercased())
    }

    var listEditorText: String {
        components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
    }

    func ifBlank(_ fallback: String) -> String {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? fallback : self
    }

    var removingHexSeparators: String {
        filter { !$0.isWhitespace && $0 != ":" }
    }

    var asciiHexEncoded: String {
        unicodeScalars.map { String(format: "%02x", $0.value) }.joined()
    }

    var asciiHexDecoded: String {
        let cleaned = removingHexSeparators
        guard cleaned.count % 2 == 0 else { return "" }
        var bytes: [UInt8] = []
        var index = cleaned.startIndex
        while index < cleaned.endIndex {
            let next = cleaned.index(index, offsetBy: 2)
            guard let byte = UInt8(cleaned[index..<next], radix: 16) else { return "" }
            bytes.append(byte)
            index = next
        }
        return String(bytes: bytes, encoding: .utf8) ?? ""
    }
}

extension Array where Element == String {
    func element(at index: Int) -> String {
        indices.contains(index) ? self[index] : ""
    }

    func uniquedSorted() -> [String] {
        Array(Set(self)).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }
}
struct ActionGrid<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 108), spacing: 8)], spacing: 8) {
            content
        }
        .padding(.vertical, 4)
    }
}

struct ActionButton: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var symbol: String
    var action: () -> Void

    init(_ title: String, _ symbol: String, action: @escaping () -> Void) {
        self.title = title
        self.symbol = symbol
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Label(title.appLocalized(language), systemImage: symbol)
                .font(.subheadline)
                .frame(maxWidth: .infinity, minHeight: 36)
        }
        .opmgrSecondaryButtonStyle()
    }
}
