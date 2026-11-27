//
//  AuthService.swift
//  ProfileApp
//
//  Created by Laissa on 26.11.26.
//

import Foundation

protocol AuthService: Sendable {
    
    func login(email: String, password: String) async throws -> String
}
