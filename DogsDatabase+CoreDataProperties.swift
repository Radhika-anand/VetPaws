//
//  DogsDatabase+CoreDataProperties.swift
//  
//
//  Created by Radhika Anand on 23/01/25.
//
//

import Foundation
import CoreData


extension DogsDatabase {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<DogsDatabase> {
        return NSFetchRequest<DogsDatabase>(entityName: "DogsDatabase")
    }

    @NSManaged public var breedName: String?
    @NSManaged public var dogImg: String?

}
