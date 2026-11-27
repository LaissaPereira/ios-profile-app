//
//  AuthError.swift
//  ProfileApp
//
//  Created by Laissa on 26.11.26.
//

import Foundation

enum AuthError: Error, Sendable {
    case invalidCredentials
    case networkUnavailable
    case unexepectedResponse
}
