//
//  DependencyInjector.swift
//  TestProject
//
//  Created by Anton Kuznetsov on 12.08.2025.
//


import SwiftUI
import Foundation

final class DependencyInjectionContainer {
    static let shared = DependencyInjectionContainer()
    private init() {}
    
    private lazy var restClient: RESTClientProtocol = {
        RESTClient(baseURL: URL(string: "https://pokeapi.co/api/v2/")!)
    }()
    
    func makeRestService() -> RESTClientProtocol {
        restClient
    }
    
    func makePokemonManager() -> PokemonManagerProtocol {
        PokemonManager(restClient: restClient as! RESTClient)
    }
    
    func makePokemonViewModel() -> PokemonViewModel {
        PokemonViewModel(pokemonManager: makePokemonManager())
    }
    
    func makePokemonView() -> some View {
        PokemonView(viewModel: makePokemonViewModel())
    }
}
