//
//  SelectBreedVC.swift
//  Dogs App
//
//  Created by Radhika Anand on 23/01/25.
//

import UIKit

class SelectBreedVC: UIViewController {
    // MARK: - @IBOutlets
    @IBOutlet weak var txtFldSearch: UITextField!
    @IBOutlet weak var tblVwList: UITableView!
    
    // MARK: - Variables
    var selectedBreed = String()
    var breedList: [String] = []
    var nonFilteredNames: [String] = []

    typealias tableCellCompletion = (_ breedName: String) -> Void
    var tableCellDelegate: tableCellCompletion? = nil

    // MARK: - Lifecycle methods
    override func viewDidLoad() {
        super.viewDidLoad()
        nonFilteredNames = breedList
    }
    
    // MARK: - @IBActions
    @IBAction func actionFilterCancel(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            dismiss(animated: true)
        case 1:
            self.dismiss(animated: true) { [weak self] in
                guard let self = self, let tableCell = self.tableCellDelegate else { return }
                tableCell(self.selectedBreed)
            }
        default:
            break
        }
    }
    
    @IBAction func actionReset(_ sender: Any) {
        selectedBreed = ""
        tblVwList.reloadData()
        self.dismiss(animated: true) { [weak self] in
            guard let self = self, let tableCell = self.tableCellDelegate else { return }
            tableCell(self.selectedBreed)
        }
    }
}

extension SelectBreedVC: UITableViewDelegate, UITableViewDataSource {
    
    // MARK: - TableView DataSource and Delegate Methods
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return breedList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SelectBreedTVC") as! SelectBreedTVC
        let breedName = breedList[indexPath.row]
        cell.lblBreedName.text = breedName
        cell.backgroundColor = selectedBreed == breedName ? .systemGray4 : .clear
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedBreed = breedList[indexPath.row]
        view.endEditing(true)
        tblVwList.reloadData()
    }
}

extension SelectBreedVC: UITextFieldDelegate {
    
    // MARK: - UITextField Delegate Methods
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        filterNames()
        textField.resignFirstResponder()
        return true
    }
    
    func filterNames() {
        guard let searchText = txtFldSearch.text?.lowercased(), !searchText.isEmpty else {
            breedList = nonFilteredNames
            tblVwList.reloadData()
            return
        }
        
        breedList = nonFilteredNames.filter { $0.lowercased().contains(searchText) }
        tblVwList.reloadData()
    }
    
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        textField.text = ""
        breedList = nonFilteredNames
        tblVwList.reloadData()
        return false
    }
}
