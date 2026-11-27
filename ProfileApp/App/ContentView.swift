//
//  ContentView.swift
//  ProfileApp
//
//  Created by Laissa on 18.09.26.
//

import SwiftUI

//ContentView can provide the model/router/etc. to UI
struct ContentView: View {
    
    let dependencies: AppDependencies
    
    @Environment(AppRouter.self)
    private var router
    //It receives it from the application environment
    @Environment(SessionManager.self)
    private var session

    var body: some View {
        
        @Bindable var router = router
        
        switch session.state {
        case .loggedOut:
            LoginView(
                loginUseCase: dependencies.loginUseCase
            )
        
        case .loggedIn(let userID):
            NavigationStack(path: $router.path) {
                HomeView(userID: userID, dependencies: dependencies)
            }
            .navigationDestination(for: AppRoute.self) {
                route in
                
                switch route {
                case .profile(let userID):
                    ProfileView(userID: userID,
                                repository: dependencies.profileRepository)

                case .downloads:
                    DownloadView()
                }
            }
            .onOpenURL { url in
                router.handle(url)
            }
        }
        
    }
}
#Preview {
    ContentView(dependencies: .preview)
    // rendering mock of depencencies for development
        .environment(AppRouter())
        .environment(SessionManager())
    
}
