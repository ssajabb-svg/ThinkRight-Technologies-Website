import UIKit
import WebKit
import SafariServices

final class ClockViewController: UIViewController, WKUIDelegate, WKNavigationDelegate {
    static let version = "1.9.9"

    private(set) var web: WKWebView!
    private let bridge = Bridge()

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }

    static var deviceName: String { UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone" }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []      // Azan plays without a tap
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        let ucc = WKUserContentController()
        ucc.addScriptMessageHandler(bridge, contentWorld: .page, name: "clock")
        ucc.addUserScript(WKUserScript(source: Shim.source, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController = ucc

        let w = WKWebView(frame: view.bounds, configuration: config)
        w.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        w.isOpaque = false
        w.backgroundColor = .black
        w.scrollView.backgroundColor = .black
        w.scrollView.contentInsetAdjustmentBehavior = .never
        w.scrollView.bounces = false
        w.uiDelegate = self
        w.navigationDelegate = self
        if #available(iOS 16.4, *) { w.isInspectable = true }
        view.addSubview(w)
        web = w
        bridge.host = self
        loadClock()
    }

    // MARK: - Loading the clock page

    private func loadClock() {
        do {
            let dir = try prepareWebFolder()
            web.loadFileURL(dir.appendingPathComponent("AzanClock.html"), allowingReadAccessTo: dir)
        } catch {
            web.loadHTMLString("<body style='background:#000;color:#fff;font:20px -apple-system;padding:40px'>The clock could not start: \(error.localizedDescription)</body>", baseURL: nil)
        }
    }

    /// Copies the bundled Web folder (page, Azan, Ziyarat recordings) once per version,
    /// then writes the clock page with the small iPhone/iPad changes.
    private func prepareWebFolder() throws -> URL {
        let fm = FileManager.default
        guard let src = Bundle.main.url(forResource: "Web", withExtension: nil) else {
            throw NSError(domain: "Clock", code: 1, userInfo: [NSLocalizedDescriptionKey: "Web folder missing from the app"])
        }
        let support = try fm.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        let dst = support.appendingPathComponent("ClockWeb-\(Self.version)", isDirectory: true)
        if !fm.fileExists(atPath: dst.appendingPathComponent("audio/al_ghadeer.m4a").path) {
            try? fm.removeItem(at: dst)
            try fm.copyItem(at: src, to: dst)
            // Remove older versions.
            for old in (try? fm.contentsOfDirectory(at: support, includingPropertiesForKeys: nil)) ?? []
            where old.lastPathComponent.hasPrefix("ClockWeb-") && old.lastPathComponent != dst.lastPathComponent {
                try? fm.removeItem(at: old)
            }
        }
        var html = try String(contentsOf: src.appendingPathComponent("AzanClock.html"), encoding: .utf8)
        html = Self.adapt(html)
        try html.write(to: dst.appendingPathComponent("AzanClock.html"), atomically: true, encoding: .utf8)
        return dst
    }

    /// Labels only, plus pointing the page's reader calls at this app instead of a Windows/Android helper.
    static func adapt(_ page: String) -> String {
        let d = deviceName
        var h = page
        let swaps: [(String, String)] = [
            ("__LOCAL_READER_TOKEN__", "ios"),
            ("textContent='Windows v\(version)'", "textContent='\(d) v\(version)'"),
            ("src:'/audio/al_ghadeer.m4a'", "src:'audio/al_ghadeer.m4a'"),
            ("const onAndroid=/Android/i.test(navigator.userAgent)&&location.protocol!=='file:';", "const onAndroid=true;"),
            ("location.protocol==='file:'", "false"),
            ("Add voice from this computer", "Add voice from this \(d)"),
            ("That file is not an audio recording Edge can play.", "That file is not a recording this \(d) can play."),
            ("Could not save the recording on this computer.", "Could not save the recording on this \(d)."),
            ("Open Windows Wi-Fi settings", "Open Wi-Fi settings"),
            ("The Windows reader is unavailable. Reopen Start_Azan_Clock.cmd.", "The website reader is unavailable. Close the app and open it again."),
        ]
        for (a, b) in swaps { h = h.replacingOccurrences(of: a, with: b) }
        return h
    }

    // MARK: - Links and new windows ("Open website" in Settings)

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = navigationAction.request.url { openWebsite(url) }
        return nil
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else { decisionHandler(.allow); return }
        let scheme = url.scheme?.lowercased() ?? ""
        if scheme == "http" || scheme == "https" {
            // The clock page never leaves the screen; websites open in a viewer on top.
            if navigationAction.targetFrame?.isMainFrame ?? true { openWebsite(url); decisionHandler(.cancel); return }
        }
        decisionHandler(.allow)
    }

    func openWebsite(_ url: URL) {
        let scheme = url.scheme?.lowercased() ?? ""
        guard scheme == "https" || scheme == "http" else { return }
        let viewer = SFSafariViewController(url: url)
        viewer.dismissButtonStyle = .close
        present(viewer, animated: true)
    }

    // MARK: - JavaScript alerts / confirms from the page

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        present(a, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
        a.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        present(a, animated: true)
    }

    /// If the page's web process ever stops, start the clock again.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { loadClock() }
}

/// Runs before the clock page: sends the page's helper requests (/read, /ocr, /discover, /wifi, /speak …)
/// to the app, and hides buttons that do nothing on iPhone/iPad (Exit clock, Full screen).
enum Shim {
    static let source = #"""
    (function(){
      if (window.AbortSignal && !AbortSignal.timeout) AbortSignal.timeout = function(ms){ var c = new AbortController(); setTimeout(function(){ c.abort(); }, ms); return c.signal; };
      var native = window.fetch.bind(window);
      var routes = /^\/(read|ocr|discover|wifi|speak|exit|version|health|cast|qibla|notify|location)(\/|\?|$)/;
      window.fetch = function(input, init){
        var url = typeof input === 'string' ? input : (input && input.url) || '';
        if (typeof url === 'string' && url.charAt(0) === '/' && routes.test(url)) {
          init = init || {};
          var body = typeof init.body === 'string' ? init.body : '';
          var job = window.webkit.messageHandlers.clock.postMessage({ path: url, method: init.method || 'GET', body: body })
            .then(function(r){ return new Response(r.body, { status: r.status, headers: { 'Content-Type': r.type } }); });
          var signal = init.signal;
          if (!signal) return job;
          return new Promise(function(resolve, reject){
            if (signal.aborted) return reject(new DOMException('Aborted', 'AbortError'));
            signal.addEventListener('abort', function(){ reject(new DOMException('Aborted', 'AbortError')); });
            job.then(resolve, reject);
          });
        }
        return native(input, init);
      };
      document.addEventListener('DOMContentLoaded', function(){
        var s = document.createElement('style');
        s.textContent = '#exitClock,#fullscreen{display:none!important}';
        document.head.appendChild(s);
      });
    })();
    """#
}
