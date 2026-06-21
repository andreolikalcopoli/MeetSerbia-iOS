//
//  Utils.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 6.4.24..
//

import Foundation
import UIKit
import MapboxDirections
import MapboxNavigationCore


class Utils {
    func getDisplayName(location:Locality) -> String{
        switch UserDefaultsManager.language {
        case "sr-RS":
            return location.nameCir
        case "en":
            return location.nameEng
        case "sr-Latn":
            return location.nameLat
        default:
            return location.nameCir
        }
    }

    func getAuthorDesctiption() -> String {
        switch UserDefaultsManager.language {
        case "sr-RS":
            return "Oснивач је Мисије, сада Задужбине Манастира Хиландара у Београду, којом је руководио три године. Такође је оснивач Издавачке куће „Принцип Прес“ и престижног магазина Србија – Национална ревија.\n \nПриређивач је капиталних монографија на више светских језика: Туристичка библија Србије, Србија – од злата јабука, Бој изнад векова – стогодишњица Кумановске битке, Србија – друмовима, пругама, рекама и др.\n \n Руководилац је више пројеката из области културе, међу којима су значајнији „Србија на међународним сајмовима књига – Лајпциг, Пекинг, Москва, Франкфурт 2019“ као и подухват дигитализације културног наслеђа и савременог стваралаштва „Србија национална ревија — пут у дигитализовани свет културне баштине Србије“"
        case "en":
            return """
Princip Pres has been dedicated to preserving cultural heritage and promoting the Republic of Serbia for over two decades. Our team is committed to presenting the beauty and values of our country through various media, aiming to raise awareness of Serbian cultural and historical heritage and tourism potential, as well as to redesign the country's image abroad.

Our publishing activities span a wide range of content, from brochures and tourist guides to luxury monographs in eight world languages. In addition to the TV show "The Golden Apple" (RTS 1) and the luxury magazine "Serbia National Review."
"""
        case "sr-Latn":
            return "Princip Pres već više od dve decenije radi na očuvanju kulturne baštine i promociji Republike Srbije. Naš tim se bavi predstavljanjem lepota i vrednosti naše zemlje kroz različite medije, u cilju povećanja svesti o srpskom kulturno-istorijskom nasleđu i turističkim potencijalima, ali i redizajniranju imidža zemlje u inostranstvu.\n\nIzdavačka delatnost naše kuće razgranala je široku lepezu sadržaja od brošura, turističkih vodiča do ultra luksuznih monografija na osam svetskih jezika. Uz emisiju “Od zlata jabuka” (RTS 1) i luksuzni časopis Srbija nacionalna revija."
        default:
            return "Oснивач је Мисије, сада Задужбине Манастира Хиландара у Београду, којом је руководио три године. Такође је оснивач Издавачке куће „Принцип Прес“ и престижног магазина Србија – Национална ревија.\n \nПриређивач је капиталних монографија на више светских језика: Туристичка библија Србије, Србија – од злата јабука, Бој изнад векова – стогодишњица Кумановске битке, Србија – друмовима, пругама, рекама и др.\n \n Руководилац је више пројеката из области културе, међу којима су значајнији „Србија на међународним сајмовима књига – Лајпциг, Пекинг, Москва, Франкфурт 2019“ као и подухват дигитализације културног наслеђа и савременог стваралаштва „Србија национална ревија — пут у дигитализовани свет културне баштине Србије“"
        }
    }
    
    func getAbout() -> String {
        switch UserDefaultsManager.language {
        case "sr-RS":
            return """
Принцип Прес већ више од две деценије ради на очувању културне баштине и промоцији Републике Србије. Наш тим се бави представљањем лепота и вредности наше земље кроз различите медије, у циљу повећања свести о српском културно-историјском наслеђу и туристичким потенцијалима али и редизајнирању имиџа земље у иностранству. Издавачка делатност наше куће разгранала је широку лепезу садржаја од брошура, туристичких водича до ултра луксузних монографија на осам светских језика, уз емисију „Од злата јабука“ (РТС 1) и луксузни часопис „Србија национална ревија“.
"""
        case "en":
            return  """
Princip Pres has been dedicated to preserving cultural heritage and promoting the Republic of Serbia for over two decades. Our team is committed to presenting the beauty and values of our country through various media, aiming to raise awareness of Serbian cultural and historical heritage and tourism potential, as well as to redesign the country's image abroad. Our publishing activities span a wide range of content, from brochures and tourist guides to luxury monographs in eight world languages in addition to the TV show "The Golden Apple" (RTS 1) and the luxury magazine "Serbia National Review".
"""
        case "sr-Latn":
            return """
Princip Pres već više od dve decenije radi na očuvanju kulturne baštine i promociji Republike Srbije. Naš tim se bavi predstavljanjem lepota i vrednosti naše zemlje kroz različite medije, u cilju povećanja svesti o srpskom kulturno-istorijskom nasleđu i turističkim potencijalima ali i redizajniranju imidža zemlje u inostranstvu. Izdavačka delatnost naše kuće razgranala je široku lepezu sadržaja od brošura, turističkih vodiča do ultra luksuznih monografija na osam svetskih jezika, uz emisiju „Od zlata jabuka“ (RTS 1) i luksuzni časopis „Srbija nacionalna revija“.
"""
        default:
            return """
Принцип Прес већ више од две деценије ради на очувању културне баштине и промоцији Републике Србије. Наш тим се бави представљањем лепота и вредности наше земље кроз различите медије, у циљу повећања свести о српском културно-историјском наслеђу и туристичким потенцијалима али и редизајнирању имиџа земље у иностранству. Издавачка делатност наше куће разгранала је широку лепезу садржаја од брошура, туристичких водича до ултра луксузних монографија на осам светских језика, уз емисију „Од злата јабука“ (РТС 1) и луксузни часопис „Србија национална ревија“.
"""
        }
    }
    func getPinForCategory(category: String) -> String {
        switch category.lowercased() {
        case "priroda":
            return "nature_pin"
        case "banje":
            return "spa_pin"
        case "gradovi":
            return "city_pin"
        case "građevine":
            return "buildings_pin"
        case "kultura":
            return "culture_pin"
        case "zanimljivosti":
            return "interesting_pin"
        case "sport, rekreacija":
            return "sports_pin"
        case "turist-info centri":
            return "info_pin"
        case "smeštaj":
            return "accomodation_pin"
        case "ugostiteljstvo":
            return "catering_pin"
        case "šoping":
            return "shopping_pin"
        case "korisne informacije":
            return "usefull_pin"
            
            
        default:
            return "pin"
        }
    }
    
    func transformSavedLocationsToLocalities(_ savedLocations: [SavedLocation]?) -> [Locality] {
        guard let savedLocations = savedLocations, !savedLocations.isEmpty else {
            return []
        }

        return savedLocations.map { savedLocation in
            Locality(
                id: savedLocation.id,
                nameLat: savedLocation.nameLat,
                nameCir: savedLocation.nameCir,
                nameEng: savedLocation.nameEng,
                descriptionCir: savedLocation.descriptionCir,
                descriptionEng: savedLocation.descriptionEng,
                descriptionLat: savedLocation.descriptionLat,
                category: savedLocation.categories.map { $0.id },
                images: savedLocation.images.isEmpty ? [""] : savedLocation.images,
                video: savedLocation.video,
                lat: savedLocation.lat,
                lon: savedLocation.lon,
                subcat: savedLocation.subcategories,
                primaryCategory: savedLocation.mainCategory.id,
                isAccessible: savedLocation.isAccessible,
                priority: 0 // Default priority, adjust as needed
            )
        }
    }
}
