import SwiftUI

struct ReleaseNotesView: View {
    var body: some View {
        MarkdownDocumentView(fileName: "CHANGELOG")
            .navigationTitle("settings.version")
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ReleaseNotesView()
    }
}
