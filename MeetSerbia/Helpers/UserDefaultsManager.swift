//
//  UserDefaultsManager.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 6.4.24..
//

import Foundation
class UserDefaultsManager {
    static let userDef = UserDefaults.standard
    static var userID : String {
        get {
            return userDef.string(forKey: "uid") ?? ""
        }
        set {
            userDef.set(newValue, forKey: "uid")
        }
    }
    static var language : String {
        get {
            return userDef.string(forKey: "Language") ?? ""
        }
        set {
            userDef.set(newValue, forKey: "Language")
        }
    }
    static var logedIn : Bool {
        get {
            return userDef.bool(forKey: "logedIn")
        }
        set {
            userDef.set(newValue, forKey: "logedIn")
        }
    }
    static var entryCounter : Int {
        get {
            return userDef.integer(forKey: "counter")
        }
        set {
            userDef.set(newValue, forKey: "counter")
        }
    }
    static var profileTutorialDone : Bool {
        get {
            return userDef.bool(forKey: "profileTutorial")
        }
        set {
            userDef.set(newValue, forKey: "profileTutorial")
        }
    }
    static var mainTutorialDone : Bool {
        get {
            return userDef.bool(forKey: "mainTutorial")
        }
        set {
            userDef.set(newValue, forKey: "mainTutorial")
        }
    }
    static var token : String {
        get {
            return userDef.string(forKey: "Token") ?? ""
        }
        set {
            userDef.set(newValue, forKey: "Token")
        }
    }
    
    static func getDocumentsDirectory() -> URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    static func saveDataToFile(data: Data, fileName: String) {
        let fileURL = getDocumentsDirectory().appendingPathComponent(fileName)
        do {
            try data.write(to: fileURL)
            print("Data saved to file \(fileName).")
        } catch {
            print("Error saving data to file \(fileName): \(error)")
        }
    }
    
    static func loadDataFromFile(fileName: String) -> Data? {
        let fileURL = getDocumentsDirectory().appendingPathComponent(fileName)
        do {
            let data = try Data(contentsOf: fileURL)
            return data
        } catch {
            print("Error loading data from file \(fileName): \(error)")
            return nil
        }
    }
    
    static func deleteFile(fileName: String) {
        let fileURL = getDocumentsDirectory().appendingPathComponent(fileName)
        do {
            try FileManager.default.removeItem(at: fileURL)
            print("File \(fileName) deleted.")
        } catch {
            print("Error deleting file \(fileName): \(error)")
        }
    }
    
    static func getBackendLanguage() -> String{
        switch UserDefaultsManager.language {
        case "sr-RS":
            return "cir"
        case "en":
            return "eng"
        case "sr-Latn":
            return "lat"
        default:
            return "lat"
        }
    }
    
    static func hasCachedLocations() -> Bool {
        var hasLocations = false

        getCachedLocations { locations in
            hasLocations = !(locations?.isEmpty ?? true)
        }

        return hasLocations
    }
    
    static func getCachedLocations(completion: @escaping ([Locality]?) -> Void) {
        if let data = loadDataFromFile(fileName: "CachedLocations.dat") {
            do {
                let locations = try JSONDecoder().decode([Locality].self, from: data)
                completion(locations)
            } catch {
                print("Error decoding locations: \(error)")
                completion(nil)
            }
        } else {
            completion(nil)
        }
    }
    
    static func setCachedLocations(_ locations: [Locality]) {
        do {
            deleteFile(fileName: "CachedLocations.dat")
            let data = try JSONEncoder().encode(locations)
            saveDataToFile(data: data, fileName: "CachedLocations.dat")
        } catch {
            print("Error encoding locations: \(error)")
        }
    }
    
    // Function to get cached tolls
    static func getCachedTolls(completion: @escaping ([Toll]?) -> Void) {
        if let data = loadDataFromFile(fileName: "CachedTolls.dat") {
            do {
                let tolls = try JSONDecoder().decode([Toll].self, from: data)
                completion(tolls)
            } catch {
                print("Error decoding tolls: \(error)")
                completion(nil)
            }
        } else {
            completion(nil)
        }
    }
    
    // Function to set cached tolls
    static func setCachedTolls(_ tolls: [Toll]) {
        do {
            let data = try JSONEncoder().encode(tolls)
            saveDataToFile(data: data, fileName: "CachedTolls.dat")
        } catch {
            print("Error encoding tolls: \(error)")
        }
    }
    
    static func setAppLanguage(_ languageCode: String) {
        // Save the language code to UserDefaults, instead of modifying AppleLanguages
        UserDefaults.standard.set(languageCode, forKey: "appLanguage")
        UserDefaults.standard.set([languageCode], forKey: "AppleLanguages")
        
        UserDefaults.standard.synchronize()
        print("Language set to: \(languageCode)")
        // Post a notification to update the UI whenever the language changes
        NotificationCenter.default.post(name: NSNotification.Name("LanguageChanged"), object: nil)
    }
    
    
    static func saveArray(_ array: [String]) {
        UserDefaults.standard.set(array, forKey: Constants.FAV_LOCATION_ARRAY_KEY)
    }
    
    static func getArray() -> [String] {
        return UserDefaults.standard.stringArray(forKey:Constants.FAV_LOCATION_ARRAY_KEY) ?? []
    }
    
    static func addElement(_ element: String) {
        var array = getArray()
        if !array.contains(element) {  // Avoid duplicates
            array.append(element)
            saveArray(array)
        }
    }
    
    static func removeElement(_ element: String) {
        var array = getArray()
        if let index = array.firstIndex(of: element) {
            array.remove(at: index)
            saveArray(array)
        }
    }
}
