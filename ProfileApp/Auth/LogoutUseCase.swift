//
//  LogoutUseCase.swift
//  ProfileApp
//
//  Created by Laissa on 10.10.26.
//

import Foundation

@MainActor
struct LogoutUseCase {
    
    let profileRepository: any ProfileRepository
    
    func execute(session: SessionManager, router: AppRouter) async {
        await profileRepository.clearCache()
        router.gotToRoot()
        session.logout()
    }
}

