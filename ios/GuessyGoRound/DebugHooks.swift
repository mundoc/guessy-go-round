#if DEBUG
import Foundation
import WebKit

/// Debug-build-only switches, set as environment variables when launching from
/// the command line (SIMCTL_CHILD_<NAME>=... xcrun simctl launch ...):
///   GGR_BLOCK_STATS=1   block uploads to the stats sheet (for screenshot runs)
///   GGR_EVAL_JS=<js>    run this JavaScript once the page has loaded
enum DebugHooks {
    private static let env = ProcessInfo.processInfo.environment

    static func prepare(_ webView: WKWebView, then load: @escaping () -> Void) {
        guard env["GGR_BLOCK_STATS"] == "1" else { return load() }
        let rules = #"[{"trigger":{"url-filter":"script\\.google\\.com"},"action":{"type":"block"}}]"#
        WKContentRuleListStore.default().compileContentRuleList(forIdentifier: "block-stats", encodedContentRuleList: rules) { list, error in
            if let list { webView.configuration.userContentController.add(list) }
            NSLog("[debug] stats blocked: %@", list != nil ? "yes" : "no (\(String(describing: error)))")
            load()
        }
    }

    static func didFinish(_ webView: WKWebView) {
        guard let js = env["GGR_EVAL_JS"], !js.isEmpty else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            webView.evaluateJavaScript(js) { result, error in
                NSLog("[debug] eval result: %@ error: %@", String(describing: result), String(describing: error))
            }
        }
    }
}
#endif
