//
//  SessionState.swift
//  ProfileApp
//
//  Created by Laissa on 07.10.26.
//

import Foundation
enum SessionState : Sendable {
    case loggedOut
    case loggedIn(userID: String)
}
