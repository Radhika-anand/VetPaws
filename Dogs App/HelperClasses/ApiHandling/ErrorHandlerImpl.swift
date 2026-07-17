//
//  ErrorHandlerImpl.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import Foundation

class ErrorHandlerImpl: ErrorHandler {
    func handleError(_ error: Error) -> APIError {
        if let afError = error.asAFError {
            switch afError {
            case .sessionTaskFailed(let sessionError as URLError):
                if sessionError.code == .notConnectedToInternet {
                    return .noInternet
                }
            default:
                return .unknownError
            }
        }
        return .unknownError
    }
}
