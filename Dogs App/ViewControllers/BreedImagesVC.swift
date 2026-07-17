//
//  BreedImagesVC.swift
//  Dogs App
//
//  Created by Radhika Anand on 22/01/25.
//

import UIKit
import SDWebImage
import CoreData
import KRProgressHUD

class BreedImagesVC: UIViewController {

    //MARK: - @IBOutlets
    @IBOutlet weak var btnFilter: UIButton!
    @IBOutlet weak var vwFilter: UIView!
    @IBOutlet weak var lblBreedName: UILabel!
    @IBOutlet weak var collVwImages: UICollectionView!
    
    //MARK: - Variables/Objects
    let viewModel = BreedImagesVM()
    var breedName = String()
    var context: NSManagedObjectContext!
    var favoriteList = [DogsDatabase]()
    var breedList = [String]()
    
    //MARK: - Lifecycle methods
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        if title != "Fav" {
            callApi()
        }
        fetchFavorites()
    }

    //MARK: - Setup UI
    private func setupUI() {
        btnFilter.isHidden = title != "Fav"
        vwFilter.isHidden = title != "Fav"
        context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
        lblBreedName.text = title == "Fav" ? "Favorites" : breedName
    }

    //MARK: - Custom functions
    func callApi() {
        KRProgressHUD.show()
        viewModel.dogImagesApi(Api.breedImages(_name: breedName.lowercased()).endpoint(), param: [:]) { val, msg in
            KRProgressHUD.dismiss()
            if val {
                if self.viewModel.imgList.isEmpty {
                    self.showNoDataMessage(in: self.collVwImages)
                } else {
                    self.removeNoDataMessage(from: self.collVwImages)
                }
                self.collVwImages.reloadData()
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
    @IBAction func actionFilter(_ sender: Any) {
        guard let vc = ViewControllerHelper.getViewController(ofType: .SelectBreedVC) as? SelectBreedVC else {
            return
        }
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        vc.breedList = self.breedList
        vc.selectedBreed = self.breedName
        vc.tableCellDelegate = { val in
            self.lblBreedName.text = !val.isEmpty ? "Favorites: \(val)" : "Favorites"
            self.breedName = val
            self.fetchFavorites()
            if self.favoriteList.isEmpty {
                self.showNoDataMessage(in: self.collVwImages)
            } else {
                self.removeNoDataMessage(from: self.collVwImages)
            }
            self.collVwImages.reloadData()
        }
        self.present(vc, animated: true)
    }
    
    @IBAction func actionBack(_ sender: Any) {
        popView()
    }
}

extension BreedImagesVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    //MARK: - UICollectionViewDelegate, DataSource Methods
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        title == "Fav" ? favoriteList.count : viewModel.imgList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AllBreedsCVC", for: indexPath) as! AllBreedsCVC
        let imageURL: String
        if title == "Fav" {
            imageURL = favoriteList[indexPath.row].dogImg ?? ""
            cell.imgVwDog.sd_setImage(with: URL(string: imageURL), placeholderImage: .placeholderImage())
            cell.lblBreedName.text = "Breed: \(favoriteList[indexPath.row].breedName ?? "")"
            cell.btnFav.setImage(UIImage(named: "ic_fav"), for: .normal)
        } else {
            imageURL = viewModel.imgList[indexPath.row]
            cell.imgVwDog.sd_setImage(with: URL(string: imageURL), placeholderImage: .placeholderImage())
            cell.lblBreedName.text = ""
            let favIcon = isFavorite(breed: breedName, imageURL: imageURL) ? UIImage(named: "ic_fav") : UIImage(named: "ic_unFav")
            cell.btnFav.setImage(favIcon, for: .normal)
        }
        cell.btnFav.tag = indexPath.row
        cell.btnFav.addTarget(self, action: #selector(likeUnlikeAction), for: .touchUpInside)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.size.width / 2 - 10, height: title == "Fav" ? 205 : 150)
    }
    
    @objc func likeUnlikeAction(_ sender: UIButton) {
        let imageURL = title == "Fav" ? favoriteList[sender.tag].dogImg ?? "" : viewModel.imgList[sender.tag]
        
        if isFavorite(breed: !breedName.isEmpty ? breedName : favoriteList[sender.tag].breedName ?? "", imageURL: imageURL) {
            removeFromFavorites(breed: !breedName.isEmpty ? breedName : favoriteList[sender.tag].breedName ?? "", imageURL: imageURL)
        } else {
            addToFavorites(breed: breedName, imageURL: imageURL)
        }
        collVwImages.reloadData()
    }
}

extension BreedImagesVC {
    //MARK: - Core Data Operations

    func fetchFavorites() {
        let fetchRequest: NSFetchRequest<DogsDatabase> = DogsDatabase.fetchRequest()
        if title == "Fav" && !breedName.isEmpty {
            fetchRequest.predicate = NSPredicate(format: "breedName == %@", breedName)
        }
        do {
            favoriteList = try context.fetch(fetchRequest)
            if favoriteList.isEmpty {
                self.showNoDataMessage(in: self.collVwImages)
            } else {
                self.removeNoDataMessage(from: self.collVwImages)
            }
        } catch {
            debugPrint("Error: \(error)")
        }
    }

    func addToFavorites(breed: String, imageURL: String) {
        let newFavorite = DogsDatabase(context: context)
        newFavorite.breedName = breed
        newFavorite.dogImg = imageURL
        do {
            try context.save()
            favoriteList.append(newFavorite)
        } catch {
            debugPrint("Error saving: \(error)")
        }
    }

    func removeFromFavorites(breed: String, imageURL: String) {
        let fetchRequest: NSFetchRequest<DogsDatabase> = DogsDatabase.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "breedName == %@ AND dogImg == %@", breed, imageURL)
        do {
            let favorites = try context.fetch(fetchRequest)
            if let favorite = favorites.first {
                context.delete(favorite)
                try context.save()
                if let index = favoriteList.firstIndex(of: favorite) {
                    favoriteList.remove(at: index)
                    if title == "Fav" {
                        if self.favoriteList.isEmpty {
                            self.showNoDataMessage(in: self.collVwImages)
                        } else {
                            self.removeNoDataMessage(from: self.collVwImages)
                        }
                    }
                }
            }
        } catch {
            debugPrint("Error removing: \(error)")
        }
    }

    func isFavorite(breed: String, imageURL: String) -> Bool {
        return favoriteList.contains { $0.breedName == breed && $0.dogImg == imageURL }
    }
}
