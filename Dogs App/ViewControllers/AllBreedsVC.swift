//
//  ViewController.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import UIKit
import KRProgressHUD

class AllBreedsVC: UIViewController {
    //MARK: - @IBOutlets
    @IBOutlet weak var collVwBreeds: UICollectionView!
    //MARK: - Variables/Objects
    let viewModel = AllBreedsVM()
    var arrBreed = [String]()
    //MARK: - Lifecycle methods
    override func viewDidLoad() {
        super.viewDidLoad()
        callApi()
    }
    
    //MARK: - Custom functions
    func callApi() {
        KRProgressHUD.show()
        viewModel.breedListApi(Api.allBreeds.endpoint(), param: [:]) { val, msg in
            KRProgressHUD.dismiss()
            if val {
                if self.viewModel.breedList.isEmpty {
                    self.showNoDataMessage(in: self.collVwBreeds)
                } else {
                    self.removeNoDataMessage(from: self.collVwBreeds)
                }
                self.collVwBreeds.reloadData()
            } else {
                if msg == CommonResponse.INTERNET {
                    SnackBarManager.shared.showSnackBar(message: CommonResponse.NO_INTERNET_CONNECTION)
                } else {
                    SnackBarManager.shared.showSnackBar(message: msg)
                }
            }
        }
    }
    
    //MARK: - @IBActions
    @IBAction func actionFavoritePics(_ sender: Any) {
        
        guard let vc = ViewControllerHelper.getViewController(ofType: .BreedImagesVC) as? BreedImagesVC else {
            return
        }
        
        let arrBreed = viewModel.breedList.map { $0.breedName }
        
        guard !arrBreed.isEmpty else {
            return
        }
        vc.breedList = arrBreed
        self.pushView(vc: vc, title: "Fav")
    }
}

extension AllBreedsVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.breedList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AllBreedsCVC", for: indexPath) as! AllBreedsCVC
        cell.lblBreedName.text = viewModel.breedList[indexPath.row].breedName
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.size.width/2 - 10, height: 50)
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let vc = ViewControllerHelper.getViewController(ofType: .BreedImagesVC) as! BreedImagesVC
        vc.breedName = viewModel.breedList[indexPath.row].breedName
        self.pushView(vc: vc)
    }
}
