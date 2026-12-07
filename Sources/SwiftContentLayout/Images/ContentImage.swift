//
//  ContentImage.swift
//  SwiftContentLayout
//
//  Copyright © 2026 Brian Arnold. Licensed under the MIT License.
//

import SwiftUI

/// A picture by name, as the environment's resolvers find it (`contentImages(_:)`): at its own
/// size, or smaller to fit, keeping its proportions. A name no resolver finds shows as a missing
/// image (`MissingContentImage`). `label` is what VoiceOver reads; without one, the picture is
/// hidden from it, as decoration.
public struct ContentImage: View {

    let name: String
    let label: String?

    @Environment(\.contentImageResolver) private var resolver

    public init(_ name: String, label: String? = nil) {
        self.name = name
        self.label = label
    }

    public var body: some View {
        Group {
            if let source = resolver.resolve(name) {
                source.image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: source.size?.width, maxHeight: source.size?.height)
            } else {
                MissingContentImage(name: name)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(label ?? ""))
        .accessibilityHidden(label == nil)
    }
}

/// What shows in place of a picture that can't be found: a light gray box with a picture
/// symbol and "Missing Image", and in debug builds the picture's name, so a mistyped name is
/// easy to find.
public struct MissingContentImage: View {

    let name: String

    /// The box's smallest size: a standard touch target, 44 points square.
    public static let minimumSize = CGSize(width: 44, height: 44)

    public init(name: String) {
        self.name = name
    }

    public var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "photo")
                .font(.body)
            Text("Missing Image")
                .font(.caption2)
            #if DEBUG
            Text(name)
                .font(.caption2.monospaced())
                .lineLimit(1)
                .truncationMode(.middle)
            #endif
        }
        .foregroundStyle(.secondary)
        .padding(6)
        .frame(minWidth: Self.minimumSize.width, minHeight: Self.minimumSize.height)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 4))
    }
}
