//
//  ChatHostingController.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 2. 2026..
//

import SwiftUI
import UIKit

class ChatHostingController: UIHostingController<ChatScreen> {
    
    required init?(coder: NSCoder) {
        super.init(coder: coder, rootView: ChatScreen())
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
}
