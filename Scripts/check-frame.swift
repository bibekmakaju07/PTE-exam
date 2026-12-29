import Foundation
import CoreGraphics
import ImageIO

// Sample the app area below the status bar, ignoring the home indicator.
let url = URL(fileURLWithPath: CommandLine.arguments[1])
guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { exit(1) }
var pixels = [UInt8](repeating: 0, count: 128 * 256)
pixels.withUnsafeMutableBytes { bytes in
    let context = CGContext(data: bytes.baseAddress, width: 128, height: 256, bitsPerComponent: 8,
                            bytesPerRow: 128, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!
    context.interpolationQuality = .high
    context.draw(image, in: CGRect(x: 0, y: 0, width: 128, height: 256))
}
let content = pixels[(24 * 128)..<(232 * 128)]
guard content.contains(where: { $0 > 55 }) else { exit(1) }
