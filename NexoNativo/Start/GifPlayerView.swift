import SwiftUI
import WebKit

struct GifPlayerView: UIViewRepresentable {
    let gifName: String

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.backgroundColor = .black
        webView.isUserInteractionEnabled = false
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never // 👈 Crucial para el notch

        // Buscamos el archivo
        guard let url = Bundle.main.url(forResource: gifName, withExtension: "gif"),
              let data = try? Data(contentsOf: url) else {
            return webView
        }

        // 📝 Inyectamos HTML/CSS para forzar el "Full Screen" real
        let base64 = data.base64EncodedString()
        let html = """
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
            <style>
                body {
                    margin: 0;
                    padding: 0;
                    background-color: black;
                    overflow: hidden;
                }
                .gif-container {
                    background-image: url(data:image/gif;base64,\(base64));
                    background-position: center;
                    background-repeat: no-repeat;
                    background-size: cover; /* 👈 Esto lo estira como fondo */
                    width: 100vw;
                    height: 100vh;
                }
            </style>
        </head>
        <body>
            <div class="gif-container"></div>
        </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: nil)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
