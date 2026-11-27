//
//  SessionManagerTests.swift
//  ProfileAppTests
//
//  Created by Laissa on 08.10.26.
//

import Testing
@testable import ProfileApp
internal import SwiftUI

@MainActor
struct SessionManagerTests {

    @Test("Login stores logged-in user")
    func loginStoreUser() {
        let session = SessionManager()
        
        session.login(userID: "user-123")
        
        switch session.state {
        case .loggedIn(let userID):
            #expect(userID == "user-123")
        case .loggedOut:
            Issue.record(
                "Expected logged-in state"
            )
        }
    }
    

}
