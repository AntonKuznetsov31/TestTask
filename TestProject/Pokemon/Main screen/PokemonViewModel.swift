//
//  PokemonViewModel.swift
//  TestProject
//
//  Created by Anton Kuznetsov on 12.08.2025.
//

import Foundation
import Combine

final class PokemonViewModel: ObservableObject {
    @Published var pokemonData: [Pokemon]? = nil

    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var loadSuccess: Bool = false
    
    private let pokemonManager: PokemonManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(pokemonManager: PokemonManagerProtocol) {
        self.pokemonManager = pokemonManager
    }
    
    func getPokemonData() {
        isLoading = true
        errorMessage = nil
        
        pokemonManager.getPokemonData()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] result in
                self?.pokemonData = result
                print(result)
            }
            .store(in: &cancellables)
    }
}
