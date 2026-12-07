//
//  ContentImageResolver.swift
//  SwiftContentLayout
//
//  Copyright © 2026 Brian Arnold. Licensed under the MIT License.
//

import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// A picture a resolver found for a name: the image, and its size in points if it has one of
/// its own (a picture from a file at a known scale, say). With none, it fills the width offered,
/// keeping its proportions.
public struct ContentImageSource {
    public let image: Image
    public let size: CGSize?

    public init(image: Image, size: CGSize? = nil) {
        self.image = image
        self.size = size
    }
}

/// Finds the picture for a name, or nil if it has none. Resolvers are chained through the
/// environment (`contentImages(_:)`): the innermost is asked first, then each one outside it.
public struct ContentImageResolver: Sendable {

    public typealias Resolve = @MainActor @Sendable (String) -> ContentImageSource?

    private let resolvers: [Resolve]

    public init(_ resolve: @escaping Resolve) {
        resolvers = [resolve]
    }

    private init(resolvers: [Resolve]) {
        self.resolvers = resolvers
    }

    /// Finds nothing: every name shows as a missing image.
    public static let none = ContentImageResolver(resolvers: [])

    /// The images in a bundle's asset catalog or resources, at their own sizes.
    public static func assets(in bundle: Bundle) -> ContentImageResolver {
        ContentImageResolver { name in
            guard let image = PlatformImage.named(name, in: bundle) else { return nil }
            return ContentImageSource(image: Image(name, bundle: bundle), size: image.size)
        }
    }

    /// This resolver, then `outer` for the names it doesn't find.
    public func then(_ outer: ContentImageResolver) -> ContentImageResolver {
        ContentImageResolver(resolvers: resolvers + outer.resolvers)
    }

    /// The first picture any of the resolvers finds for the name.
    @MainActor public func resolve(_ name: String) -> ContentImageSource? {
        for resolve in resolvers {
            if let source = resolve(name) { return source }
        }
        return nil
    }
}

public extension EnvironmentValues {
    /// How `ContentImage` finds pictures by name; finds none by default.
    @Entry var contentImageResolver = ContentImageResolver.none
}

public extension View {

    /// Resolves the names of `ContentImage`s in this view with `resolver` first, then with any
    /// resolvers set outside it.
    func contentImages(_ resolver: ContentImageResolver) -> some View {
        transformEnvironment(\.contentImageResolver) { outer in
            outer = resolver.then(outer)
        }
    }

    /// Resolves the names of `ContentImage`s in this view with `resolve` first, then with any
    /// resolvers set outside it.
    func contentImages(_ resolve: @escaping ContentImageResolver.Resolve) -> some View {
        contentImages(ContentImageResolver(resolve))
    }
}

#if os(macOS)
typealias PlatformImage = NSImage

extension NSImage {
    static func named(_ name: String, in bundle: Bundle) -> NSImage? {
        bundle.image(forResource: name)
    }
}
#else
typealias PlatformImage = UIImage

extension UIImage {
    static func named(_ name: String, in bundle: Bundle) -> UIImage? {
        UIImage(named: name, in: bundle, with: nil)
    }
}
#endif
