//
//  ProfileHostingController.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 2. 2026..
//

// ProfileHostingController.swift

import SwiftUI
import UIKit

class ProfileHostingController: UIHostingController<ProfileScreen> {
    
    required init?(coder: NSCoder) {
        super.init(coder: coder, rootView: ProfileScreen())
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
}
