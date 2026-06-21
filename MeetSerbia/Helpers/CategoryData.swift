//
//  Data.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 24.3.23..
//

import Foundation

class CategoryData {
    var items = [
        DataModel(
            category: "Природа",
            categoryEng: "Nature",
            categoryLat: "Priroda",
            subcategory: [
                " Аде",
                " Водопади",
                " Заштићена подручја",
                " Излетишта и видиковци",
                " Језера",
                " Клисуре",
                " Пећине",
                " Планине",
                " Реке",
                " Извори"
            ],
            subcategotyLat: [
                "Ade",
                "Vodopadi",
                "Zaštićena područja",
                "Izletišta i vidikovci",
                "Jezera",
                "Klisure",
                "Pećine",
                "Planine",
                "Reke",
                "Izvori"
            ],
            subcategoryEng: [
                "Ade",
                "Waterfalls",
                "Protected areas",
                "Excursions and viewpoints",
                "Lakes",
                "Gorges",
                "Caves",
                "Mountains",
                "Rivers",
                "Wellsprings"
            ],
            expanded: false,
            categoryImageData: "nature",
            imageData: [
//                "nature",
                "nature1",
                "nature2",
                "nature3",
                "nature4",
                "nature5",
                "nature6",
                "nature7",
                "nature8",
                "nature9",
                "wellsprings"
            ]
        ),
        DataModel(
            category: "Бање",
            categoryEng: "Spa",
            categoryLat: "Banje",
            subcategory: [""],
            subcategotyLat: [""],
            subcategoryEng: [""],
            expanded :false,
            categoryImageData: "spa",
            imageData: [""]
        ),
        DataModel(
            category: "Градови",
            categoryEng: "Cities",
            categoryLat: "Gradovi",
            subcategory: [""],
            subcategotyLat: [""],
            subcategoryEng: [""],
            expanded :false,
            categoryImageData: "city",
            imageData: [""]
        ),
        DataModel(
            category: "Грађевине",
            categoryEng: "Structures",
            categoryLat: "Građevine",
            subcategory: [
                " Бране и хидроелектране",
                " Дворци и виле",
                " Мостови",
                " Народно градитељство",
                " Здања",
                " Спомен-куће",
                " Тврђаве",
                " Торњеви",
                " Храмови",
                " Чесме"
            ],
            subcategotyLat: [
                "Brane i hidroelektrane",
                "Dvorci i vile",
                "Mostovi",
                "Narodno graditeljstvo",
                "Zdanja",
                "Spomen-kuće",
                "Tvrđave",
                "Tornjevi",
                "Hramovi",
                "Česme"
            ],
            subcategoryEng: [
                "Dams and hydropower plants",
                "Castles and Villas",
                "Bridges",
                "National Construction",
                "Old Buildings",
                "Memorial House",
                "Fortresses",
                "Towers",
                "Temples",
                "Fountains"
            ],
            expanded :false,
            categoryImageData: "buildings",
            imageData: [
                "hydro",
                "castle","bridges","peoplebuild","palaces","monumenthouses","old buildings","tower","temple", "fountains"]
        ),
        DataModel(
            category: "Култура",
            categoryEng: "Culture",
            categoryLat: "Kultura",
            subcategory: [
                " Библиотеке",
                " Биоскопи",
                " Галерије",
                " Истраживачки центри",
                " Културни центри",
                " Музеји и збирке",
                " Позоришта",
                " Споменици",
                " Сусрети ",
                " Целине "
            ],
            subcategotyLat: [
                "Biblioteke",
                "Bioskopi",
                "Galerije",
                "Istraživački centri",
                "Kulturni centri",
                "Muzeji i zbirke",
                "Pozorišta",
                "Spomenici",
                "Susreti",
                "Celine"],
            subcategoryEng: [
                "Libraries",
                "Cinemas",
                "Galleries",
                "Research Centers",
                "Cultural Centers",
                "Museums and collections",
                "Theatres",
                "Monuments",
                "Encounters",
                "Entireties"],
            expanded :false,
            categoryImageData: "culture",
            imageData: [
                "libraries",
                "cinemas",
                "galleries",
                "research",
                "culturecentres",
                "museums",
                "theater",
                "monuments",
                "meetings",
                "entirety"]
        ),
        DataModel(
            category: "Занимљивости",
            categoryEng: "Interesting",
            categoryLat: "Zanimljivosti",
            subcategory: [
                " Аква-паркови",
                " Гондоле",
                " Зоо-вртови",
                " Манифестације",
                " Природњачки центри",
                " Регате и крстарења",
                " Скеле"
            ],
            subcategotyLat: [
                "Akva-parkovi",
                "Gondole",
                "Zoo-vrtovi",
                "Manifestacije",
                "Prirodnjački centri",
                "Regate i krstarenja",
                "Skele"],
            subcategoryEng: [
                "Aqua parks",
                "Gondola",
                "Zoos",
                "Manifestations",
                "Nature Centers",
                "Regattas and Cruises",
                "Scaffolding"],
            expanded :false,
            categoryImageData: "interesting",
            imageData: [
                "aqua",
                "gondolas",
                "zoos",
                "manifestations",
                "naturecenters",
                "regattas",
                "scaffold"]
        ),
        DataModel(
            category: "Спорт, Рекреација",
            categoryEng: "Sport",
            categoryLat: "Sport, Rekreacija",
            subcategory: [
                " Адреналински",
                " Базени",
                " Дворане",
                " Купалишта",
                " Ловишта",
                " Риболов",
                " Скијалишта",
                " Спортови на води",
                " Спортски центри",
                " Стадиони",
                " Стазе" ,
                " Хиподроми"
            ],
            subcategotyLat: [
                "Adrenalinski",
                "Bazeni",
                "Dvorane",
                "Kupališta",
                "Lovišta",
                "Ribolov",
                "Skijališta",
                "Sportovi na vodi",
                "Sportski centri",
                "Stadioni",
                "Staze" ,
                "Hipodromi"
            ],
            subcategoryEng: [
                "adrenaline",
                "Pools",
                "Halls",
                "Bathrooms",
                "Hunting",
                "Fishing",
                "Ski Resorts",
                "Water sports",
                "Sports Centers",
                "Stadiums",
                "Tracks",
                "hippodromes"
            ],
            expanded :false,
            categoryImageData: "sport",
            imageData: [
                "adrenalin",
                "pools",
                "halls",
                "baths",
                "huntinggrounds",
                "fishing",
                "skies",
                "watersports",
                "sportcenters",
                "stadiums",
                "tracks",
                "hipodromes"
            ]
        ),
        DataModel(
            category: "Турист-инфо центри",
            categoryEng: "Tourist-info centers",
            categoryLat: "Turist-info Centri",
            subcategory: [""],
            subcategotyLat: [""],
            subcategoryEng: [""],
            expanded :false,
            categoryImageData: "touristcenters",
            imageData: [""]
        ),
        DataModel(
            category: "Смештај",
            categoryEng: "Accommodation",
            categoryLat: "Smeštaj",
            subcategory: [
                " Домаћинства и етно-села",
                " Кампови",
                " Планинарски домови и одмаралишта",
                " Собе и апартмани",
                " Хостели",
                " Хотели"
            ],
            subcategotyLat: [
                "Domaćinstva i etno-sela",
                "Kampovi",
                "Planinarski domovi i odmarališta",
                "Sobe i apartmani",
                "Hosteli",
                "Hoteli"
            ],
            subcategoryEng: [
                "Households and ethno-villages",
                "Camps",
                "Mountain homes and resorts",
                "Rooms and apartments",
                "Hostels",
                "hotels"
            ],
            expanded :false,
            categoryImageData: "stay",
            imageData: [
                "etnovillage",
                "camps",
                "mountainhome",
                "rooms",
                "hostels",
                "hotels"
            ]
        ),
        DataModel(
            category: "Угоститељство",
            categoryEng: "Catering",
            categoryLat: "Ugostiteljstvo",
            subcategory: [
                " Барови, пабови, клубови",
                " Винарије",
                " Кафеи и посластичарнице",
                " Ресторани (Општи, национални, пицерије, кафане)",
                " Салаши и етно-куће"
            ],
            subcategotyLat: [
                "Barovi pabovi klubovi",
                "Vinarije",
                "Kafei i poslastičarnice",
                "Restorani (Opšti, nacionalni, picerije, kafane)",
                "Salaši i etno-kuće"
            ],
            subcategoryEng: [
                "Bars, pubs, clubs",
                "Wineries",
                "Cafes and pastry shops",
                "Restaurants (General, national, pizzerias, cafes)",
                "Farmhouses and ethno-houses"
            ],
            expanded :false,
            categoryImageData: "catering",
            imageData: [
                "bars",
                "wines",
                "caffes",
                "restaurants",
                "farms",
            ]
        ),
        DataModel(
            category: "Шопинг",
            categoryEng: "Shopping",
            categoryLat: "Šoping",
            subcategory: [
                " Пијаце",
                " Тржни центри",
                " Шопинг зоне"
            ],
            subcategotyLat: [
                "Pijace",
                "Tržni centri",
                "Šoping zone"
            ],
            subcategoryEng: [
                "Markets",
                "Shopping centers",
                "Shopping Zones"
            ],
            expanded :false,
            categoryImageData: "shopping",
            imageData: [
                "markets",
                "shoppingcenters",
                "shoppingzones"]
        ),
        DataModel(
            category: "Корисне информације",
            categoryEng: "Useful information",
            categoryLat: "Korisne Informacije",
            subcategory: [
                " Апотеке",
                " Банке",
                " Визни режим",
                " Гориво",
                " Здравље",
                " Мењачнице",
                "Мобилна телефонија",
                " Осигурање",
                " Паркинг",
                " Полиција",
                " Помоћ на путу",
                " Празници и нерадни дани",
                " Путовања",
                " Такси"
            ],
            subcategotyLat: [
                "Apoteke",
                "Banke",
                "Vizni režim",
                "Gorivo",
                "Zdravlje",
                "Menjačnice",
                "Mobilna telefonija",
                "Osiguranje",
                "Parking",
                "Policija",
                "Pomoć na putu",
                "Praznici i neradni dani",
                "Putovanja",
                "Taksi"
            ],
            subcategoryEng: [
                "Pharmacy",
                "Banks",
                "Visa Regime",
                "Fuel",
                "Health",
                "Exchanges",
                "Mobile telephony",
                "Insurance",
                "Parking lot",
                "Police",
                "Help on the way",
                "Holidays and non-working days",
                "Travels",
                "Taxi"
            ],
            expanded :false,
            categoryImageData: "usefulinfo",
            imageData: [
                "pharmacy",
                "banks",
                "regime",
                "fuel",
                "health",
                "exchange",
                "mobilemtss",
                "insurance",
                "parking",
                "police",
                "roadhelp",
                "holidays",
                "travel",
                "taxi"
            ]
        )
    ]
}

extension CategoryData {
    var homeCategories: [HomeCategory] {
        items.map {
            HomeCategory(
                id: $0.categoryEng.lowercased().replacingOccurrences(of: " ", with: "-"),
                iconName: $0.categoryImageData,
                titleEng: $0.categoryEng,
                titleLat: $0.categoryLat,
                titleCir: $0.category
            )
        }
    }
}
