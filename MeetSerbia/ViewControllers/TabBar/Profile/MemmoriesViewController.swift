//
//  MemmoriesViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 9.3.23..
//

import Foundation
import UIKit
import Firebase
import Kingfisher
import iProgressHUD

class MemmoriesViewController : UIViewController,UITableViewDelegate,UITableViewDataSource {
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait  
    }
    let dateArray = ["23. МАЈ 2023 - БАЊСКА СТЕНА"]
    let descArray = ["Прелепо дружење са пријатељима и породицом!"]
    let profileImages = [UIImage(named: "placeholder_profile")]
    let memmoryImages = [UIImage(named: "holder_memmory")]
    private let networking = NetworkService.shared

     
    @IBOutlet weak var addMemoryButton: UIButton!
    var profileImage:UIImage?
    private var memoriesArray = [MemoryModel(description: "", location: "", id: "",image: "IImage()",createdAtUtc: "")]
    @IBOutlet weak var memmoriesTableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initSetup()
    }

    private func initSetup(){

        memmoriesTableView.register(UINib(nibName: "MemmoryTableViewCell", bundle: nil), forCellReuseIdentifier: "memmoryCell")
        memmoriesTableView.delegate = self
        memmoriesTableView.dataSource = self

        iProgressHUD.sharedInstance().attachProgress(toView: self.view)
        addMemoryButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString:"addNewMemoryText"), for: .normal)
        view.updateCaption(text: LocalizationManager.shared.localizeString(localizableString:"loadingText"))
        self.tabBarController?.tabBar.isHidden = true
        view.showProgress()
     


    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return memoriesArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = memmoriesTableView.dequeueReusableCell(withIdentifier: "memmoryCell", for: indexPath) as! MemmoryTableViewCell
      
        let memory = memoriesArray[indexPath.row]
         
        Task {
                // Check if there's a valid URL for the image
                guard let imageUrl = memory.image, !imageUrl.isEmpty else {
                    cell.memmoryImageView.image = UIImage(named: "placeholderImage")
                    return
                }
                
                networking.downloadImage(from: imageUrl) { downloadedImage, error in
                    DispatchQueue.main.async {
                        if let error = error {
                            print("Failed to download image: \(error.localizedDescription)")
                            cell.memmoryImageView.image = UIImage(named: "placeholderImage")
                        } else {
                            cell.memmoryImageView.image = downloadedImage
                        }
                    }
                }
            }
    
        cell.desriptionLabel.text = memory.description
        cell.dateAndLocationLabel.text = memory.location
        cell.profileImage.image = profileImage

        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 350
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        Task {
            do {
              try await  memoriesArray = networking.getMemories()
                DispatchQueue.main.async {
                    self.view.dismissProgress()
                    self.memmoriesTableView.reloadData()
                    AppUtility.lockOrientation(.portrait)

                }
            } catch {
                print("Error getting memories")
            }
        }
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(true)
        self.tabBarController?.tabBar.isHidden = false

    }
    
 
    @IBAction func addMemoClicked(_ sender: Any) {
        performSegue(withIdentifier: "addMemo", sender: nil)
    }
  
}

