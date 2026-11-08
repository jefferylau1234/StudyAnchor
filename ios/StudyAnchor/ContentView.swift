import SwiftUI
struct ContentView: View {
    @State private var base = "http://127.0.0.1:8000"
    @State private var username = ""
    @State private var password = ""
    @State private var token = ""
    @State private var error = ""
    @State private var busy = false
    var body: some View {
        if token.isEmpty {
            NavigationStack {
                Form {
                    Section("Local development server") {
                        TextField("Base URL", text:$base).textInputAutocapitalization(.never).autocorrectionDisabled()
                        TextField("Username", text:$username).textInputAutocapitalization(.never).autocorrectionDisabled()
                        SecureField("Password", text:$password)
                    }
                    Button(busy ? "Signing in…" : "Sign in") {
                        busy = true
                        Task { @MainActor in
                            defer { busy = false }
                            do {
                                let body = try JSONSerialization.data(withJSONObject:["username":username,"password":password])
                                let data = try await API(base:base,token:"").request("/api/auth/token/",method:"POST",body:body)
                                token = try JSONDecoder().decode(LoginResponse.self,from:data).token
                                password = ""; error = ""
                            } catch { self.error = error.localizedDescription }
                        }
                    }.disabled(busy)
                    if !error.isEmpty { Text(error).foregroundStyle(.red) }
                }.navigationTitle("StudyAnchor")
            }
        } else {
            CourseListView(api:API(base:base,token:token), logout:{ token = "" })
        }
    }
}
