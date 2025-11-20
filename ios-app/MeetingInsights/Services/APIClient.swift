//
//  APIClient.swift
//  MeetingInsights
//
//  Generic API client for communicating with backend
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case serverError(String)
    case unauthorized
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError:
            return "Failed to decode response"
        case .serverError(let message):
            return message
        case .unauthorized:
            return "Unauthorized. Please login again."
        }
    }
}

class APIClient {
    static let shared = APIClient()
    
    private let baseURL: String
    private let session: URLSession
    
    private init() {
        self.baseURL = Config.apiBaseURL
        self.session = URLSession.shared
    }
    
    // MARK: - Authentication Token Management
    
    private var authToken: String? {
        get {
            KeychainHelper.shared.getToken()
        }
        set {
            if let token = newValue {
                KeychainHelper.shared.saveToken(token)
            } else {
                KeychainHelper.shared.deleteToken()
            }
        }
    }
    
    // MARK: - Generic Request Method
    
    private func request<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil,
        isMultipart: Bool = false,
        multipartData: (data: Data, fieldName: String, fileName: String, mimeType: String)? = nil,
        multipartFields: [String: String]? = nil
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        
        // Add auth token if available
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if isMultipart, let multipart = multipartData {
            let boundary = UUID().uuidString
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            
            var bodyData = Data()
            
            // Add form fields first
            if let fields = multipartFields {
                for (key, value) in fields {
                    bodyData.append("--\(boundary)\r\n".data(using: .utf8)!)
                    bodyData.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
                    bodyData.append(value.data(using: .utf8)!)
                    bodyData.append("\r\n".data(using: .utf8)!)
                }
            }
            
            // Add file data
            bodyData.append("--\(boundary)\r\n".data(using: .utf8)!)
            bodyData.append("Content-Disposition: form-data; name=\"\(multipart.fieldName)\"; filename=\"\(multipart.fileName)\"\r\n".data(using: .utf8)!)
            bodyData.append("Content-Type: \(multipart.mimeType)\r\n\r\n".data(using: .utf8)!)
            bodyData.append(multipart.data)
            bodyData.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
            
            request.httpBody = bodyData
        } else if let body = body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = body
        }
        
        print("API Request: \(method) \(endpoint)")
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            print("Request body: \(bodyString.prefix(200))...")
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.serverError("Invalid response")
            }
            
            print("Response: \(httpResponse.statusCode)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("Response body: \(responseString.prefix(500))...")
            }
            
            if httpResponse.statusCode == 401 {
                authToken = nil
                throw APIError.unauthorized
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Server error"
                throw APIError.serverError(errorMessage)
            }
            
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(T.self, from: data)
            
        } catch let error as DecodingError {
            print("Decoding error: \(error)")
            throw APIError.decodingError
        } catch let error as APIError {
            throw error
        } catch {
            print("Request error: \(error)")
            throw APIError.serverError(error.localizedDescription)
        }
    }
    
    // MARK: - Auth Endpoints
    
    func login(email: String, password: String) async throws -> TokenResponse {
        let request = LoginRequest(email: email, password: password)
        let body = try JSONEncoder().encode(request)
        let response: TokenResponse = try await self.request(
            endpoint: "/auth/login",
            method: "POST",
            body: body
        )
        authToken = response.accessToken
        return response
    }
    
    func signup(email: String, password: String, orgName: String?) async throws -> TokenResponse {
        let request = SignupRequest(email: email, password: password, orgName: orgName)
        let body = try JSONEncoder().encode(request)
        let response: TokenResponse = try await self.request(
            endpoint: "/auth/signup",
            method: "POST",
            body: body
        )
        authToken = response.accessToken
        return response
    }
    
    func getCurrentUser() async throws -> User {
        return try await request(endpoint: "/auth/me")
    }
    
    func logout() {
        authToken = nil
    }
    
    var isAuthenticated: Bool {
        return authToken != nil
    }
    
    // MARK: - Meeting Endpoints
    
    func getMeetings(page: Int = 1, pageSize: Int = 20) async throws -> MeetingListResponse {
        return try await request(endpoint: "/meetings?page=\(page)&page_size=\(pageSize)")
    }
    
    func getMeeting(id: Int) async throws -> Meeting {
        return try await request(endpoint: "/meetings/\(id)")
    }
    
    func createMeeting(
        audioData: Data?,
        fileName: String,
        transcriptText: String?,
        title: String?
    ) async throws -> Meeting {
        if let audioData = audioData {
            // Upload audio file
            let mimeType = fileName.hasSuffix(".m4a") ? "audio/m4a" : "audio/mpeg"
            var fields: [String: String] = [:]
            if let title = title, !title.isEmpty {
                fields["title"] = title
            }
            return try await request(
                endpoint: "/meetings",
                method: "POST",
                isMultipart: true,
                multipartData: (
                    data: audioData,
                    fieldName: "file",
                    fileName: fileName,
                    mimeType: mimeType
                ),
                multipartFields: fields.isEmpty ? nil : fields
            )
        } else if let transcriptText = transcriptText {
            // Upload text transcript
            var request = MeetingCreateRequest(title: title, transcriptText: transcriptText)
            let body = try JSONEncoder().encode(request)
            return try await self.request(
                endpoint: "/meetings",
                method: "POST",
                body: body
            )
        } else {
            throw APIError.serverError("Either audio data or transcript text must be provided")
        }
    }
}

