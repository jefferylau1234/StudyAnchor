import Foundation
struct Course: Codable, Identifiable { let id: Int; let name: String; let code: String }
struct CourseDocument: Codable, Identifiable {
    let id: Int; let title: String; let status: String
    let page_count: Int; let error_message: String
}
struct SearchHit: Codable, Identifiable, Sendable {
    var id: String { "\(document_id)-\(page_number)" }
    let course_id: Int; let document_id: Int; let document_title: String
    let page_number: Int; let excerpt: String; let score: Double; let file_path: String
}
struct SearchResponse: Codable { let results: [SearchHit] }
struct LoginResponse: Codable { let token: String }
struct API: Sendable {
    let base: String
    let token: String
    func request(_ path: String, method: String = "GET", body: Data? = nil, type: String = "application/json") async throws -> Data {
        guard let url = URL(string: base.trimmingCharacters(in: CharacterSet(charactersIn: "/")) + path) else { throw URLError(.badURL) }
        var req = URLRequest(url: url)
        req.httpMethod = method; req.httpBody = body; req.timeoutInterval = 120
        req.setValue(type, forHTTPHeaderField: "Content-Type")
        if !token.isEmpty { req.setValue("Token \(token)", forHTTPHeaderField: "Authorization") }
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw NSError(domain: "StudyAnchor", code: (response as? HTTPURLResponse)?.statusCode ?? 0, userInfo: [NSLocalizedDescriptionKey: String(data: data, encoding: .utf8) ?? "Request failed"])
        }
        return data
    }
    func decode<T: Decodable>(_ path: String, as: T.Type) async throws -> T {
        let data = try await request(path)
        return try JSONDecoder().decode(T.self, from: data)
    }
    func upload(course: Int, url: URL) async throws {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        let data = try Data(contentsOf: url)
        guard data.count <= 20 * 1024 * 1024 else { throw NSError(domain:"StudyAnchor",code:1,userInfo:[NSLocalizedDescriptionKey:"PDF must be at most 20 MB."]) }
        let boundary = UUID().uuidString
        var body = Data()
        let safeName = url.lastPathComponent.replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "\r", with: "").replacingOccurrences(of: "\n", with: "")
        body.append(Data("--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"\(safeName)\"\r\nContent-Type: application/pdf\r\n\r\n".utf8))
        body.append(data); body.append(Data("\r\n--\(boundary)--\r\n".utf8))
        _ = try await request("/api/courses/\(course)/documents/", method:"POST", body:body, type:"multipart/form-data; boundary=\(boundary)")
    }
}

struct AskResponse: Decodable, Sendable {
    enum Status: String, Decodable, Sendable {
        case answered
        case insufficientEvidence = "insufficient_evidence"
    }

    let status: Status
    let answer: String
    let sources: [SearchHit]
}

private struct AskRequest: Encodable {
    let question: String
}

extension API {
    func ask(courseID: Int, question: String) async throws -> AskResponse {
        let body = try JSONEncoder().encode(AskRequest(question: question))
        let data = try await request(
            "/api/courses/\(courseID)/ask/",
            method: "POST",
            body: body
        )
        return try JSONDecoder().decode(AskResponse.self, from: data)
    }
}