//
//  BreedImagesVM.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import UIKit

class BreedImagesVM: NSObject {
    
    var imgList: [String] = []
    
    func dogImagesApi(_ endpoint: APIEndpoint, param:[String:AnyObject], _ completion: @escaping (Bool,String) -> Void) {
        
        APIClient.request(endpoint: endpoint, method: .get) { (result: Result<DogImagesModel, APIError>) in
            switch result {
            case .success(let response):
                debugPrint(response)
                self.imgList = response.message
                completion(true, "Images loaded successfully")
            case .failure(let error):
                completion(false, "Error: \(error.localizedDescription)")
            }
        }
    }
}
