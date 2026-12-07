//
//  TextTableLayoutTests.swift
//  SwiftContentLayoutTests
//
//  Copyright © 2026 Brian Arnold. Licensed under the MIT License.
//

import CoreGraphics
import Testing
@testable import SwiftContentLayout

/// Column widths for a table: sparse columns at their natural width, the rest by text.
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

    @Test func aColumnNeverGetsMoreThanItsNaturalWidthUntilTheLast() {
        let widths = TextTableLayout.allocate(width: 400, natural: [120, 130], minimum: [60, 60],
                                              text: [500, 500])
        #expect(widths.reduce(0, +) == 400)
        #expect(widths[0] == 120)
    }

    @Test func noColumnsGetNoWidths() {
        #expect(TextTableLayout.allocate(width: 300, natural: [], minimum: [], text: []).isEmpty)
    }

    @Test func aSingleColumnTakesTheWholeWidth() {
        #expect(TextTableLayout.allocate(width: 300, natural: [80], minimum: [40], text: [80]) == [300])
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
