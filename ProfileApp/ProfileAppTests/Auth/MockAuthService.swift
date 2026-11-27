//
//  MockAuthService.swift
//  ProfileApp
//
//  Created by Laissa on 26.11.26.
//

@testable import ProfileApp

struct MockAuthService: AuthService {
    
    let result: Result<String, AuthError>
    
    func login(email: String, password: String) async throws -> String {
        try result.get()
    }
}
