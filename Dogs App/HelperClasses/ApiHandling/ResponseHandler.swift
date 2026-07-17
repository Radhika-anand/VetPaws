//
//  ResponseHandler.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import Foundation

class ResponseHandler {
    func parse<T: Decodable>(data: Data) -> Result<T, APIError> {
        do {
            let decoder = JSONDecoder()
            let parsedObject = try decoder.decode(T.self, from: data)
            return .success(parsedObject)
        } catch {
            return .failure(.parsingError("Failed to decode response"))
        }
    }
}
