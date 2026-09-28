//
//  LanguageConstants.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 24.4.23..
//

import Foundation
import CoreLocation
import UIKit

class Constants {
    static let constants = Constants()
    static let CACHE_KEY = "CachedData"
    static let token = "pk.eyJ1IjoibWVldHNlcmJpYSIsImEiOiJjbGY4NHNqb3UxbzJsM3pudGV4eGxrdmw2In0.U7yh9XHMImXSU3CxkLRbDg"
    static let  DEFAULT_IMAGE = "images/locations/holder_image/image.png"
    static let defaultColor = UIColor(red: 21.0 / 255.0, green: 56.0 / 255.0, blue: 160.0 / 255.0, alpha:1.0)
    static let greenColor = UIColor(red: 75.0 / 255.0, green: 174.0 / 255.0, blue: 79.0 / 255.0, alpha:1.0)
    /// New brand blue (#4E85EB). UIKit twin of `AuthTheme.brandBlue`; matches the
    /// Android app's @color/lightBlue.
    static let brandBlue = UIColor(red: 78.0 / 255.0, green: 133.0 / 255.0, blue: 235.0 / 255.0, alpha: 1.0)
    static let MAP_STYLE = "mapbox://styles/meetserbia/clx2zlxb3005m01qqdv5j57zo"
     static let FAV_LOCATION_ARRAY_KEY = "savedStringsArray"

    //Language
    let userDefLangugaeKey = UserDefaults.standard.string(forKey: "Language")
    let memoriesTabArray = ["УСПОМЕНЕ СА ПОСЕЋЕНИХ ЛОКАЦИЈА", "USPOMENE SA POSEĆENIH LOKACIJA", "MEMORIES FROM VISITED LOCATIONS"]
    let roomsArray = ["СМЕШТАЈ  И РЕЗЕРВАЦИЈЕ","SMEŠTAJ  I REZERVACIJE","ROOMS AND SERVICES"]
    let savedRoutesArray = ["САЧУВАНЕ РУТЕ","SAČUVANE RUTE","SAVED ROUTES"]
    let savedLocationsArray = ["САЧУВАНЕ ЛОКАЦИЈЕ","SAČUVANE LOKACIJE","SAVED LOCATIONS"]
    let postsArray = ["ОБЈАВЕ","OBJAVE","POSTS"]
    let membershipArray = ["ЧЛАНАРИНА И ПЛАЋАЊА","ČLANARINA I PLAĆANJA","MEMBERSHIP AND PAYMENT"]
    let enterEmailArray = ["Овде унесите своју електронску адресу","Ovde uniste svoju elektronsku adresu","Enter Your Email here"]
    let logoutArray = ["Управљање \n налогом", "Upravljanje \n nalogom", "Account \n control"]
    let buttonTitlesArray = [" Управљање налогом", " Upravljanje nalogom", " Account control"]
    let descriptionPassResetArray = ["Унесите вашy електронску адресу, затим пратите даље кораке на вашој апликацији за електронске поруке","Unesite vašu elektronsku adresu, zatim pratite dalje korake na vašoj aplikaciji za elektronske poruke","Enter your e-mail address,than follow further steps on your e-mail app"]
    let changePassArray = ["Промените лозинку","Promenite lozinku","Change password"]
    let errMSGArray = ["Грешка при слању електронске поруке за обнову","Greška pri slanju elektronske poruke za obnovu","Failed to send password reset email"]
    let succMSGArray = ["Послата порука за обнову лозинке","Poslata poruka za obnovu lozinke","Password reset email sent"]
    let emptyMSGArray = ["Упишите своју електронску адресу","Upišite svoju elektronsku adresu","Enter your email address"]
    let loginStringConstant = [""]
    let registerStringConstant = [""]
    let nextButtonConstant = [""]
    let tolerance = 0.0007
    static let SPONSORED_LOCATIONS = ["vrnjacka banja","ruma"]
    
    //BoundingBox
    static let serbiaSouthWest = CLLocationCoordinate2D(latitude: 42.245826, longitude: 18.829444)
    static let serbiaNorthEast = CLLocationCoordinate2D(latitude: 46.193056, longitude: 23.013334)
    
