//
//  LogoutUseCaseTests.swift
//  ProfileAppTests
//
//  Created by Laissa on 26.11.26.
//

import Testing
@testable import ProfileApp
internal import SwiftUI

actor ProfileRepositoryRecorder {
    private(set) var clearCacheCallCount = 0
    
    func recordClearCache(){
        clearCacheCallCount += 1
    }
}

struct SpyProfileRepository: ProfileRepository {
    
    let recorder: ProfileRepositoryRecorder
    
    func fetchProfile() async throws -> Profile {
        throw TestRepositoryError.notImplemented
    }
    
    func profileStream(forceRefresh: Bool) -> AsyncThrowingStream<ProfileUpdate, any Error> {
        AsyncThrowingStream { continuation in
            continuation.finish(throwing: TestRepositoryError.notImplemented)
        }
    }
    func clearCache() async {
        await recorder.recordClearCache()
    }
    
}

enum TestRepositoryError: Error {
    case notImplemented
}


@MainActor
struct LogoutUseCaseTests {
    
    @Test("Logout clear cache, resets navigation and ends session")
    func logoutCleansAuthenticatedState() async throws {
        
        let recorder = ProfileRepositoryRecorder()
        
        let repository = SpyProfileRepository(recorder: recorder)
        
        let logoutUseCase =  LogoutUseCase(profileRepository: repository )
        
        let router = AppRouter()
        
        let session = SessionManager()
        
        session.login(userID: "user-123")
        router.navigate(to: .profile(userID: "user-123"))
        
        router.navigate(to: .downloads)
        
        #expect(router.path.count == 2)
        
        await logoutUseCase.execute(
            session: session,
            router: router
        )
        
        let clearCacheCallCount = await recorder.clearCacheCallCount
        
        #expect(clearCacheCallCount == 1)
        #expect(router.path.isEmpty)
        
        switch session.state {
        case .loggedOut:
            break
            
        case .loggedIn:
            Issue.record("Expected logged-out state")
        }
        
    }
}
