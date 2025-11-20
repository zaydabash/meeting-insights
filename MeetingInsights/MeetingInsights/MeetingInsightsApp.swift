//
//  MeetingInsightsApp.swift
//  MeetingInsights
//
//  Main app entry point
//

import SwiftUI

@main
struct MeetingInsightsApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
    }
}

class AppState: ObservableObject {
    @Published var isAuthenticated: Bool {
        didSet {
            if !isAuthenticated {
                // Clear any cached data on logout
            }
        }
    }
    
    init() {
        // Check if user is already authenticated
        self.isAuthenticated = APIClient.shared.isAuthenticated
    }
}

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        if appState.isAuthenticated {
            MeetingListView(isAuthenticated: $appState.isAuthenticated)
        } else {
            AuthView(isAuthenticated: $appState.isAuthenticated)
        }
    }
}

