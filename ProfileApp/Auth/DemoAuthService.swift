//
//  DemoAuthService.swift
//  ProfileApp
//
//  Created by Laissa on 27.11.26.
//

struct DemoAuthService: AuthService {
    func login(email: String, password: String) async throws -> String {
        
        try await Task.sleep(for: .microseconds(700))

        guard email == "developer@example.com", password == "test123" else {
            throw AuthError.invalidCredentials
        }
        return "user-123"
    }
}
