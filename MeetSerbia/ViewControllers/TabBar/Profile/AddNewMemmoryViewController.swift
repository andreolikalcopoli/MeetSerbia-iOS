//
//  AddNewMemmoryViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 13.3.23..
//

import Foundation
import UIKit
import Firebase
import FirebaseStorage
import FirebaseDatabase

class AddNewMemmoryViewController:UIViewController,UIImagePickerControllerDelegate, UINavigationControllerDelegate{
    private let refrence = Database.database().reference()
    
    let imagePickerController = UIImagePickerController()
    var selectedImage: UIImage?
    private let networking = NetworkService.shared
    
    @IBOutlet weak var addNewMemmoryButton: UIButton!
    
    @IBOutlet weak var descTitle: UITextField!
    @IBOutlet weak var memoryTitleLabel: UITextField!
    @IBOutlet weak var myJurneyTf: UITextField!
    @IBOutlet weak var enterDescriptionTF: UITextField!
    @IBOutlet weak var photoButton: UIButton!
    @IBOutlet weak var photoTitle: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        uiSetup()
    }
    
    private func uiSetup(){
        imagePickerController.delegate = self
        imagePickerController.sourceType = .photoLibrary
        if Constants().userDefLangugaeKey == "en" {
            self.title = "ADD NEW MEMORY"
            memoryTitleLabel.text = "Title"
            descTitle.text = "Description"
            enterDescriptionTF.placeholder = "Enter Description..."
            myJurneyTf.placeholder = "My Travel"
            photoTitle.text = "Photography"

        }else if Constants().userDefLangugaeKey == "sr-Latn"{
            self.title = "DODAJ NOVU USPOMENU"
            memoryTitleLabel.text = "Naslov"
            descTitle.text = "Opis"
            enterDescriptionTF.placeholder = "Unesi opis..."
            myJurneyTf.placeholder = "Moje Putovanje"
            photoTitle.text = "Fotografija"
            
        }
 
    let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        memoryTitleLabel.addGestureRecognizer(tapGesture)
        descTitle.addGestureRecognizer(tapGesture)
    view.addGestureRecognizer(tapGesture)
}
@objc func dismissKeyboard() {
     view.endEditing(true)
 }
    
    @IBAction func buttonPickClicked(_ sender: UIButton) {

        present(imagePickerController, animated: true, completion: nil)
    }
    
    @IBAction func addNewMemmoryButtonClicked(_ sender: Any) {
        let randomId = NSUUID().uuidString.lowercased()
    
        Task {
            do{
               let repo =  try await networking.uploadImage(imageData: selectedImage!.jpegData(compressionQuality: 0.8)!, fileName: randomId+"/memory")
                let memo = MemoryModel(description: enterDescriptionTF.text ?? "", location: myJurneyTf.text ?? "", id: randomId, image:repo.fileId, createdAtUtc: getCurrentDateAsString())
                onCreateMemory(with: memo)
            } catch {
                print("Error uploading image: \(error)")
            }
        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let selectedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
        
            
            self.selectedImage = selectedImage
            self.photoButton.setImage(selectedImage, for: .normal)
            
        }
        dismiss(animated: true, completion: nil)
        
    }
    
    private func onCreateMemory(with memo:MemoryModel) {
        Task {
            do{
                try await networking.createMemory(memo)
                self.dismiss(animated: true, completion: nil)
            } catch {
                print("Error creating memory")
            }
        }
    }
    
   private func getCurrentDateAsString() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        return dateFormatter.string(from: Date())
    }


    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        presentingViewController?.viewWillAppear(true)
    }
}

