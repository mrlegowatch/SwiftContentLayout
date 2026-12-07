//
//  TextTableLayoutTests.swift
//  SwiftContentLayoutTests
//
//  Copyright © 2026 Brian Arnold. Licensed under the MIT License.
//

import CoreGraphics
import Testing
@testable import SwiftContentLayout

/// Column widths for a table: only the width it needs when its cells fit on one line, otherwise
/// sparse columns at their natural width and the rest by text.
struct TextTableLayoutTests {

    @Test func sparseColumnsKeepTheirNaturalWidthAndDenseOnesShareTheRest() {
        // "Where", "What works", "DC": the first and last fit on one line in an even share.
        let widths = TextTableLayout.allocate(width: 300, natural: [60, 400, 90], minimum: [50, 90, 60],
                                              text: [200, 1600, 300])
        #expect(widths == [60, 150, 90])
    }

    @Test func denseColumnsShareByTextAndKeepTheirMinimum() {
        // Two dense columns: the one with less text still gets its minimum.
        let widths = TextTableLayout.allocate(width: 300, natural: [500, 500], minimum: [100, 90],
                                              text: [100, 1900])
        #expect(widths == [100, 200])
    }

    @Test func columnsThatFitAtTheWidestWidthAreAllThatWide() {
        // Two columns of short words, as a table of opposites: the table is twice the widest.
        let widths = TextTableLayout.allocate(width: 400, natural: [120, 130], minimum: [60, 60],
                                              text: [500, 500])
        #expect(widths == [130, 130])
    }

    @Test func columnsThatFitOnlyAtTheirOwnWidthsKeepThem() {
        // A short column beside a long one: three times the widest is too wide, together they fit.
        let widths = TextTableLayout.allocate(width: 300, natural: [40, 200, 50], minimum: [40, 80, 50],
                                              text: [40, 200, 50])
        #expect(widths == [40, 200, 50])
    }

    @Test func columnsThatDontFitFillTheWidth() {
        let widths = TextTableLayout.allocate(width: 300, natural: [60, 400, 90], minimum: [50, 90, 60],
                                              text: [200, 1600, 300])
        #expect(widths.reduce(0, +) == 300)
    }

    @Test func noColumnsGetNoWidths() {
        #expect(TextTableLayout.allocate(width: 300, natural: [], minimum: [], text: []).isEmpty)
    }

    @Test func aSingleColumnTakesOnlyItsWidth() {
        #expect(TextTableLayout.allocate(width: 300, natural: [80], minimum: [40], text: [80]) == [80])
    }

    @Test func aSingleColumnTooWideWraps() {
        #expect(TextTableLayout.allocate(width: 300, natural: [500], minimum: [90], text: [500]) == [300])
    }
}

/// Where a cell sits in a column wider than it.
struct TableAlignmentTests {

    @Test(arguments: [
        (TableAlignment.leading, CGFloat(0)),
        (.center, 30),
        (.trailing, 60),
    ])
    func offsets(alignment: TableAlignment, offset: CGFloat) {
        #expect(alignment.offset(width: 40, in: 100) == offset)
    }

    @Test(arguments: TableAlignment.allCases)
    func aCellWiderThanItsColumnStartsAtTheLeadingEdge(alignment: TableAlignment) {
        #expect(alignment.offset(width: 120, in: 100) == 0)
    }
}

/// Measuring text on one line.
struct PlatformFontTests {

    @Test func theLongestWordIsTheWidestWord() {
        let font = PlatformFont.systemFont(ofSize: 14)
        #expect(font.longestWordWidth(of: "a bb\nwidest c") == font.lineWidth(of: "widest"))
        #expect(font.longestWordWidth(of: "") == 0)
        #expect(font.lineWidth(of: "a bb") > font.lineWidth(of: "bb"))
    }
}
