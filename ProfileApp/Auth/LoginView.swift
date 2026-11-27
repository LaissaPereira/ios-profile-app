//
//  LoginView.swift
//  ProfileApp
//
//  Created by Laissa on 08.10.26.
//

import SwiftUI



struct LoginView: View {
    
    @Environment(SessionManager.self)
    private var session
    
    @State private var model: LoginModel
    
    
    
    init(loginUseCase: LoginUseCase){
        _model = State(
            initialValue: LoginModel(loginUseCase: loginUseCase)
        )
    }
    
    private enum Field: Hashable {
        case email
        case password
    }
    
    @FocusState private var focusedField: Field?
    
    @State private var loginTask: Task<Void, Never>?
    
    
    private func submit() {
        
        guard model.canSubmit, loginTask == nil else { return }
        
        focusedField = nil
        
        loginTask = Task {
            await model.login(session: session)
            
            loginTask = nil
        }
    }
    
    var body: some View {
        
        @Bindable var model = model
        
        VStack(spacing: 24){
            
            Image(systemName: "person.crop.circle")
                .font(.system(size: 64))
                .foregroundStyle(.blue)
                .accessibilityHidden(true)
            
            Text("ProfileApp")
                .font(.largeTitle)
                .bold()
            
            Text("Welcome back")
                .foregroundStyle(.secondary)
            
            TextField("Email", text: $model.email)
                .textContentType(.username)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
                .focused($focusedField, equals: .email)
                .submitLabel(.next)
                .onSubmit {
                    focusedField = .password
                }
                .disabled(model.isLoading)
            
            SecureField("Password", text: $model.password)
                .textContentType(.password)
                .textFieldStyle(.roundedBorder)
                .focused($focusedField, equals: .password)
                .submitLabel(.go)
                .onSubmit {
                    submit()
                }
                .disabled(model.isLoading)
            
            if case .failed(let message) = model.state {
                
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.red)
            }
            
            Button {
                submit()
            } label: {
                HStack {
                    if model.isLoading {
                        ProgressView()
                            .tint(.white)
                    }
                    Text(
                        model.isLoading ? "Logging in..." : "Login"
                    )
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!model.canSubmit || loginTask != nil)
        }
        .padding(24)
        .onDisappear{
            loginTask?.cancel()
        }
        
    
    }
    
}

#Preview {
    LoginView(loginUseCase: AppDependencies.preview.loginUseCase)
        .environment(SessionManager())
}
