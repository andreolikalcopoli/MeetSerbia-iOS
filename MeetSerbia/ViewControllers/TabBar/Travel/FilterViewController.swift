//
//  FilterViewController.swift
//  mts Meet Serbia
//
//  Created by Nemanja ducic on 4.4.25..
//
import UIKit
protocol SelectedFiltersNavigationDelegate: AnyObject {
    func didSelectFilters(_ filters: [String])
}

class FilterViewController:UIViewController,UITableViewDelegate,UITableViewDataSource, NavigationFilterTapped {
    private var filterCellData = CategoryData().items
    private var filterSelected = [false,false,false,false,false,false,false,false,false,false,false,false,false]
    var isShowingSubcategories = false
    private var stringFilters = [String]()
    weak var delegate: SelectedFiltersNavigationDelegate?  // Weak to avoid retain cycles

    @IBOutlet weak var buttonBack: UIButton!
    func didSelectRow(index: Int) {
        //        if buttonBack.isHidden {
        let selectedCategory = filterCellData[index]
        if selectedCategory.subcategory.count != 1 {
            isShowingSubcategories = true
            var subcategoryData: [DataModel] = []
            for i in 0..<selectedCategory.subcategory.count {
                let subcategory = DataModel(
                    category: selectedCategory.subcategory[i],
                    categoryEng: selectedCategory.subcategoryEng[i],
                    categoryLat: selectedCategory.subcategoryLat[i],
                    subcategory: [],
                    subcategotyLat: [],
                    subcategoryEng: [],
                    expanded: false,
                    categoryImageData: "",
                    imageData: []
                )
                subcategoryData.append(subcategory)
            }
            buttonBack.isHidden = false
            filterSelected.removeAll()
            for i in  subcategoryData {
                filterSelected.append(false)
            }
            topTitleLabel.text = buttonBack.isHidden ? LocalizationManager.shared.localizeString(localizableString:"getChooseLocalitiesNavigationText") : LocalizationManager.shared.localizeString(localizableString:"getSubcategoryPickText")
            
            
            filterCellData = subcategoryData
            filterTableView.reloadData()
        }
//    }
    }
    
    func buttonTapped(in cell: CategoriesInNavigationTableViewCell) {
        guard let indexPath = filterTableView.indexPath(for: cell) else {
            return
        }
        filterSelected[indexPath.row].toggle()
        stringFilters.toggle(element: filterCellData[indexPath.row].categoryLat.lowercased())
        filterTableView.reloadData()

    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filterCellData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = filterTableView.dequeueReusableCell(withIdentifier: "filterTableCell", for: indexPath) as! CategoriesInNavigationTableViewCell
        cell.selectionStyle = .none
        if UserDefaultsManager.language == "sr-Latn" {
            cell.categoryNameLabel.text = filterCellData[indexPath.row].categoryLat
        } else if UserDefaultsManager.language == "en" {
            cell.categoryNameLabel.text = filterCellData[indexPath.row].categoryEng
            
        } else {
            cell.categoryNameLabel.text = filterCellData[indexPath.row].category
            
        }
        let imageName = filterSelected[indexPath.row] ? "checkmark.square" : "squareshape"
        cell.checkButton.setImage(UIImage(systemName: imageName), for: .normal)
        cell.arrowButton.isHidden = filterCellData[indexPath.row].subcategory.count == 1 || filterCellData[indexPath.row].subcategory.count == 0
        
        
        cell.delegate = self
        return cell
    }
    
    
    @IBOutlet weak var topTitleLabel: UILabel!
    @IBOutlet weak var filterTableView: UITableView!
    
    @IBOutlet weak var filtersButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        filterTableView.register(UINib(nibName: "CategoriesInNavigationTableViewCell", bundle: nil), forCellReuseIdentifier: "filterTableCell")
        filterTableView.delegate = self
        filterTableView.dataSource = self
        topTitleLabel.text = LocalizationManager.shared.localizeString(localizableString:"getChooseLocalitiesNavigationText")
        buttonBack.isHidden = true
        filtersButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString: "getSaveText"), for: .normal)

    }
    
    
    @IBAction func filtersButtonClick(_ sender: Any) {
        if stringFilters.isEmpty {
            dismiss(animated: true)
        } else {
            delegate?.didSelectFilters(stringFilters)
            dismiss(animated: true)

        }
    }
    
    @IBAction func backButtonClick(_ sender: Any) {
        if isShowingSubcategories {
            isShowingSubcategories = false
            buttonBack.isHidden = true
            filterSelected.removeAll()
            filterCellData = CategoryData().items
            for i in filterCellData {
                filterSelected.append(false)
            }
            filterTableView.reloadData()
            
        }
        topTitleLabel.text = buttonBack.isHidden ? LocalizationManager.shared.localizeString(localizableString:"getChooseLocalitiesNavigationText") : LocalizationManager.shared.localizeString(localizableString:"getSubcategoryPickText")
    }
    
}
