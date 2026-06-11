import ImageIO
import UIKit

final class ImageMemoryCache {
    static let shared = ImageMemoryCache()

    private let cache = NSCache<NSString, UIImage>()

    private init() {
        cache.countLimit = 80
        cache.totalCostLimit = 120 * 1024 * 1024
    }

    func image(for data: Data) -> UIImage? {
        let key = cacheKey(for: data, suffix: "full")

        if let cachedImage = cache.object(forKey: key) {
            return cachedImage
        }

        guard let image = UIImage(data: data) else {
            return nil
        }

        cache.setObject(image, forKey: key, cost: imageCost(image))
        return image
    }

    func thumbnail(for data: Data, maxPixelSize: CGFloat) -> UIImage? {
        let roundedPixelSize = Int(maxPixelSize.rounded(.up))
        let key = cacheKey(for: data, suffix: "thumb-\(roundedPixelSize)")

        if let cachedImage = cache.object(forKey: key) {
            return cachedImage
        }

        let options = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, options) else {
            return image(for: data)
        }

        let thumbnailOptions = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: roundedPixelSize
        ] as CFDictionary

        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions) else {
            return image(for: data)
        }

        let image = UIImage(cgImage: cgImage)
        cache.setObject(image, forKey: key, cost: imageCost(image))
        return image
    }

    private func cacheKey(for data: Data, suffix: String) -> NSString {
        "\(data.count)-\(data.hashValue)-\(suffix)" as NSString
    }

    private func imageCost(_ image: UIImage) -> Int {
        guard let cgImage = image.cgImage else {
            return 1
        }

        return cgImage.bytesPerRow * cgImage.height
    }
}
