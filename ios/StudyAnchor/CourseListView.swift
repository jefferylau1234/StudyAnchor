import SwiftUI
struct CourseListView: View {
    let api: API
    let logout: () -> Void
    @State private var courses: [Course] = []
    @State private var name = ""
    @State private var code = ""
    @State private var error = ""
    @State private var busy = false
    var body: some View {
        NavigationStack {
            List {
                Section("Create course") {
                    TextField("Course name",text:$name)
                    TextField("Course code (optional)",text:$code)
                    Button("Create") {
                        busy = true
                        Task { @MainActor in
                            defer { busy = false }
                            do {
                                let body = try JSONSerialization.data(withJSONObject:["name":name,"code":code])
                                _ = try await api.request("/api/courses/",method:"POST",body:body)
                                name = ""; code = ""; await load()
                            } catch { self.error = error.localizedDescription }
                        }
                    }.disabled(name.trimmingCharacters(in:.whitespaces).isEmpty || busy)
                }
                Section("Your courses") {
                    ForEach(courses) { c in
                        NavigationLink(destination: CourseDetailView(api:api,course:c)) {
                            VStack(alignment:.leading) { Text(c.name); Text(c.code).font(.caption) }
                        }
                    }
                }
                if !error.isEmpty { Text(error).foregroundStyle(.red) }
            }.navigationTitle("Courses")
                .toolbar { Button("Sign out",action:logout) }
                .task { await load() }.refreshable { await load() }
        }
    }
    @MainActor private func load() async {
        do { courses = try await api.decode("/api/courses/",as:[Course].self); error = "" }
        catch { self.error = error.localizedDescription }
    }
}
