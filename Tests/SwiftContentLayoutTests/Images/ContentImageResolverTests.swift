//
//  ContentImageResolverTests.swift
//  SwiftContentLayoutTests
//
//  Copyright © 2026 Brian Arnold. Licensed under the MIT License.
//

import Foundation
import SwiftUI
import Testing
@testable import SwiftContentLayout

/// Finding pictures by name through chained resolvers.
@MainActor
struct ContentImageResolverTests {

    /// A resolver that finds only `name`, at a size that tells the resolvers apart.
    private func finding(_ name: String, width: CGFloat) -> ContentImageResolver {
        ContentImageResolver { candidate in
            candidate == name ? ContentImageSource(image: Image(systemName: "circle"), size: CGSize(width: width, height: 1)) : nil
        }
    }

    @Test func noneFindsNothing() {
        #expect(ContentImageResolver.none.resolve("Anything") == nil)
    }

    @Test func theInnerResolverIsAskedFirst() {
        let inner = finding("Coin", width: 1)
        let outer = finding("Coin", width: 2)
        #expect(inner.then(outer).resolve("Coin")?.size?.width == 1)
    }

    @Test func theOuterResolverFindsWhatTheInnerDoesnt() {
        let chained = finding("Coin", width: 1).then(finding("Card", width: 2))
        #expect(chained.resolve("Card")?.size?.width == 2)
        #expect(chained.resolve("Missing") == nil)
    }

    @Test func chainingNoneChangesNothing() {
        #expect(ContentImageResolver.none.then(finding("Coin", width: 3)).resolve("Coin")?.size?.width == 3)
        #expect(finding("Coin", width: 3).then(.none).resolve("Coin")?.size?.width == 3)
    }

    @Test func assetsFindNothingInABundleWithoutThem() {
        #expect(ContentImageResolver.assets(in: Bundle(for: BundleToken.self)).resolve("NoSuchImage") == nil)
    }
}

private final class BundleToken {}
