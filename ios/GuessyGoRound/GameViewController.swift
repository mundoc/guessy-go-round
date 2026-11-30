import UIKit
import WebKit

/// Hosts the bundled index.html in a full-screen web view.
///
/// The page is served from the app bundle under a custom scheme
/// (ggr://app/index.html) rather than file://, so it gets a normal origin:
/// localStorage persists, and the page's relative fetches work. The one
/// relative endpoint the game calls, /api/geo, is answered natively.
final class GameViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
    static let scheme = "ggr"
    private static let startURL = URL(string: "\(scheme)://app/index.html")!
    private static let background = UIColor(red: 14 / 255, green: 14 / 255, blue: 26 / 255, alpha: 1) // #0e0e1a

    private var webView: WKWebView!
    private let haptics = Haptics()

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .bottom }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    override func loadView() {
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(BundleSchemeHandler(), forURLScheme: Self.scheme)
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsInlineMediaPlayback = true
        config.websiteDataStore = .default()

        let content = config.userContentController
        content.add(self, name: "haptic")
        content.addUserScript(WKUserScript(source: Self.bridgeJS, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        #if DEBUG
        content.add(self, name: "log")
        content.addUserScript(WKUserScript(source: Self.debugLogJS, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        #endif

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = Self.background
        webView.scrollView.backgroundColor = Self.background
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsLinkPreview = false
        #if DEBUG
        if #available(iOS 16.4, *) { webView.isInspectable = true }  // Safari ▸ Develop ▸ Simulator
        #endif

        let root = UIView()
        root.backgroundColor = Self.background
        webView.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(webView)
        // Keep the game clear of the Dynamic Island / notch and the home indicator.
        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: root.safeAreaLayoutGuide.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: root.safeAreaLayoutGuide.trailingAnchor),
            webView.topAnchor.constraint(equalTo: root.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: root.safeAreaLayoutGuide.bottomAnchor),
        ])
        view = root
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        #if DEBUG
        DebugHooks.prepare(webView) { [weak self] in
            self?.webView.load(URLRequest(url: Self.startURL))
        }
        #else
        webView.load(URLRequest(url: Self.startURL))
        #endif
    }

    // MARK: - Navigation

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url else { return decisionHandler(.cancel) }
        if url.scheme == Self.scheme || url.scheme == "about" { return decisionHandler(.allow) }
        // Any outside link opens in Safari instead of replacing the game.
        if action.targetFrame?.isMainFrame ?? true { UIApplication.shared.open(url) }
        decisionHandler(.cancel)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.reload()  // iOS can kill the web process under memory pressure; come back instead of a blank screen
    }

    #if DEBUG
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DebugHooks.didFinish(webView)
    }
    #endif

    // MARK: - JS bridge

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        switch message.name {
        case "haptic":
            haptics.play(pattern: message.body)
        case "log":
            NSLog("[web] %@", String(describing: message.body))
        default:
            break
        }
    }

    /// Runs before the page's own scripts.
    private static let bridgeJS = """
    (() => {
      window.GGR_NATIVE_APP = true;
      // Launched like a home-screen app: hides the "Full Screen" / "Add to Home Screen" hint.
      try { Object.defineProperty(navigator, 'standalone', { get: () => true, configurable: true }); } catch (_) {}
      // iOS web views have no navigator.vibrate; route it to native haptics.
      navigator.vibrate = function (pattern) {
        try { window.webkit.messageHandlers.haptic.postMessage(pattern); } catch (_) {}
        return true;
      };
      // No text selection / long-press callouts — it's a game, not a page.
      const style = document.createElement('style');
      style.textContent = '*{-webkit-user-select:none;user-select:none;-webkit-touch-callout:none}' +
                          'input,textarea{-webkit-user-select:text;user-select:text}';
      document.addEventListener('DOMContentLoaded', () => document.head.appendChild(style));
    })();
    """

    #if DEBUG
    private static let debugLogJS = """
    (() => {
      const send = (lvl, args) => { try { window.webkit.messageHandlers.log.postMessage(lvl + ': ' + args.map(a => {
        try { return typeof a === 'string' ? a : JSON.stringify(a); } catch (_) { return String(a); } }).join(' ')); } catch (_) {} };
      for (const lvl of ['log', 'warn', 'error']) { const o = console[lvl]; console[lvl] = (...a) => { send(lvl, a); o.apply(console, a); }; }
      window.addEventListener('error', e => send('uncaught', [e.message + ' @' + e.lineno]));
    })();
    """
    #endif
}
