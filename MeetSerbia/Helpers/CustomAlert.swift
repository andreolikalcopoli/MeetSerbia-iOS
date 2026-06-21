//
//  CustomAlert.swift
//  mts Meet Serbia
//
//  Created by Nemanja Ducic on 23.9.24..
//

import UIKit



class CustomAlertView: UIView {
    
    var textField: UITextField!
    var onSave: ((String) -> Void)?
    var onCancel: (() -> Void)?
    var title = ""
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = UIColor.white
        layer.cornerRadius = 12
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.3
        layer.shadowOffset = CGSize(width: 0, height: 2)
        
        let titleLabel = UILabel()
        
        titleLabel.text = LocalizationManager.shared.localizeString(localizableString: "getSaveRouteAlert")
        titleLabel.textAlignment = .center
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        textField = UITextField()
        
        textField.placeholder = LocalizationManager.shared.localizeString(localizableString:"getSaveRouteAlert")
        textField.borderStyle = .roundedRect
        textField.translatesAutoresizingMaskIntoConstraints = false
        if title != "" {
            textField.text = title
        }
        
        // Create and style the Cancel button first
        let cancelButton = UIButton(type: .system)
        cancelButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString:"cancel"), for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelAction), for: .touchUpInside)
        styleButton(cancelButton, backgroundColor: .systemGray4)
        
        // Create and style the OK button
        let okButton = UIButton(type: .system)
        okButton.setCustomFont(title: "OK", for: .normal)
        okButton.addTarget(self, action: #selector(saveAction), for: .touchUpInside)
        styleButton(okButton, backgroundColor: Constants.defaultColor)
        
        // Create a horizontal stack view for buttons
        let buttonStackView = UIStackView(arrangedSubviews: [cancelButton, okButton])
        buttonStackView.axis = .horizontal
        buttonStackView.spacing = 10
        buttonStackView.distribution = .fillEqually
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        
        // Create a vertical stack view for the title, text field, and button stack
        let stackView = UIStackView(arrangedSubviews: [titleLabel, textField, buttonStackView])
        stackView.axis = .vertical
        stackView.spacing = 10
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(stackView)
        
        // Constraints
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 20),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -20)
        ])
    }
    
    private func styleButton(_ button: UIButton, backgroundColor: UIColor) {
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = 8
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        button.translatesAutoresizingMaskIntoConstraints = false
    }
    
    @objc private func saveAction() {
        guard let text = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            textField.layer.borderColor = UIColor.red.cgColor
            textField.layer.borderWidth = 1.0
            return
        }
        onSave?(text)
    }
    
    @objc private func cancelAction() {
        onCancel?()
    }
    func setText(_ text: String) {
          textField.text = text
      }
}

