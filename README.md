# SwiftContentLayout

SwiftUI layouts for content set among text, such as rules tables in a game or tables in a book's text. It starts with tables; other kinds of content may follow.

## Tables

`TextTableLayout`, a SwiftUI `Layout` for small tables:

- **Column widths by content:** a table whose cells all fit on one line takes only the width it needs, every column as wide as the widest if that fits, otherwise each at its own width, and its container places it (a frame with an infinite maximum width centers it). A table that doesn't fit fills the width: a column whose cells all fit on one line within an even share of the width gets exactly its natural width, and the other columns share the rest by how much text each holds, none narrower than its minimum or wider than it needs.
- **Rows** are as tall as their tallest cell, with cells at the top, aligned leading, centered or trailing in their column.
- **Spanning views** (rules between rows, labels for groups of rows) take the table's full width.
- **Narrow widths:** the table is never narrower than its columns' minimums together, and that's its ideal width, so in `ViewThatFits` (which chooses by ideal size) it gives way to an alternative, such as one entry per row, when they don't fit.
- **Measuring:** `PlatformFont.lineWidth(of:)` and `longestWordWidth(of:)` give a text cell's natural width and its minimum.

```swift
TextTableLayout(columns: 2) {
    Text("Line").bold()
    Text("Probability").bold().tableCell(alignment: .center)
    Divider().tableSpan()
    Text("6 old yin").tableCell(minimum: font.longestWordWidth(of: "6 old yin"))
    Text("1/16").tableCell(alignment: .center)
}
```

A cell's minimum defaults to its own width on one line, which suits figures and other fixed-size views.

## Images

`ContentImage(name, label:)` shows a picture by name, as the environment's resolvers find it, at its own size or smaller to fit. Clients resolve names with `.contentImages { name in … }` (or `.contentImages(.assets(in: .main))`); resolvers chain, the innermost asked first, so a library can resolve its own pictures and leave the rest to the app. A name no resolver finds shows as a missing image: a light gray box with a picture symbol and "Missing Image", and the name in debug builds. The label is what VoiceOver reads.

```swift
ContentImage("CoinHeads", label: "heads")
    .contentImages(.assets(in: .main))
```

## Requirements

iOS 18, macOS 15 and visionOS 2 or later. MIT License.
