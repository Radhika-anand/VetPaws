//
//  Api.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import Foundation
import Alamofire

protocol APIEndpoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var parameters: [String: Any]? { get }
    var headers: HTTPHeaders? { get }
    
    func baseURL() -> String
}

struct ExampleEndpoint: APIEndpoint {
    var path: String
    var method: HTTPMethod
    var parameters: [String: Any]?
    var headers: HTTPHeaders?

    func baseURL() -> String {
        return "https://dog.ceo/api/"
    }
}

enum Api: Equatable {
    case allBreeds
    case breedImages(_name: String)

    func rawValue() -> String {
        switch self {
        case .allBreeds:
            return "breeds/list/all"
        case let .breedImages(name):
            return "breed/\(name)/images"
        }
    }
    
    func endpoint() -> ExampleEndpoint {
        switch self {
        case .allBreeds:
            return ExampleEndpoint(path: rawValue(), method: .get, parameters: nil, headers: nil)
        case .breedImages:
            return ExampleEndpoint(path: rawValue(), method: .get, parameters: nil, headers: nil)
        }
    }
}

enum APIError: Error {
    case noInternet
    case parsingError(String)
    case serverError(String)
    case unknownError

    var localizedDescription: String {
        switch self {
        case .noInternet: return "No internet connection."
        case .parsingError(let message): return "Parsing error: \(message)"
        case .serverError(let message): return "Server error: \(message)"
        case .unknownError: return "An unknown error occurred."
        }
    }
}
