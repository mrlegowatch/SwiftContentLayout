//
//  TableLayoutKeys.swift
//  SwiftContentLayout
//
//  Copyright © 2026 Brian Arnold. Licensed under the MIT License.
//

import SwiftUI

/// The width below which a cell's column shouldn't go, given on each cell: for text, its longest
/// word and its padding. Nil, the default, for the cell's own width on one line, as a figure or
/// other fixed-size view needs.
public struct TableColumnMinimum: LayoutValueKey {
    public static let defaultValue: CGFloat? = nil
}

/// Marks a view that spans the table rather than taking a column: a rule between rows, or a
/// label for the rows after it. It's offered the table's width and is as tall as it needs.
public struct TableSpan: LayoutValueKey {
    public static let defaultValue = false
}

/// Where a cell sits in its column, when it's narrower than the column: at the leading edge by
/// default. A cell that takes all the width it's offered (text in a frame with an infinite
/// maximum width) aligns itself instead.
public struct TableCellAlignment: LayoutValueKey {
    public static let defaultValue = TableAlignment.leading
}

/// A cell's place in its column, following the reading direction.
public enum TableAlignment: Sendable, CaseIterable {
    case leading, center, trailing

    /// How far from its column's leading edge a cell of `width` sits in a column of `columnWidth`.
    public func offset(width: CGFloat, in columnWidth: CGFloat) -> CGFloat {
        let room = max(0, columnWidth - width)
        switch self {
        case .leading: return 0
        case .center: return room / 2
        case .trailing: return room
        }
    }
}

public extension View {

    /// Marks this view as spanning the table (`TableSpan`): a rule, or a group label.
    func tableSpan() -> some View {
        layoutValue(key: TableSpan.self, value: true)
    }

    /// Sets this cell's column minimum (`TableColumnMinimum`) and its alignment in its column
    /// (`TableCellAlignment`).
    func tableCell(minimum: CGFloat? = nil, alignment: TableAlignment = .leading) -> some View {
        layoutValue(key: TableColumnMinimum.self, value: minimum)
            .layoutValue(key: TableCellAlignment.self, value: alignment)
    }
}
