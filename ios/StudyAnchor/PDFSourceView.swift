import SwiftUI
import PDFKit
struct PDFSourceView: View {
    let api: API
    let hit: SearchHit
    @State private var data: Data?
    @State private var error = ""
    var body: some View {
        Group {
            if let data { PDFDisplay(data:data,page:hit.page_number) }
            else if !error.isEmpty { Text(error).foregroundStyle(.red).padding() }
            else { ProgressView("Loading source…") }
        }.navigationTitle("Page \(hit.page_number)")
            .task {
                do { data = try await api.request(hit.file_path) }
                catch { self.error = error.localizedDescription }
            }
    }
}
struct PDFDisplay: UIViewRepresentable {
    let data: Data
    let page: Int
    func makeUIView(context:Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        if let document = PDFDocument(data:data) {
            view.document = document
            if let target = document.page(at:page-1) { view.go(to:target) }
        }
        return view
    }
    func updateUIView(_ uiView:PDFView,context:Context) {}
}
