//
//  LoginUseCase.swift
//  ProfileApp
//
//  Created by Laissa on 26.11.26.
//

import Foundation
@MainActor
struct LoginUseCase {
    
    let authService: any AuthService
    
    func execute(email: String, password: String, session: SessionManager) async throws {
        
        try Task.checkCancellation()
        
        let userID = try await authService.login(email: email, password: password)
        
        try Task.checkCancellation()
        
        session.login(userID: userID)
    }
}
