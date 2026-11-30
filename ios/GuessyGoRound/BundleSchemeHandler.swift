import Foundation
import WebKit

/// Serves ggr://app/... from the app bundle.
///
/// - /api/geo answers like the Netlify edge function ({"country":"DE"}), using
///   the phone's region setting instead of the request's IP location.
/// - Every other path returns the bundled index.html. That includes the page's
///   own "has the live page changed?" check, which therefore never sees a change:
///   the app only updates through the App Store.
final class BundleSchemeHandler: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url else { return }
        let body: Data
        let mime: String

        if url.path == "/api/geo" {
            let region: String?
            if #available(iOS 16, *) { region = Locale.current.region?.identifier } else { region = Locale.current.regionCode }
            let code = (region?.count == 2) ? region!.uppercased() : nil
            body = (try? JSONSerialization.data(withJSONObject: ["country": code as Any])) ?? Data("{}".utf8)
            mime = "application/json"
        } else if let file = Bundle.main.url(forResource: "index", withExtension: "html"),
                  let data = try? Data(contentsOf: file) {
            body = data
            mime = "text/html"
        } else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }

        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: [
            "Content-Type": "\(mime); charset=utf-8",
            "Content-Length": String(body.count),
            "Cache-Control": "no-store",
        ])!
        task.didReceive(response)
        task.didReceive(body)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}
