//
//  SessionManager.swift
//  ProfileApp
//
//  Created by Laissa on 07.10.26.
//

import Observation

@MainActor
@Observable
final class SessionManager {
    
    var state: SessionState = .loggedOut
    
    func login(userID: String){
        state = .loggedIn(userID: userID)
    }
    
    func logout(){
        state = .loggedOut
    }
}

