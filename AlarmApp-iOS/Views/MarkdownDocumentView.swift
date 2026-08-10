import SwiftUI

/// Minimal Markdown renderer for bundled `.md` documents (release notes, user guide).
/// Handles the small subset actually used in those files: `#`/`##`/`###` headings,
/// `-`/`1.` list items, `---` dividers, blank-line spacing, and inline styling
/// (bold/links) within a line via `AttributedString(markdown:)`. Not a general
/// Markdown engine — just enough to render our own documents legibly.
struct MarkdownDocumentView: View {
    let fileName: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                    block.view
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var blocks: [MarkdownBlock] {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "md"),
              let content = try? String(contentsOf: url, encoding: .utf8)
        else {
            return [.body(String(localized: "docs.load_failed"))]
        }
        return content
            .components(separatedBy: .newlines)
            .map(MarkdownBlock.init(line:))
    }
}

private enum MarkdownBlock {
    case title(String)
    case heading(String)
    case subheading(String)
    case bullet(String)
    case divider
    case spacer
    case body(String)

    init(line: String) {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            self = .spacer
        } else if trimmed == "---" {
            self = .divider
        } else if trimmed.hasPrefix("### ") {
            self = .subheading(String(trimmed.dropFirst(4)))
        } else if trimmed.hasPrefix("## ") {
            self = .heading(String(trimmed.dropFirst(3)))
        } else if trimmed.hasPrefix("# ") {
            self = .title(String(trimmed.dropFirst(2)))
        } else if trimmed.hasPrefix("- ") {
            self = .bullet(String(trimmed.dropFirst(2)))
        } else if let dotRange = trimmed.range(of: ". "),
                  trimmed[trimmed.startIndex..<dotRange.lowerBound].allSatisfy(\.isNumber) {
            self = .bullet(String(trimmed[dotRange.upperBound...]))
        } else {
            self = .body(trimmed)
        }
    }

    @ViewBuilder
    var view: some View {
        switch self {
        case .title(let text):
            inline(text).font(.title2.weight(.bold)).padding(.bottom, 4)
        case .heading(let text):
            inline(text).font(.title3.weight(.semibold)).padding(.top, 8)
        case .subheading(let text):
            inline(text).font(.headline).foregroundStyle(.secondary).padding(.top, 4)
        case .bullet(let text):
            HStack(alignment: .top, spacing: 8) {
                Text("•").foregroundStyle(.secondary)
                inline(text)
            }
        case .divider:
            Divider().padding(.vertical, 6)
        case .spacer:
            Color.clear.frame(height: 2)
        case .body(let text):
            inline(text).font(.body).foregroundStyle(.secondary)
        }
    }

    private func inline(_ text: String) -> Text {
        let options = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .inlineOnlyPreservingWhitespace
        )
        if let attributed = try? AttributedString(markdown: text, options: options) {
            return Text(attributed)
        }
        return Text(text)
    }
}
