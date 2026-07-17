//
//  ApiManager.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import UIKit
import Alamofire

//MARK: - Protocol for Network Requests
protocol NetworkRequestable {
    func request<T: Decodable>(endpoint: APIEndpoint,
                               method: HTTPMethod,
                               parameters: [String: Any]?,
                               headers: HTTPHeaders?,
                               completion: @escaping (Swift.Result<T, APIError>) -> Void)
}


//MARK: - Protocol for Error Handling
protocol ErrorHandler {
    func handleError(_ error: Error) -> APIError
}


struct APIClient {
    
    static let errorHandler = ErrorHandlerImpl()
    
    static func request<T: Decodable>(
        endpoint: APIEndpoint,
        method: HTTPMethod,
        parameters: [String: Any]? = nil,
        headers: HTTPHeaders? = nil,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        guard isConnectedToInternet() else {
            completion(.failure(.noInternet))
            return
        }
        
        let session = Session.default
        
        let urlString = endpoint.baseURL() + endpoint.path
        
        session.request(urlString,
                        method: method,
                        parameters: parameters ?? endpoint.parameters,
                        encoding: URLEncoding.default,
                        headers: headers ?? endpoint.headers,
                        requestModifier: { $0.timeoutInterval = 120 })
        .validate()
        .responseData { response in
            switch response.result {
            case .success(let data):
                
                let result: Result<T, APIError> = ResponseHandler().parse(data: data)
                debugPrint(result)
                handleSuccessResponse(data: data, completion: completion)
                
            case .failure(let error):
                
                let apiError = errorHandler.handleError(error)
                debugPrint(apiError)
                completion(.failure(apiError))
            }
        }
    }
    
    // Check for internet connectivity
    static func isConnectedToInternet() -> Bool {
        return NetworkReachabilityManager()?.isReachable ?? false
    }
    
    
    // Handle Success Response
    private static func handleSuccessResponse<T: Decodable>(data: Data, completion: @escaping (Result<T, APIError>) -> Void) {
        do {
            if let asJSON = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                if isSuccess(json: asJSON) {
                    debugPrint(asJSON)
                    if let result = asJSON[WSResponseParams.WS_RESP_PARAM_RESULTS] as? [String: Any] {
                        if let error = result[WSResponseParams.WS_RESP_PARAM_ERRORS] as? [[String: Any]] {
                            if let msgs = error.first?[WSResponseParams.WS_RESP_PARAM_MESSAGES] as? [String], let msg = msgs.first {
                                completion(.failure(.parsingError(msg)))
                            }
                        } else {
                            let msg = asJSON[CommonResponse.MESSAGE] as? String ?? ""
                            debugPrint(msg)
                            
                            do {
                                let decoder = JSONDecoder()
                                let decodedResponse = try decoder.decode(T.self, from: data)
                                completion(.success(decodedResponse))
                            } catch {
                                completion(.failure(.parsingError("Failed to decode response into model: \(error.localizedDescription)")))
                            }
                        }
                    } else {
                        let msg = asJSON[CommonResponse.MESSAGE] as? String ?? ""
                        debugPrint(msg)
                        
                        do {
                            let decoder = JSONDecoder()
                            let decodedResponse = try decoder.decode(T.self, from: data)
                            completion(.success(decodedResponse))
                        } catch {
                            completion(.failure(.parsingError("Failed to decode response into model: \(error.localizedDescription)")))
                        }
                    }
                } else if asJSON.isEmpty {
                    completion(.success([] as! T))
                } else if let error = asJSON[WSResponseParams.WS_RESP_PARAM_ERRORS] as? [[String: Any]] {
                    if let msgs = error.first?[WSResponseParams.WS_RESP_PARAM_MESSAGES] as? [String], let msg = msgs.first {
                        completion(.failure(.parsingError(msg)))
                    }
                } else {
                    handleFailureResponse(asJSON: asJSON, completion: completion)
                }
            } else {
                handleNonJSONResponse(data: data, completion: completion)
            }
        } catch {
            completion(.failure(.parsingError("Failed to decode response: \(error.localizedDescription)")))
        }
    }

    
    // Handle failure case
    private static func handleFailureResponse<T: Decodable>(asJSON: [String: Any], completion: @escaping (Result<T, APIError>) -> Void) {
            if let msg = asJSON[CommonResponse.MESSAGE] as? String {
                debugPrint(msg)
                completion(.failure(.parsingError(msg)))
            } else {
                let result = asJSON[WSResponseParams.WS_RESP_PARAM_RESULTS] as? [[String: Any]] ?? []
                let msg = result.first?[WSResponseParams.WS_RESP_PARAM_MESSAGES] as? [String] ?? []
                let response = asJSON["response"] as? [String: Any]
                let response1 = response?["Response"] as? [String: Any]
                let error = response1?["Error"] as? [String: Any]
                let errorMsg = error?["ErrorMessage"] as? String
                
                if msg.first ?? "" == "" {
                    if errorMsg != "" && errorMsg != nil {
                        completion(.failure(.parsingError(errorMsg ?? "")))
                    } else if let data = asJSON[WSResponseParams.WS_REPS_PARAM_DATA] as? String {
                        completion(.failure(.parsingError(data)))
                    } else {
                        completion(.failure(.parsingError(CommonResponse.SOMETHING_WENT_WRONG)))
                    }
                } else {
                    completion(.failure(.parsingError(msg.first ?? CommonResponse.SOMETHING_WENT_WRONG)))
                }
            }
        }


    // Handle non-JSON response case
    private static func handleNonJSONResponse<T: Decodable>(data: Data, completion: @escaping (Result<T, APIError>) -> Void) {
        do {

            if let asJSON = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
                if !asJSON.isEmpty {
                    completion(.success(asJSON as! T))
                }
            }
        } catch {
            completion(.failure(.parsingError("Failed to decode response")))
        }
    }
    
    private static func isSuccess(json: [String: Any]) -> Bool {
        return json["status"] as? String == "success"
    }
}
