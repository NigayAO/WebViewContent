
import SwiftUI
import WebKit

public struct GrayPartViewRepresentable: UIViewRepresentable {
    
    public let grayURL: URL
    
    public var closeAction: () -> Void
    public var keepOpenAction: () -> Void

    public init(_ grayURL: URL, closeAction: @escaping() -> Void, keepOpenAction: @escaping() -> Void) {
        self.grayURL = grayURL
        self.closeAction = closeAction
        self.keepOpenAction = keepOpenAction
    }
    
    private var userAgentString: String {
        "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.0 Mobile/15E148 Safari/604.1"
    }
    
    public func makeUIView(context: Context) -> WKWebView {
        
        let config = WKWebViewConfiguration()
        
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsInlineMediaPlayback = true
        config.defaultWebpagePreferences.allowsContentJavaScript = true
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        config.websiteDataStore = WKWebsiteDataStore.default()
        
        let grayView = WKWebView(frame: .zero, configuration: config)
        
        grayView.customUserAgent = userAgentString
        grayView.backgroundColor = .black
        grayView.scrollView.isScrollEnabled = true
        grayView.allowsBackForwardNavigationGestures = true
        grayView.navigationDelegate = context.coordinator
        grayView.uiDelegate = context.coordinator
        grayView.load(URLRequest(url: grayURL))
        
        return grayView
    }
    
    public func updateUIView(_ uiView: WKWebView, context: Context) {}
}

extension GrayPartViewRepresentable {
    
    public final class GrayPartCoordinator: NSObject, WKUIDelegate, WKNavigationDelegate {
        
        private let parent: GrayPartViewRepresentable
        
        private var fullSizeOfValue: Int64 = 0
        
        init(parent: GrayPartViewRepresentable) {
            self.parent = parent
        }
        
        public func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
            if fullSizeOfValue == 0 {
               closeView()
            } else {
                keepOpened()
            }
        }
        
        public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            if fullSizeOfValue == 0 {
               closeView()
            } else {
                keepOpened()
            }
        }
        
        public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            if fullSizeOfValue == 0 {
               closeView()
            } else {
               keepOpened()
            }
            print("Page load failed with error: \(error.localizedDescription)")
        }
        
        private func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let url = navigationAction.request.url {
                if navigationAction.targetFrame == nil {
                    webView.load(URLRequest(url: url))
                    decisionHandler(.cancel)
                    return
                }
                
                if let scheme = url.scheme {
                    if (scheme != "https" && scheme != "http") || (scheme == "tg" || scheme == "telegram") {
                        if UIApplication.shared.canOpenURL(url) {
                            UIApplication.shared.open(url)
                        }
                    }
                }
            }
            
            decisionHandler(.allow)
        }
        
        public func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }
        
        private func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            let close = UIAlertAction(title: "Close", style: .default) { _ in completionHandler() }
            
            alert.addAction(close)
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootViewController = windowScene.windows.first?.rootViewController {
                rootViewController.present(alert, animated: true, completion: nil)
            } else {
                completionHandler()
            }
        }
        
        private func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if let urlResponse = navigationResponse.response as? HTTPURLResponse {
                print("Response status code: \(urlResponse.statusCode)")
                fullSizeOfValue += urlResponse.expectedContentLength
                
                if urlResponse.statusCode < 200 || urlResponse.statusCode > 300 {
                    closeView()
                }
                
            } else {
                closeView()
            }
            
            decisionHandler(.allow)
        }
        
        private func closeView() {
            
        }
        
        private func keepOpened() {
            
        }
    }
    
    public func makeCoordinator() -> GrayPartCoordinator {
        GrayPartCoordinator(parent: self)
    }
}