    let userDefLoginKey = UserDefaults.standard.bool(forKey: "logedIn")
    let MAIN_CATEGORIES = ["priroda","banje","gradovi","građevine","kultura","zanimljivosti","sport, rekreacija","turist-info centri","smeštaj","ugostiteljstvo","šoping","korisne informacije",]
    let MAIN_CATEGORIES_ENG = ["nature","spa","cities","buildings","culture","interesting","sport","tourist-info centers","accommodation","catering","shopping","useful information"]
    let MAIN_CATEGORIES_CIR = ["природа","бање","градови","грађевине","култура","занимљивости","спорт, рекреација","турист-инфо центри","смештај","угоститељство","шопинг","корисне информације"]
    

    func getTutorial() -> ([String],[String]) {
         if userDefLangugaeKey == "en"{
             return  (Constants.mainTutorialTitlesitlesEng,Constants.mainTutorialSubtitlesEng)
         } else if userDefLangugaeKey == "sr-Latn" {
             return (Constants.mainTutorialTitlesitlesLat,Constants.mainTutorialSubtitlesLat)
         } else {
             return (Constants.mainTutorialTitlesitles,Constants.mainTutorialSubtitles)
         }
    }
    static let mainTutorialTitlesitlesEng = ["Quick actions","Profile page","Search","Adapted to people with disabilities"]
    static let mainTutorialSubtitlesEng = ["Here you can switch from main page to map or profile page.","Here you can switch language, save locations, memories and routes","Here you can search for specific thing you need.","Adapted to people \n with disabilities"]
    
    static let mainTutorialSubtitlesLat = ["Ovde možete preći sa glavne strane na mapu ili profilnu stranu","Ovde možete menjati jezik,sačuvati lokacije,memorija i puteve","Ovde možete obaviti pretragu specifičnih stvari koje su vam potrebne","Ovaj mod vam može olakšati putovanja"]
    static let mainTutorialTitlesitlesLat = ["Brze akcije","Profilna strana","Pretraga","Prilagođeno ljudima \n sa posebnim potrebama"]
    
    static let mainTutorialSubtitles = ["Овде можете прећи са главне стране на мапу или профилну страну","Овде можете мењати језик,сачувати локације,меморија и путеве","Овде можете обавити претрагу специфичних ствари које су вам потребне","Овај мод вам може олакшати путовања"]
    static let mainTutorialTitlesitles = ["Брзе aкције","Профилна cтрана","Претрага","Прилагођено људима \n са посебним потребама"]

    func getMapLanguage() -> String{
        if userDefLangugaeKey == "en"{
         return  "en"
        } else if userDefLangugaeKey == "lat" {
            return "sr-latn"
        } else {
            return "sr"
        }
    }
    let threeAlerts = ["Одјави се!","Избриши налог","Одустани","Изаберите опцију:","Управљање налогом"]
    let threeAlertsEn = ["Logout!","Delete account","Cancel","Choose Option:","Account control"]
    let threeAlertsLat = ["Odjavi se!","Izbriši nalog","Odustani","Izaberite opciju:","Upravljanje nalogom"]
    func get3AlertButtons() -> [String]{
        if UserDefaultsManager.language == "en"{
            return  threeAlertsEn
        } else if UserDefaultsManager.language == "sr-Latn" {
            return threeAlertsLat
        } else {
            return threeAlerts
        }
    }
    let twoAlerts = ["Да ли сте сигурни да желите да обришете своји налог?","Одустани"]
    let twpAlertsEn = ["Are you sure you want do delete you account?","Cancel"]
    let twoAlertsLat = ["Da li ste sigurni da želite da obrišete svoji nalog?","Odustani"]

    func get2AlertButtons() -> [String]{
        if UserDefaultsManager.language == "en"{
         return  twpAlertsEn
        } else if UserDefaultsManager.language == "sr-Latn" {
            return twoAlertsLat
        } else {
            return twoAlerts
        }
    }
    //Sponsor Pins
    
    static let VRNJACKA_BANJA  = "Vrnjačka Banja "
    static let RUMA = "Ruma"
    static let TRIGLAV = "Triglav"
    
    static let BASE_URL = "http://ec2-35-159-39-38.eu-central-1.compute.amazonaws.com"
}
