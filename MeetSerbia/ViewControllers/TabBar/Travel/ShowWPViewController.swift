//
//  ShowWPViewController.swift
//  mts Meet Serbia
//
//  Created by Nemanja ducic on 4.4.25..
//
import UIKit
protocol AddPointAndReroute: AnyObject {
    func point(waypoint:WaypointWithName)
}
class ShowWPViewController:UIViewController{
    var image = String()
    @IBOutlet weak var locaitonImage: UIImageView!
    var name = String()
    var lat:Double!
    var lon:Double!
    weak var delegate:AddPointAndReroute?
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var addButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        nameLabel.text = name
        addButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString:"getSaveText"), for: .normal)
        Task{
            do {
                NetworkService.shared.downloadImage(from: image, completion: { image,error in
                    if error != nil {
                        self.locaitonImage.image = UIImage(named: "noimg")!

                    } else {
                        self.locaitonImage.image = image

                    }
                }
                )
            } catch {
                self.locaitonImage.image = UIImage(named: "noimg")!

            }
        }
    }
    
    @IBAction func addButtonClick(_ sender: Any) {
        delegate?.point(waypoint: WaypointWithName(waypoint: CoordinateModel(lat: lat,lon: lon),name: name,image: image))
        dismiss(animated: true)
        
    }
}
