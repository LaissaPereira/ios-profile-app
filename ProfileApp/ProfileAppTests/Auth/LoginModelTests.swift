//
//  LoginModelTests.swift
//  ProfileApp
//
//  Created by Laissa on 27.11.26.
//

import Testing
@testable import ProfileApp

@MainActor
struct LoginModelTests {
    
    @Test("Successful login clears password")
    func successfulLoginClearsPassword() async {
        
        let service = SpyAuthService(result: .success("user-123"))
        
        let useCase = LoginUseCase(authService: service)
        
        let model = LoginModel(loginUseCase: useCase)
        
        let session = SessionManager()
        
        model.email = "developer@example.com"
        model.password = "test-password"
        
        await model.login(session: session)
        
        #expect(model.password.isEmpty == true)
        #expect(model.state == .idle)
        #expect(model.isLoading == false)
        switch session.state {

            case .loggedIn(let userID):
                #expect(userID == "user-123")

            case .loggedOut:
                Issue.record("Expected logged-in session")
            }
        
        let callCount = await service.callCount
        #expect(callCount == 1)
        
    }
    
    
    @Test("Invalid email prevents authentication")
    func invalidEEmailPreventsAuthentication() async {
        
        let service = SpyAuthService(result: .success("user-123"))
        
        let useCase = LoginUseCase(authService: service)
        
        let model = LoginModel(loginUseCase: useCase)
        
        let session = SessionManager()
        
        model.email = "invalid-email"
        model.password = "test-password"
        
        //Act
        await model.login(session: session)
        
        let callCount = await service.callCount
        
        #expect(model.isEmailValid == false)
        #expect(model.canSubmit == false)
        #expect(callCount == 0)
        #expect(model.state == .idle)
        
        
        
    }
    
    @Test("Empty password prevents authentication")
    func emptyPasswordPreventsAuthentication() async {
        
        let service = SpyAuthService(result: .success("user-123"))
        
        let useCase = LoginUseCase(authService: service)
        
        let model = LoginModel(loginUseCase: useCase)
        
        let session = SessionManager()
        
        model.email = "developer@example.com"
        model.password = ""
        
        await model.login(session: session)
        
        #expect(model.isPasswordValid == false)
        #expect(model.canSubmit == false)
        
        let callCount = await service.callCount
        #expect(callCount == 0)
        
    }
    
    @Test("Invalid credentials produce a user-friendly error")
    func invalidCredentialsProduceErrorMessage() async {
        let service = SpyAuthService(result: .failure(.invalidCredentials))
        
        let useCase = LoginUseCase(authService: service)
        
        let model = LoginModel(loginUseCase: useCase)
        
        let session = SessionManager()
        
        model.email = "developer@example.com"
        model.password = "wrong-password"
        
        //Act
        await model.login(session: session)
        
        #expect(model.state == .failed("Incorrect email or password."))
        #expect(model.isLoading == false)
        #expect(model.canSubmit == true)
        
        let callCount = await service.callCount
        #expect(callCount == 1)
    }
    
    
    @Test("Multiple login attempts produce one authentication calls")
    func multipleLoginAttemptsProduceOneAuthenticationCall() async {
        
        let service = ControlledAuthService()
        
        let useCase = LoginUseCase(authService: service)
        
        let model = LoginModel(loginUseCase: useCase)
        
        let session = SessionManager()
        
        model.email = "developer@example.com"
        model.password = "test-password"
        
        let firstTask = Task { await model.login(session: session)}
        
        await service.waitUntilStarted()
        
        #expect(model.state == .loading)
        #expect(model.isLoading == true)
        #expect(model.canSubmit == false)
        
        await model.login(session: session)
        await model.login(session: session)
        
        //Assert: only one authentication request
        let callCount = await service.callCount
        
        #expect(callCount == 1)
        #expect(model.state == .loading)
        
        await service.succeed(with: "user-123")
        
        await firstTask.value
        
        #expect(model.isLoading == false)
        #expect(model.state == .idle)
        #expect(model.password.isEmpty)
        
        switch session.state {

            case .loggedIn(let userID):
                #expect(userID == "user-123")

            case .loggedOut:
                Issue.record("Expected logged-in session")
            }

            let finalCallCount = await service.callCount

            #expect(finalCallCount == 1)
        
    }
}

