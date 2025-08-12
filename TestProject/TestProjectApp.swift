//
//  TestProjectApp.swift
//  TestProject
//
//  Created by Anton Kuznetsov on 12.08.2025.
//

import SwiftUI
import SwiftData

@main
struct TestProjectApp: App {
    var body: some Scene {
        WindowGroup {
            AppEntryPoint()
                .environmentObject(Coordinator())
        }
    }
}

struct AppEntryPoint: View {

    @EnvironmentObject private var coordinator: Coordinator
    let di = DependencyInjectionContainer.shared
    
    var body: some View {
        Group {
            NavigationStack(path: $coordinator.path) {
                di.makePokemonView()
            }
        }
        .task {
           
        }
    }
}
