//
//  CustomDialogView.swift
//  mts Meet Serbia
//
//  Created by Nemanja ducic on 19.3.25..
//


import UIKit

class CustomDialogView: UIView,UITableViewDelegate,UITableViewDataSource, NavigationFilterTapped {
    
    @IBOutlet weak var backButton: UIButton!
    
    @IBOutlet weak var filterViewLabel: UILabel!
    var isShowingSubcategories = false

    private var filterCellData = CategoryData().items
    private var filterSelected = [false,false,false,false,false,false,false,false,false,false,false,false,false]
    func didSelectRow(index: Int) {
        if backButton.isHidden {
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
                backButton.isHidden = false
                filterSelected.removeAll()
                for _ in subcategoryData {
                    filterSelected.append(false)
                }
                filterViewLabel.text = backButton.isHidden ? LocalizationManager.shared.localizeString(localizableString:"getChooseLocalitiesNavigationText") : LocalizationManager.shared.localizeString(localizableString:"getSubcategoryPickText")
                

                filterCellData = subcategoryData
                filtersTableView.reloadData()
            }}
    }
   
    func buttonTapped(in cell: CategoriesInNavigationTableViewCell) {
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filterCellData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = filtersTableView.dequeueReusableCell(withIdentifier: "filterTableCell", for: indexPath) as! CategoriesInNavigationTableViewCell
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
    
    
    @IBOutlet weak var distanceLabel: UILabel!
    @IBOutlet weak var kmLabel: UILabel!
    @IBOutlet weak var filtersTableView: UITableView!
    // Your outlets for the dialog UI components
    @IBOutlet weak var isSlider: UISlider!
    
    @IBOutlet weak var saveButton: UIButton!
    
    // You can also add custom initialization if needed
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
        private func commonInit() {
            let nibObjects = UINib(nibName: "CustomDialogView", bundle: Bundle.main).instantiate(withOwner: self, options: nil)

            print("✅ Loaded Nib Objects: \(nibObjects)")

            guard let view = nibObjects.first as? UIView else {
                print("❌ Error: First object is not a UIView. Instead found: \(type(of: nibObjects.first))")
                return
            }
            filtersTableView.register(UINib(nibName: "CategoriesInNavigationTableViewCell", bundle: nil), forCellReuseIdentifier: "filterTableCell")
            filtersTableView.delegate = self
            filtersTableView.dataSource = self
      
            view.frame = self.bounds
            addSubview(view)
        }

    @IBAction func saveButtonClick(_ sender: Any) {
    }
    
   
}
