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
    private enum CourseTab: Hashable {
        case materials
        case ask
    }

    @State private var selectedTab: CourseTab = .materials
    @State private var question = ""
    @State private var submittedQuestion = ""
    @State private var askResponse: AskResponse?
    @State private var asking = false
    @State private var askError: String?

    var body: some View {
        VStack(spacing: 0) {
            Picker("Course section", selection: $selectedTab) {
                Text("Materials").tag(CourseTab.materials)
                Text("Ask").tag(CourseTab.ask)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)

            switch selectedTab {
            case .materials:
                materialsView
            case .ask:
                askView
            }
        }
        .navigationTitle(course.name)
    }

    private var materialsView: some View {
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
    private var trimmedQuestion: String {
        question.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSend: Bool {
        !asking && !trimmedQuestion.isEmpty && trimmedQuestion.count <= 500
    }

    private var askView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if submittedQuestion.isEmpty {
                    Text("Ask a question about this course’s materials.")
                        .foregroundStyle(.secondary)
                } else {
                    Text(submittedQuestion)
                        .padding(12)
                        .background(
                            Color.accentColor.opacity(0.15),
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }

                if asking {
                    ProgressView("Looking through this course’s materials…")
                }

                if let askError {
                    Text(askError)
                        .foregroundStyle(.red)
                }

                if let response = askResponse {
                    Text(response.answer)
                        .padding(12)
                        .background(
                            Color.secondary.opacity(0.10),
                            in: RoundedRectangle(cornerRadius: 12)
                        )

                    switch response.status {
                    case .insufficientEvidence:
                        Text("No supporting source found in this course’s materials.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                    case .answered:
                        ForEach(response.sources) { source in
                            NavigationLink {
                                PDFSourceView(api: api, hit: source)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(source.document_title) · page \(source.page_number)")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)

                                    Text(source.excerpt)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(3)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                                .background(
                                    Color.secondary.opacity(0.10),
                                    in: RoundedRectangle(cornerRadius: 10)
                                )
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                if trimmedQuestion.count > 500 {
                    Text("Questions must be 500 characters or fewer.")
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                HStack {
                    TextField("Ask about this course’s materials", text: $question)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.send)
                        .onSubmit { sendQuestion() }
                        .disabled(asking)

                    Button("Send") { sendQuestion() }
                        .disabled(!canSend)
                }
            }
            .padding()
            .background(.regularMaterial)
        }
    }

    @MainActor private func sendQuestion() {
        guard canSend else { return }

        let text = trimmedQuestion
        submittedQuestion = text
        question = ""
        askResponse = nil
        askError = nil
        asking = true

        Task { @MainActor in
            defer { asking = false }

            do {
                askResponse = try await api.ask(courseID: course.id, question: text)
            } catch {
                question = text
                askError = "Couldn’t get an answer. Please try again."
                #if DEBUG
                print("StudyAnchor Ask failed:", (error as NSError).code)
                #endif
            }
        }
    }
    @MainActor private func load() async {
        do { documents = try await api.decode("/api/courses/\(course.id)/documents/",as:[CourseDocument].self); error = "" }
        catch { self.error = error.localizedDescription }
    }
}
