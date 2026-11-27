//
//  LoginModel.swift
//  ProfileApp
//
//  Created by Laissa on 26.11.26.
//

import Foundation
import Observation

@MainActor
@Observable

final class LoginModel {
    var email: String = ""
    var password: String = ""
    
    private(set) var state: LoginViewState = .idle
    
    private let loginUseCase: LoginUseCase
    
    init(loginUseCase: LoginUseCase){
        self.loginUseCase = loginUseCase
    }
    
    var isLoading: Bool {
        state == .loading
    }
    
    var isEmailValid: Bool {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return  !normalizedEmail.isEmpty && normalizedEmail.contains("@")
    }
    
    var isPasswordValid: Bool {
        !password.isEmpty
    }
    var canSubmit: Bool {
         isEmailValid && isPasswordValid &&  !isLoading
    }
    
    func login(session: SessionManager) async {
        
        guard canSubmit else {
            return
        }
        
        state = .loading
        
        do {
            try await loginUseCase.execute(email: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password, session: session)
            
            password = ""
            state = .idle
            
        } catch is CancellationError {
            state = .idle
        } catch let error as AuthError {
            state = .failed(message(for: error))
        } catch {
            state = .failed("Something unexpected happened.")
        }
    }
}


private func message(for error: AuthError) -> String {
    switch error {
    case .invalidCredentials:
        return "Incorrect email or password."
    
    case .networkUnavailable:
        return "Check your internet connection and try again."
        
    case .unexepectedResponse:
        return "Unable to log in. Please try again."
    }
}
