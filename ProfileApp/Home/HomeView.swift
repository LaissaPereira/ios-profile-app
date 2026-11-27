//
//  HomeView.swift
//  ProfileApp
//
//  Created by Laissa on 08.10.26.
//

import SwiftUI

struct HomeView: View {
    
    let userID: String
    let dependencies: AppDependencies
    
    @Environment(SessionManager.self)
    private var session
    
    @Environment(AppRouter.self)
    private var router
    
    
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Welcome")
                .font(.title)
            
            Text("User ID: \(userID)")
            
            Button("Open Profile") {
                router.navigate(to: .profile(userID: "user-123"))
            }
            
            Button("Logout") {
                Task {
                    await dependencies.logoutUseCase.execute(session: session, router: router)
                }
            }
        }
    }
}
