import SwiftUI

struct UserGuideView: View {
    var body: some View {
        MarkdownDocumentView(fileName: "KULLANIM")
            .navigationTitle("settings.user_guide")
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        UserGuideView()
    }
}
