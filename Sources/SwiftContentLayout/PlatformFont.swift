//
//  PlatformFont.swift
//  SwiftContentLayout
//
//  Copyright © 2026 Brian Arnold. Licensed under the MIT License.
//

import Foundation
#if os(macOS)
import AppKit

/// The platform's font class: `NSFont` on the Mac, `UIFont` on iPad, iPhone and Vision Pro.
public typealias PlatformFont = NSFont
#else
import UIKit

/// The platform's font class: `NSFont` on the Mac, `UIFont` on iPad, iPhone and Vision Pro.
public typealias PlatformFont = UIFont
#endif

public extension PlatformFont {

    /// How wide `text` is on one line in this font, rounded up to a whole point.
    func lineWidth(of text: String) -> CGFloat {
        ceil((text as NSString).size(withAttributes: [.font: self]).width)
    }

    /// How wide `text`'s longest word is in this font: the narrowest a column can be without
    /// breaking a word.
    func longestWordWidth(of text: String) -> CGFloat {
        text.split(whereSeparator: \.isWhitespace).map { lineWidth(of: String($0)) }.max() ?? 0
    }
}
