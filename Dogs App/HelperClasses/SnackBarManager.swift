//
//  SnackBarManager.swift
//  Dogs App
//
//  Created by Radhika Anand on 24/01/25.
//

import UIKit
import TTGSnackbar

class SnackBarManager {
    
    static let shared = SnackBarManager()
    
    private init() {}
    
    func showSnackBar(message: String) {
        guard UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) is UIWindowScene else {
            debugPrint("Error: No active key window found.")
            return
        }
        
        let snackBar = TTGSnackbar(message: message, duration: .middle)
        snackBar.backgroundColor = .black
        snackBar.show()
    }
}
