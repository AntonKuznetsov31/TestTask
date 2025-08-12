//
//  Coordinator.swift
//  TestProject
//
//  Created by Anton Kuznetsov on 12.08.2025.
//

import Foundation


import Foundation

enum AppRoute: Hashable {
    case pokemon(id: UUID)
    
    static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        switch (lhs, rhs) {
        case let (.pokemon(id1), .pokemon(id2)):
            return id1 == id2
        }
    }
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case .pokemon(let id):
            hasher.combine("pokemon")
            hasher.combine(id)
        }
    }
}

@MainActor
final class Coordinator: ObservableObject {
    @Published var path: [AppRoute] = []
    
    func push(_ route: AppRoute) {
        path.append(route)
    }
    
    func pop() {
        _ = path.popLast()
    }
    
    func popToRoot() {
        path.removeAll()
    }
}
