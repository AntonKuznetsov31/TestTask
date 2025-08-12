//
//  RESTClient.swift
//  TestProject
//
//  Created by Anton Kuznetsov on 12.08.2025.
//

import Foundation
import Foundation
import Combine


protocol RESTClientProtocol {
    func request<T: Decodable>(endpoint: RESTEndpoint) async throws -> T
    func requestPublisherAsyncAwait<T: Decodable>(endpoint: RESTEndpoint) -> AnyPublisher<T, Error>
}


struct RESTEndpoint {
    /// Supported HTTP methods.
    enum HTTPMethod: String {
        case GET, POST, PUT, DELETE
    }
    
    /// Path component appended to the base URL.
    let path: String
    
    /// HTTP method for the request.
    let method: HTTPMethod
    
    /// Optional HTTP headers.
    let headers: [String: String]?
    
    /// Optional HTTP body data.
    let body: Data?
}

/// Enum describing possible errors produced by `RESTClient`.
enum RESTClientError: Error {
    case network(Error)                 /// Network or URLSession related error.
    case badRequest(message: String?)   /// HTTP 400 error.
    case unauthorized(message: String?) /// HTTP 401 error.
    case forbidden(message: String?)    /// HTTP 403 error.
    case notFound(message: String?)     /// HTTP 404 error.
    case clientError(statusCode: Int, message: String?) /// Other 4xx HTTP errors.
    case internalServerError(message: String?)          /// HTTP 500 error.
    case badGateway(message: String?)                   /// HTTP 502 error.
    case serviceUnavailable(message: String?)           /// HTTP 503 error.
    case serverError(statusCode: Int, message: String?) /// Other 5xx HTTP errors.
    case noData                                         /// Empty response data.
    case decoding(Error)                                /// JSON decoding error.
}

/// Concrete implementation of a REST client for network requests.
final class RESTClient: RESTClientProtocol {
    private let baseURL: URL
    private let session: URLSession
    private let jsonDecoder: JSONDecoder
    
    /// Initializes a new instance of `RESTClient`.
    /// - Parameters:
    ///   - baseURL: The base URL for all requests.
    ///   - session: The URLSession instance to use (default is `.shared`).
    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        
        // Configure JSONDecoder with common strategies.
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        self.jsonDecoder = decoder
    }
    
    private func parseMessage(from data: Data?) -> String? {
        guard let data = data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    func request<T: Decodable>(endpoint: RESTEndpoint) async throws -> T {
        let url = baseURL.appendingPathComponent(endpoint.path)
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = endpoint.method.rawValue
        urlRequest.allHTTPHeaderFields = endpoint.headers
        urlRequest.httpBody = endpoint.body
        
        let (data, response) = try await session.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw RESTClientError.network(NSError(domain: "RESTClient", code: -1))
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            break
            
        case 400:
            throw RESTClientError.badRequest(message: parseMessage(from: data))
        case 401:
            throw RESTClientError.unauthorized(message: parseMessage(from: data))
        case 403:
            throw RESTClientError.forbidden(message: parseMessage(from: data))
        case 404:
            throw RESTClientError.notFound(message: parseMessage(from: data))
        case 405...499:
            throw RESTClientError.clientError(statusCode: httpResponse.statusCode, message: parseMessage(from: data))
        case 500:
            throw RESTClientError.internalServerError(message: parseMessage(from: data))
        case 502:
            throw RESTClientError.badGateway(message: parseMessage(from: data))
        case 503, 504:
            throw RESTClientError.serviceUnavailable(message: parseMessage(from: data))
        case 501...599:
            throw RESTClientError.serverError(statusCode: httpResponse.statusCode, message: parseMessage(from: data))
            
        default:
            throw RESTClientError.network(NSError(domain: "RESTClient",
                                                  code: httpResponse.statusCode,
                                                  userInfo: [NSLocalizedDescriptionKey: parseMessage(from: data) ?? "HTTP error"]))
        }
        
        guard !data.isEmpty else {
            throw RESTClientError.noData
        }
        
        do {
            return try jsonDecoder.decode(T.self, from: data)
        } catch {
            throw RESTClientError.decoding(error)
        }
    }
    
 
}

extension RESTClient {
    
    func requestPublisherAsyncAwait<T: Decodable>(endpoint: RESTEndpoint) -> AnyPublisher<T, Error> {
        Deferred {
            Future { promise in
                Task {
                    do {
                        let result: T = try await self.request(endpoint: endpoint)
                        promise(.success(result))
                    } catch {
                        promise(.failure(error))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }
}
