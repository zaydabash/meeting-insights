//
//  AuthView.swift
//  MeetingInsights
//
//  Login and signup view
//

import SwiftUI

struct AuthView: View {
    @StateObject private var viewModel = AuthViewModel()
    @Binding var isAuthenticated: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Meeting Insights")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 60)
            
            VStack(spacing: 16) {
                TextField("Email", text: $viewModel.email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                
                SecureField("Password", text: $viewModel.password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                if viewModel.isSignup {
                    TextField("Organization Name (optional)", text: $viewModel.orgName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                if let error = viewModel.error {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                Button(action: {
                    Task {
                        await viewModel.submit(isSignup: viewModel.isSignup)
                        if viewModel.isAuthenticated {
                            isAuthenticated = true
                        }
                    }
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text(viewModel.isSignup ? "Sign Up" : "Sign In")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isLoading)
                
                Button(action: {
                    viewModel.isSignup.toggle()
                    viewModel.error = nil
                }) {
                    Text(viewModel.isSignup ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
        }
    }
}

class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var orgName = ""
    @Published var isSignup = false
    @Published var isLoading = false
    @Published var error: String?
    @Published var isAuthenticated = false
    
    @MainActor
    func submit(isSignup: Bool) async {
        isLoading = true
        error = nil
        
        do {
            if isSignup {
                _ = try await APIClient.shared.signup(
                    email: email,
                    password: password,
                    orgName: orgName.isEmpty ? nil : orgName
                )
            } else {
                _ = try await APIClient.shared.login(email: email, password: password)
            }
            isAuthenticated = true
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
}

