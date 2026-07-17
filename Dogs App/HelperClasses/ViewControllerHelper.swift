//
//  ViewControllerHelper.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import UIKit

enum ViewControllerType : String {
    case AllBreedsVC
    case BreedImagesVC
    case SelectBreedVC
}

class ViewControllerHelper: NSObject {
    class func getViewController(ofType viewControllerType: ViewControllerType) -> UIViewController {
        var viewController: UIViewController?
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        viewController = storyboard.instantiateViewController(withIdentifier: viewControllerType.rawValue)
        if let vc = viewController {
            return vc
        } else {
            return UIViewController()
        }
    }
}
