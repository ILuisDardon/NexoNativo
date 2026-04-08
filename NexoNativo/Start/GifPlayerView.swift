//
//  VideoPlayerView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//

import SwiftUI
import WebKit

struct GifPlayerView: UIViewRepresentable {
    let gifName: String

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        webView.isUserInteractionEnabled = false // Para que no interfiera con los botones
        
        // Cargamos el GIF desde los Assets
        if let url = Bundle.main.url(forResource: gifName, withExtension: "gif") {
            let data = try? Data(contentsOf: url)
            webView.load(
                data!,
                mimeType: "image/gif",
                characterEncodingName: "UTF-8",
                baseURL: url.deletingLastPathComponent()
            )
        }
        
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
