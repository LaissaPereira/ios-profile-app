//
//  AppDependencies.swift
//  ProfileApp
//
//  Created by Laissa on 28.09.26.
//

import Foundation
//AppDependencies where the real pieces we use when the app runs
struct AppDependencies {
    let profileRepository : any ProfileRepository
    let logoutUseCase : LogoutUseCase
    let loginUseCase : LoginUseCase
}

extension AppDependencies {
    static let live : AppDependencies = {
        let client = URLSessionHTTPClient()
        
        let service = RealProfileService(client: client)
        
        let cacheDirectory = FileManager.default.urls(
            for: .cachesDirectory,
            in: .userDomainMask)[0]
        
        let profileCacheURL = cacheDirectory
            .appendingPathComponent("profile-cache.json")
        
        let cache = FileProfileCache(fileURL: profileCacheURL)
        
        let requestCoordinator = ProfileRequestCoordinator()
        
        let repository = DefaultProfileRepository(
            remoteService: service,
            cache: cache,
            dateProvider: SytemDateProvider(),
            cacheLifetime: 300,
            requestCoordinator: requestCoordinator
        )
        let logoutUseCase = LogoutUseCase(
            profileRepository: repository
        )
        
        let authService = DemoAuthService()
        
        let loginUseCase = LoginUseCase(authService: authService)
        
        return AppDependencies(profileRepository: repository, logoutUseCase: logoutUseCase, loginUseCase: loginUseCase)
    }()
}

extension AppDependencies {
    static let preview: AppDependencies = {
        let previewProfile = Profile(
            name: "Laissa",
            city: "Berlin",
            skills: ["Swift", "SwiftUI"],
            followers: 381
        )
        
        let repository = MockProfileRepository(result: .success(previewProfile))
        
        let logoutUseCase = LogoutUseCase(profileRepository: repository)
        
        let loginUseCase = LoginUseCase(authService: DemoAuthService())
        
        return AppDependencies(profileRepository:  repository, logoutUseCase: logoutUseCase, loginUseCase: loginUseCase)
    }()
}


