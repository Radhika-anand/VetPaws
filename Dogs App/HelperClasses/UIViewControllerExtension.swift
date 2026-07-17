//
//  UIViewControllerExtension.swift
//  Dogs App
//
//  Created by Radhika Anand on 23/01/25.
//

import UIKit

extension UIViewController {
    
    func popView(){
        self.navigationController?.popViewController(animated: true)
    }
    func pushView(vc:UIViewController, title: String = "", animated: Bool = true){
        DispatchQueue.main.async {
            vc.title = title
            self.navigationController?.pushViewController(vc, animated: animated)
        }
    }
    func setView(vc: UIViewController, animation: Bool = true){
        DispatchQueue.main.async {
            self.navigationController?.setViewControllers([vc], animated: animation)
        }
    }
    func showNoDataMessage(in view: UIView, message: String = "No Data Found!") {
        let noDataLabel = UILabel()
        noDataLabel.text = message
        noDataLabel.textColor = .gray
        noDataLabel.textAlignment = .center
        noDataLabel.tag = 999
        noDataLabel.numberOfLines = 0
        noDataLabel.font = UIFont.systemFont(ofSize: 16)
        
        noDataLabel.frame = CGRect(x: 0, y: 0, width: view.frame.size.width, height: view.frame.size.height)
        
        view.addSubview(noDataLabel)
    }
    
    func removeNoDataMessage(from view: UIView) {
        if let noDataLabel = view.viewWithTag(999) {
            noDataLabel.removeFromSuperview()
        }
    }
}
