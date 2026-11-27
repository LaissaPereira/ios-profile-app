//
//  ProfileAppApp.swift
//  ProfileApp
//
//  Created by Laissa on 18.09.26.
//

import SwiftUI
// Start the application it might create/access dependencies and then
//pass them into ContentView can provide the model/router/etc. to UI
@main
struct ProfileAppApp: App {
    
    @State private var router = AppRouter()
    //owns the AppRouter and intialize
    @State private var session = SessionManager()
    
    private let dependencies = AppDependencies.live
    //create AppDependencies to production
    
    var body: some Scene {
        WindowGroup {
            ContentView(
                dependencies : dependencies
            )
                .environment(router)
            //Injects router into environment
                .environment(session)
           //Injects session into environment
            //Passes dependencies to ContentView
        }
    }
}

//Other good candites(router, authentication/session, theme, app-wide services)
