//
//  RemoteImageView.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 7. 4. 2026..
//

import SwiftUI

final class ImageCache {
    static let shared = ImageCache()

    private let cache = NSCache<NSString, UIImage>()

    private init() {
        cache.countLimit = 300
        cache.totalCostLimit = 150 * 1024 * 1024 // 150 MB
    }

    func image(for key: String) -> UIImage? {
        cache.object(forKey: key as NSString)
    }

    func insert(_ image: UIImage, for key: String, cost: Int = 0) {
        cache.setObject(image, forKey: key as NSString, cost: cost)
    }
}

struct RemoteImageView: View {
    let imagePath: String?

    @State private var loadedImage: UIImage?
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var currentTask: URLSessionDataTask?
    @State private var currentCacheKey: String?

    var body: some View {
        GeometryReader { geo in
            Group {
                if let uiImage = loadedImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else if isLoading {
                    ProgressView()
                        .frame(width: geo.size.width, height: geo.size.height)
                } else {
                    Image("noimg")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                }
            }
        }
        .onAppear { loadImage() }
        .onChange(of: imagePath) { _ in resetAndLoadImage() }
        .onDisappear { currentTask?.cancel() }
        .overlay(alignment: .bottom) {
            if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .padding(6)
                    .background(.black.opacity(0.7))
                    .foregroundColor(.white)
            }
        }
    }

    private func resetAndLoadImage() {
        currentTask?.cancel()
        loadedImage = nil
        errorMessage = nil
        isLoading = false
        currentCacheKey = nil
        loadImage()
    }

    private func loadImage() {
        guard let url = imagePath?.toImageURL() else {
            errorMessage = "Invalid URL"
            return
        }

        let cacheKey = url.absoluteString

        // If this exact image is already displayed, do nothing.
        if currentCacheKey == cacheKey, loadedImage != nil {
            return
        }

        // First check memory cache.
        if let cachedImage = ImageCache.shared.image(for: cacheKey) {
            print("Using cached image:", cacheKey)
            loadedImage = cachedImage
            errorMessage = nil
            isLoading = false
            currentCacheKey = cacheKey
            return
        }

        currentTask?.cancel()

        print("Loading image from:", cacheKey)
        isLoading = true
        errorMessage = nil
        currentCacheKey = cacheKey

        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 30

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                // Ignore old/cancelled responses if the view has moved to another image.
                guard currentCacheKey == cacheKey else {
                    return
                }

                isLoading = false

                if let error = error as? URLError, error.code == .cancelled {
                    return
                }

                if let error = error {
                    print("Image load error:", error.localizedDescription)
                    self.errorMessage = error.localizedDescription
                    return
                }

                if let http = response as? HTTPURLResponse {
                    print("HTTP status:", http.statusCode)
                    print("MIME type:", http.mimeType ?? "nil")
                }

                guard let data = data else {
                    self.errorMessage = "No data returned"
                    return
                }

                guard let image = UIImage(data: data) else {
                    self.errorMessage = "Data is not a valid image"
                    print("Returned data length:", data.count)

                    if let text = String(data: data.prefix(200), encoding: .utf8) {
                        print("Response preview:", text)
                    }

                    return
                }

                ImageCache.shared.insert(image, for: cacheKey, cost: data.count)
                self.loadedImage = image
            }
        }

        currentTask = task
        task.resume()
    }
}
