//
//  CommonParams.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import Foundation

struct WSResponseParams {
    
    static let WS_RESP_PARAM_ACCESS_TOKEN        = "token"
    static let WS_REPS_PARAM_DATA                = "data"
    static let WS_RESP_PARAM_ERRORS              = "errors"
    static let WS_RESP_PARAM_MESSAGE             = "message"
    static let WS_RESP_PARAM_MESSAGES            = "messages"
    static let WS_RESP_PARAM_RESULTS             = "results"
}

struct CommonResponse {
    static let NO_INTERNET_CONNECTION = "No Internet Connection"
    static let INTERNET = "No internet"
    static let MESSAGE = "message"
    static let SOMETHING_WENT_WRONG = "Something went wrong, Try again"
}

