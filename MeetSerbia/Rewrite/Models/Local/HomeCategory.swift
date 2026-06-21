//
//  HomeCategory.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 3. 4. 2026..
//

import Foundation

struct HomeCategory: Identifiable, Hashable {
    let id: String
    let iconName: String?
    let titleEng: String
    let titleLat: String
    let titleCir: String

    var title: String {
        localized(titleEng, titleLat, titleCir)
    }
}

enum HomeCategoryDataSource {
    static let all = HomeCategory(
        id: "all",
        iconName: nil,
        titleEng: "All",
        titleLat: "Sve kategorije",
        titleCir: "Све категорије"
    )

    static let main: [HomeCategory] = [
        HomeCategory(
            id: "nature",
            iconName: "ic_nature",
            titleEng: "Nature",
            titleLat: "Priroda",
            titleCir: "Природа"
        ),
        HomeCategory(
            id: "spa",
            iconName: "ic_spa",
            titleEng: "Spa",
            titleLat: "Banje",
            titleCir: "Бање"
        ),
        HomeCategory(
            id: "cities",
            iconName: "ic_city",
            titleEng: "Cities",
            titleLat: "Gradovi",
            titleCir: "Градови"
        ),
        HomeCategory(
            id: "buildings",
            iconName: "ic_building",
            titleEng: "Buildings",
            titleLat: "Građevine",
            titleCir: "Грађевине"
        ),
        HomeCategory(
            id: "culture",
            iconName: "ic_culture",
            titleEng: "Culture",
            titleLat: "Kultura",
            titleCir: "Култура"
        ),
        HomeCategory(
            id: "interesting",
            iconName: "ic_interesting",
            titleEng: "Interesting facts",
            titleLat: "Zanimljivosti",
            titleCir: "Занимљивости"
        ),
        HomeCategory(
            id: "sport",
            iconName: "ic_sport",
            titleEng: "Sport",
            titleLat: "Sport, Rekreacija",
            titleCir: "Спорт, Рекреација"
        ),
        HomeCategory(
            id: "tourist-info-centers",
            iconName: "ic_tourism",
            titleEng: "Tourist-info centers",
            titleLat: "Turist-info centri",
            titleCir: "Турист-инфо центри"
        ),
        HomeCategory(
            id: "accommodation",
            iconName: "ic_stay",
            titleEng: "Accommodation",
            titleLat: "Smeštaj",
            titleCir: "Смештај"
        ),
        HomeCategory(
            id: "catering",
            iconName: "ic_catering",
            titleEng: "Catering",
            titleLat: "Ugostiteljstvo",
            titleCir: "Угоститељство"
        ),
        HomeCategory(
            id: "shopping",
            iconName: "ic_shopping",
            titleEng: "Shopping",
            titleLat: "Šoping",
            titleCir: "Шопинг"
        ),
        HomeCategory(
            id: "useful-information",
            iconName: "ic_info",
            titleEng: "Useful information",
            titleLat: "Korisne informacije",
            titleCir: "Корисне информације"
        )
    ]

    static let allCategories: [HomeCategory] = [all] + main
}
