//
//  AllBreedsVM.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//
import Foundation

class AllBreedsVM: NSObject {
    
    var breedList: [DogBreedData] = []
    
    func breedListApi(_ endpoint: APIEndpoint, param:[String:AnyObject], _ completion: @escaping (Bool,String) -> Void) {
        
        APIClient.request(endpoint: endpoint, method: .get) { (result: Result<BreedsResponseModel, APIError>) in
            switch result {
            case .success(let response):
                debugPrint(response)
                
                self.breedList.removeAll()
                
                for (breed, subBreeds) in response.message {
                    let breedData = DogBreedData(breedName: breed.capitalized, subBreeds: subBreeds)
                    self.breedList.append(breedData)
                }
                
                completion(true, "Data received successfully.")
                
            case .failure(let error):
                completion(false, "Error: \(error.localizedDescription)")
            }
        }
    }
}
