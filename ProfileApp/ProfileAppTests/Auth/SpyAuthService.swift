//
//  SpyAuthService.swift
//  ProfileApp
//
//  Created by Laissa on 27.11.26.
//

@testable import ProfileApp

actor SpyAuthService: AuthService {
    
    private(set) var callCount = 0
    
    private let result: Result<String, AuthError>
    
    init(result: Result<String, AuthError>){
        self.result = result
    }
    
    func login(email: String, password: String) async throws -> String {
        callCount += 1
        
        return try result.get()
    }
}
