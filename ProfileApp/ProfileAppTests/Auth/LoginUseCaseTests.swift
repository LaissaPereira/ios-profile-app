//
//  LoginUseCaseTests.swift
//  ProfileAppTests
//
//  Created by Laissa on 26.11.26.
//

import Testing
@testable import ProfileApp

@MainActor
struct LoginUseCaseTests {

    @Test("Successful login updates session state")
    func successfulLoginUpdatesSessionState() async throws {
        //Arrange
        let authService = MockAuthService(result: .success("user-123"))
        
        let session = SessionManager()
        
        let loginUseCase = LoginUseCase(authService: authService)
        
        //Act
        try await loginUseCase.execute(email: "developer@example.com", password: "test-password", session: session)
        //Assertion
        switch session.state {
        case .loggedIn(let userID):
            #expect(userID == "user-123")
        case .loggedOut:
            Issue.record("Expected logged-in sesssion")
        }
    }
    @Test("Invalid credentials keep session logged out")
    func invalidCredentialsKeepSessionLoggedOut() async throws {
        
        let authService = MockAuthService(result: .failure(.invalidCredentials))
        
        let session = SessionManager()
        
        let loginUseCase = LoginUseCase(authService: authService)
        
        do {
            try await loginUseCase.execute(email: "developer@example.com", password: "wrong-password", session: session)
            
        } catch AuthError.invalidCredentials {
            
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
        
        switch session.state {
        case .loggedOut:
            break
        case .loggedIn:
            Issue.record("Session must remain logged out")
        }
    }
    
    @Test("Network failure keeps session logged out")
    func networkFailureKeepsSessionLoggedOut() async throws {
        let authService = MockAuthService(result: .failure(.networkUnavailable))
        
        let session = SessionManager()
        
        let loginUseCase = LoginUseCase(authService: authService)
        
        do {
            try await loginUseCase.execute(email: "developer@example.com", password: "test-password", session: session)

            
        } catch AuthError.networkUnavailable {
            
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
        switch session.state {
        case .loggedOut:
            break
        case .loggedIn:
            Issue.record("Session must remain logged out")
        }
    }
        

}
