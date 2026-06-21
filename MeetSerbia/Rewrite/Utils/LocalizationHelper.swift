//
//  LocalizationHelper.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 3. 4. 2026..
//

import Foundation

func localized(_ eng: String, _ lat: String, _ cir: String) -> String {
    switch UserDefaultsManager.language {
    case "en":
        return eng
    case "sr-Latn":
        return lat
    default:
        return cir
    }
}
