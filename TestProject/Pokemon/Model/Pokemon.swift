//
//  Pokemon.swift
//  TestProject
//
//  Created by Anton Kuznetsov on 12.08.2025.
//

import Foundation

struct Pokemon: Codable {
    let name: String
    let url: String
}

struct PokemonResponse: Codable {
    let count: Int?
    let next: String?
    let previous: String?
    let results: [Pokemon]?
}
