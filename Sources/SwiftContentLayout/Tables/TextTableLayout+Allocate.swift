//
//  TextTableLayout+Allocate.swift
//  SwiftContentLayout
//
//  Copyright © 2026 Brian Arnold. Licensed under the MIT License.
//

import CoreGraphics

extension TextTableLayout {

    /// The columns' widths in `width`. A table that fits on one line takes only the width it
    /// needs: every column as wide as the widest, if that fits, otherwise each at its natural
    /// width. A table that doesn't fills `width`: sparse columns at their natural width, the rest
    /// by amount of text, none below its minimum or above its natural width.
    public static func allocate(width: CGFloat, natural: [CGFloat], minimum: [CGFloat], text: [CGFloat]) -> [CGFloat] {
        let count = natural.count
        guard count > 0 else { return [] }
        let widest = natural.max() ?? 0
        if widest * CGFloat(count) <= width {
            return Array(repeating: widest, count: count)
        }
        if natural.reduce(0, +) <= width {
            return natural
        }
        var widths = Array(repeating: CGFloat(0), count: count)
        var fixed = sparseColumns(width: width, natural: natural, widths: &widths)
        shareDenseColumns(width: width, natural: natural, minimum: minimum, text: text, widths: &widths, fixed: &fixed)
        return widths
    }

    /// Fixes the sparse columns, those that fit on one line within an even share of what's
    /// left, at their natural widths, and returns them.
    private static func sparseColumns(width: CGFloat, natural: [CGFloat], widths: inout [CGFloat]) -> Set<Int> {
        var fixed = Set<Int>()
        var changed = true
        while changed {
            changed = false
            let open = natural.indices.filter { !fixed.contains($0) }
            guard !open.isEmpty else { break }
            let remaining = width - fixed.reduce(0) { $0 + widths[$1] }
            let share = remaining / CGFloat(open.count)
            for column in open where natural[column] <= share {
                widths[column] = natural[column]
                fixed.insert(column)
                changed = true
            }
        }
        return fixed
    }

    /// Shares what's left among the dense columns by amount of text. A column whose share is
    /// below its minimum takes its minimum; one whose share is more than it needs on one line
    /// takes its natural width; then the rest is shared out again.
    private static func shareDenseColumns(width: CGFloat, natural: [CGFloat], minimum: [CGFloat], text: [CGFloat],
                                          widths: inout [CGFloat], fixed: inout Set<Int>) {
        var open = natural.indices.filter { !fixed.contains($0) }
        while !open.isEmpty {
            let remaining = width - fixed.reduce(0) { $0 + widths[$1] }
            let total = open.reduce(0) { $0 + max(text[$1], 1) }
            let share = { (column: Int) in remaining * max(text[column], 1) / total }
            let short = open.filter { share($0) < minimum[$0] }
            let roomy = open.filter { share($0) > natural[$0] }
            if short.isEmpty && roomy.isEmpty {
                for column in open { widths[column] = share(column) }
                return
            }
            for column in short {
                widths[column] = minimum[column]
                fixed.insert(column)
            }
            for column in roomy where !fixed.contains(column) {
                widths[column] = natural[column]
                fixed.insert(column)
            }
            open = open.filter { !fixed.contains($0) }
        }
    }
}
