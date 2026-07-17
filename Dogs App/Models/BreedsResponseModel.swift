//
//  BreedListModel.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import Foundation

struct BreedsResponseModel: Decodable {
    let message: [String: [String]]
}

struct DogBreedData {
    let breedName: String
    let subBreeds: [String]
    
    init(breedName: String, subBreeds: [String]) {
        self.breedName = breedName
        self.subBreeds = subBreeds
    }
}
