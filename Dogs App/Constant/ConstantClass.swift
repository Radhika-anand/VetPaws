//
//  ContantClass.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import UIKit

let appDelegate = UIApplication.shared.delegate as! AppDelegate
@available(iOS 13.0, *)
let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as! SceneDelegate

let kStatus = "status"
let kIsSuccess = 200 //success
let kIsFailure = 0
let kUserNotFound = 401 //logout
let kUserBlocked = 403 //logout
let kOk = "Ok"

let AlertViewTitle = "Dogs App"
let ErrorMessage = "Oops something went wrong, please try again later"
