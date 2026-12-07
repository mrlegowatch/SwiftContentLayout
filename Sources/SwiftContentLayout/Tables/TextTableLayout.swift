//
//  TextTableLayout.swift
//  SwiftContentLayout
//
//  Copyright © 2026 Brian Arnold. Licensed under the MIT License.
//

import SwiftUI

/// Lays out a table's cells in rows of `columns`, in order, with spanning views (`TableSpan`:
/// rules, group labels) between rows across the full width. Each row is as tall as its tallest
/// cell; cells sit at the top of their row, at their alignment (`TableCellAlignment`).
///
/// Column widths: a table whose cells all fit on one line takes only the width it needs, every
/// column as wide as the widest if that fits, otherwise each at its own width; its container
/// places it (a frame with an infinite maximum width centers it). A table that doesn't fit fills
/// the width: a sparse column, one whose cells all fit on one line within an even share of the
/// width, gets exactly that natural width, never wrapping, and the rest of the width goes to the
/// other columns in proportion to how much text each holds, none narrower than its minimum
/// (`TableColumnMinimum`) and none wider than it needs on one line.
///
/// The table is never narrower than its columns' minimums together, and that's its ideal width
/// (its width when none is proposed), so in `ViewThatFits`, which chooses by ideal size, it gives
/// way to an alternative when they don't fit.
public struct TextTableLayout: Layout {
    public let columns: Int

    public init(columns: Int) {
        self.columns = columns
    }

    public struct Cache {
        var width: CGFloat?
        var widths: [CGFloat] = []
        var measures: ColumnMeasures?
    }

    public func makeCache(subviews: Subviews) -> Cache { Cache() }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        let measures = columnMeasures(subviews, cache: &cache)
        let minimum = measures.minimum.reduce(0, +)
        let widths = columnWidths(for: max(proposal.width ?? minimum, minimum), cache: &cache)
        let width = widths.reduce(0, +)
        var height: CGFloat = 0
        for item in items(subviews) {
            switch item {
            case .span(let span): height += span.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
            case .row(let row): height += rowHeight(row, widths: widths)
            }
        }
        return CGSize(width: width, height: height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        _ = columnMeasures(subviews, cache: &cache)
        let widths = columnWidths(for: bounds.width, cache: &cache)
        var y = bounds.minY
        for item in items(subviews) {
            switch item {
            case .span(let span):
                let size = span.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
                span.place(at: CGPoint(x: bounds.minX, y: y), anchor: .topLeading,
                           proposal: ProposedViewSize(width: bounds.width, height: size.height))
                y += size.height
            case .row(let row):
                let height = rowHeight(row, widths: widths)
                var x = bounds.minX
                for (column, cell) in row.enumerated() {
                    place(cell, at: CGPoint(x: x, y: y), width: widths[column], height: height)
                    x += widths[column]
                }
                y += height
            }
        }
    }

    /// Places a cell in its column at its alignment, offered the column's width.
    private func place(_ cell: LayoutSubview, at origin: CGPoint, width: CGFloat, height: CGFloat) {
        let proposal = ProposedViewSize(width: width, height: height)
        let cellWidth = min(cell.sizeThatFits(ProposedViewSize(width: width, height: nil)).width, width)
        let offset = cell[TableCellAlignment.self].offset(width: cellWidth, in: width)
        cell.place(at: CGPoint(x: origin.x + offset, y: origin.y), anchor: .topLeading, proposal: proposal)
    }

    // MARK: Rows

    private enum Item {
        case span(LayoutSubview)
        case row([LayoutSubview])
    }

    /// The subviews as spanning views and rows of up to `columns` cells, in order.
    private func items(_ subviews: Subviews) -> [Item] {
        var items: [Item] = []
        var row: [LayoutSubview] = []
        for subview in subviews {
            if subview[TableSpan.self] {
                if !row.isEmpty { items.append(.row(row)); row = [] }
                items.append(.span(subview))
            } else {
                row.append(subview)
                if row.count == columns { items.append(.row(row)); row = [] }
            }
        }
        if !row.isEmpty { items.append(.row(row)) }
        return items
    }

    private func rowHeight(_ row: [LayoutSubview], widths: [CGFloat]) -> CGFloat {
        row.enumerated().map { column, cell in
            cell.sizeThatFits(ProposedViewSize(width: widths[column], height: nil)).height
        }.max() ?? 0
    }

    // MARK: Column widths

    /// Each column's widest cell on one line, its minimum, and how much text it holds.
    struct ColumnMeasures {
        var natural: [CGFloat]
        var minimum: [CGFloat]
        var text: [CGFloat]
    }

    private func columnMeasures(_ subviews: Subviews, cache: inout Cache) -> ColumnMeasures {
        if let measures = cache.measures { return measures }
        let count = max(columns, 0)
        var measures = ColumnMeasures(natural: Array(repeating: 0, count: count),
                                      minimum: Array(repeating: 0, count: count),
                                      text: Array(repeating: 0, count: count))
        guard count > 0 else { return measures }
        for (index, cell) in subviews.filter({ !$0[TableSpan.self] }).enumerated() {
            let column = index % count
            let width = cell.sizeThatFits(.unspecified).width
            measures.natural[column] = max(measures.natural[column], width)
            measures.minimum[column] = max(measures.minimum[column], cell[TableColumnMinimum.self] ?? width)
            measures.text[column] += width
        }
        cache.measures = measures
        return measures
    }

    private func columnWidths(for width: CGFloat, cache: inout Cache) -> [CGFloat] {
        if cache.width == width, cache.widths.count == columns { return cache.widths }
        guard let measures = cache.measures else { return [] }
        let widths = Self.allocate(width: width, natural: measures.natural, minimum: measures.minimum, text: measures.text)
        cache.width = width
        cache.widths = widths
        return widths
    }
}
