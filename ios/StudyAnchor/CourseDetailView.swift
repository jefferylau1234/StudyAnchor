import SwiftUI
import UniformTypeIdentifiers
struct CourseDetailView: View {
    let api: API
    let course: Course
    @State private var documents: [CourseDocument] = []
    @State private var query = ""
    @State private var hits: [SearchHit] = []
    @State private var importing = false
    @State private var busy = false
    @State private var searched = false
    @State private var error = ""
    var body: some View {
        List {
            Section("PDF documents") {
                Button(busy ? "Working…" : "Import PDF") { importing = true }.disabled(busy)
                ForEach(documents) { d in
                    VStack(alignment:.leading) {
                        Text(d.title)
                        Text("\(d.status) · \(d.page_count) pages").font(.caption)
                        if !d.error_message.isEmpty { Text(d.error_message).font(.caption).foregroundStyle(.red) }
                    }
                }
            }
            Section("Search this course") {
                TextField("Keywords",text:$query)
                Button("Search") {
                    busy = true
                    Task { @MainActor in
                        defer { busy = false }
                        do {
                            var components = URLComponents()
                            components.queryItems = [URLQueryItem(name:"q",value:query),URLQueryItem(name:"k",value:"5")]
                            let response = try await api.decode("/api/courses/\(course.id)/search/?" + (components.percentEncodedQuery ?? ""),as:SearchResponse.self)
                            hits = response.results; searched = true; error = ""
                        } catch { self.error = error.localizedDescription }
                    }
                }.disabled(busy || query.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty)
                if searched && hits.isEmpty { Text("No matching pages.") }
                ForEach(hits) { h in
                    NavigationLink(destination:PDFSourceView(api:api,hit:h)) {
                        VStack(alignment:.leading,spacing:6) {
                            Text("\(h.document_title) · page \(h.page_number)").font(.headline)
                            Text(h.excerpt).font(.caption)
                        }
                    }
                }
            }
            if !error.isEmpty { Text(error).foregroundStyle(.red) }
        }.navigationTitle(course.name)
            .task { await load() }.refreshable { await load() }
            .fileImporter(isPresented:$importing,allowedContentTypes:[.pdf]) { result in
                switch result {
                case .success(let url):
                    busy = true
                    Task { @MainActor in
                        defer { busy = false }
                        do { try await api.upload(course:course.id,url:url); await load() }
                        catch { self.error = error.localizedDescription }
                    }
                case .failure(let e): error = e.localizedDescription
                }
            }
    }
    @MainActor private func load() async {
        do { documents = try await api.decode("/api/courses/\(course.id)/documents/",as:[CourseDocument].self); error = "" }
        catch { self.error = error.localizedDescription }
    }
}
