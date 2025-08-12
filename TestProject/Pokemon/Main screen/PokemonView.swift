//
//  PokemonView.swift
//  TestProject
//
//  Created by Anton Kuznetsov on 12.08.2025.
//

import SwiftUI

struct PokemonView: View {
    
    @ObservedObject var viewModel: PokemonViewModel
    
    init(viewModel: PokemonViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        List {
            ForEach(viewModel.pokemonData ?? [], id: \.name, content: { element in
                PokemonCell(name: element.name)
            })
        }
        .task {
            viewModel.getPokemonData()
        }
    }
}

struct PokemonCell: View {
    let name: String
    var body: some View {
        Text(name)
    }
}

