//
//  LoginViewState.swift
//  ProfileApp
//
//  Created by Laissa on 26.11.26.
//

enum LoginViewState: Equatable {
    case idle
    case loading
    case failed(String)
}
