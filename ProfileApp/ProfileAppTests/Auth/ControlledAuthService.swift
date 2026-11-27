//
//  ControlledAuthService.swift
//  ProfileApp
//
//  Created by Laissa on 27.11.26.
//

@testable import ProfileApp

actor ControlledAuthService: AuthService {
    
    private(set) var callCount = 0
    
    private var pendingLogin: CheckedContinuation<String, Error>?
    
    private var startWaiters: [CheckedContinuation<Void, Never>] = []
    
    func login(email: String, password: String) async throws -> String {
        
        callCount += 1
        
        guard pendingLogin == nil else { throw AuthError.unexepectedResponse }
        
        return try await withCheckedThrowingContinuation {
            continuation in
            
            pendingLogin = continuation
            
            let waiters = startWaiters
            startWaiters.removeAll()
            
            for waiter in waiters {
                waiter.resume()
            }
        }
    }
    func waitUntilStarted() async {

            if callCount > 0 {
                return
            }

            await withCheckedContinuation {
                continuation in

                startWaiters.append(continuation)
            }
        }
    
    func succeed(with userID: String) {

            let continuation = pendingLogin
            pendingLogin = nil

            continuation?.resume(returning: userID)
        }

        func fail(with error: AuthError) {

            let continuation = pendingLogin
            pendingLogin = nil

            continuation?.resume(throwing: error)
        }
}
        
        

