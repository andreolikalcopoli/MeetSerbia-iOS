//
//  ImageDowloader.swift
//  mts Meet Serbia
//
//  Created by Nemanja Ducic on 12.8.24..
//

import Foundation
import UIKit
import FirebaseStorage



class ImageDownloader {
    private let storageRef = Storage.storage().reference()
    private let fileManager = FileManager.default
    private let cacheDirectory: URL
    
    init() {
        cacheDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
    }

    func downloadImages(model: [String], completion: @escaping ([UIImage]?, Error?) -> Void) {
        var downloadedImages = [UIImage?](repeating: nil, count: model.count)
        let dispatchGroup = DispatchGroup()

        for (index, imgPath) in model.enumerated() {
            let cacheFileURL = cacheDirectory.appendingPathComponent(imgPath)
            
            if let cachedImage = loadImageFromDisk(fileURL: cacheFileURL) {
                downloadedImages[index] = cachedImage
            } else {
                dispatchGroup.enter()
                self.storageRef.child(imgPath).getData(maxSize: 5 * 1024 * 1024) { imageData, error in
                    defer {
                        dispatchGroup.leave()
                    }

                    if let imageData = imageData, let image = UIImage(data: imageData) {
                        self.saveImageToDisk(image: image, fileURL: cacheFileURL)
                        downloadedImages[index] = image
                    } else {
                        if let error = error {
                            print("Error downloading image: \(error.localizedDescription)")
                        }
                    }
                }
            }
        }

        dispatchGroup.notify(queue: .main) {
            let filteredImages = downloadedImages.compactMap { $0 }
            print("All images have been processed. Total images: \(filteredImages.count)")
            if filteredImages.isEmpty {
                completion([UIImage(named: "noimg")!], nil)
                
            } else {
                completion(filteredImages, nil)
                
            }
        }
    }

    private func saveImageToDisk(image: UIImage, fileURL: URL) {
        let cacheDir = fileURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: cacheDir.path) {
            do {
                try fileManager.createDirectory(at: cacheDir, withIntermediateDirectories: true, attributes: nil)
                print("Created cache directory: \(cacheDir.path)")
            } catch {
                print("Error creating cache directory: \(error.localizedDescription)")
                return
            }
        }
        
        guard let imageData = image.jpegData(compressionQuality: 1.0) else {
            print("Error converting image to JPEG data")
            return
        }
        do {
            try imageData.write(to: fileURL, options: .atomic)
            print("Image saved to disk: \(fileURL.path)")
        } catch {
            print("Error saving image to disk: \(error.localizedDescription)")
        }
    }


    private func loadImageFromDisk(fileURL: URL) -> UIImage? {
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        let image = UIImage(contentsOfFile: fileURL.path)
        return image
    }
}

