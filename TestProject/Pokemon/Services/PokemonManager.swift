//
//  PokemonManager.swift
//  TestProject
//
//  Created by Anton Kuznetsov on 12.08.2025.
//

import Foundation
import Combine

protocol PokemonManagerProtocol {
    func getPokemonData() -> AnyPublisher<[Pokemon], Error>

}

class PokemonManager: PokemonManagerProtocol {
    let restClient: RESTClientProtocol
    
    init(restClient: RESTClient) {
        self.restClient = restClient
    }
    
    let pokemonResponse: PokemonResponse? = nil
    
    func getPokemonData() -> AnyPublisher<[Pokemon], Error> {

        let endpoint = RESTEndpoint(
            path: "pokemon",
            method: .GET,
            headers: [:],
            body: nil
        )
        
        return restClient.requestPublisherAsyncAwait(endpoint: endpoint)
            .tryMap { (response: PokemonResponse) in
                if !(response.results?.isEmpty ?? false) {
                    return response.results ?? []
                } else {
                    throw PokemonError.emptyValue
                }
            }
            .eraseToAnyPublisher()
    }
    
}

enum PokemonError: LocalizedError {

    case invalidRequest
    case emptyValue
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidRequest:
            return "Invalid request."
        case .unknown(let error):
            return error.localizedDescription
        case .emptyValue:
            return "ERROR array is empty"
        }
    }
}
