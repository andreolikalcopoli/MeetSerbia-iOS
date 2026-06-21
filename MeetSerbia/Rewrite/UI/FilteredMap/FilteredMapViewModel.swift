//
//  FilteredMapViewModel.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 5. 2026..
//

import Foundation

struct FilterOption: Identifiable, Equatable {
    let id: String
    let title: String
    let key: String
}

enum SubcategoryListItem: Identifiable {
    case header(String)
    case option(FilterOption)

    var id: String {
        switch self {
        case .header(let title):
            return "header-\(title)"
        case .option(let option):
            return "option-\(option.key)"
        }
    }
}

final class FilteredMapViewModel: ObservableObject {
    @Published var sourceLocalities: [Locality] = []
    @Published var searchQuery: String = ""

    @Published var selectedCategoryKeys: Set<String> = []
    @Published var selectedSubcategoryKeys: Set<String> = []

    private let initiallySelectedCategories: [String]
    private let isAccessibilityEnabled: Bool
    private let allCategories = CategoryData().items as [DataModel]

    init(
        selectedCategories: [String],
        isAccessibilityEnabled: Bool
    ) {
        self.initiallySelectedCategories = selectedCategories
        self.isAccessibilityEnabled = isAccessibilityEnabled
    }

    var filteredLocalities: [Locality] {
        var result = sourceLocalities

        let query = searchQuery
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        if !query.isEmpty {
            result = result.filter { locality in
                locality.nameLat.lowercased().contains(query)
                || locality.nameCir.lowercased().contains(query)
                || locality.nameEng.lowercased().contains(query)
            }
        }

        if !selectedCategoryKeys.isEmpty {
            let selectedKeys = selectedCategoryKeys.map { $0.lowercased() }

            result = result.filter { locality in
                selectedKeys.contains { selectedKey in
                    locality.category.contains {
                        $0.lowercased().contains(selectedKey)
                    }
                    ||
                    locality.subcat.contains {
                        $0.lowercased().contains(selectedKey)
                    }
                }
            }
        }

        if !selectedSubcategoryKeys.isEmpty {
            let selectedSubcategoryKeysLower = selectedSubcategoryKeys.map { $0.lowercased() }

            let categoriesWithSelectedSubcategories = selectedCategoryKeys.filter { categoryKey in
                subcategoryOptions(for: categoryKey).contains { subcategory in
                    selectedSubcategoryKeys.contains(subcategory.key)
                }
            }
            .map { $0.lowercased() }

            result = result.filter { locality in
                let belongsToCategoryWithSelectedSubcategories = categoriesWithSelectedSubcategories.contains { categoryKey in
                    locality.category.contains {
                        $0.lowercased().contains(categoryKey)
                    }
                    ||
                    locality.subcat.contains {
                        $0.lowercased().contains(categoryKey)
                    }
                }

                if !belongsToCategoryWithSelectedSubcategories {
                    return true
                }

                return selectedSubcategoryKeysLower.contains { subcategoryKey in
                    locality.subcat.contains {
                        $0.lowercased().contains(subcategoryKey)
                    }
                }
            }
        }

        return result
    }

    var categoryOptions: [FilterOption] {
        let allowedKeys = Set(initiallySelectedCategories.map { $0.lowercased() })

        return allCategories.compactMap { category in
            let key = category.categoryLat

            if !allowedKeys.isEmpty && !allowedKeys.contains(key.lowercased()) {
                return nil
            }

            return FilterOption(
                id: key,
                title: localizedCategoryTitle(category),
                key: key
            )
        }
    }

    var subcategoryOptions: [FilterOption] {
        selectedCategoryKeys
            .flatMap { categoryKey in
                subcategoryOptions(for: categoryKey)
            }
            .reduce(into: [FilterOption]()) { result, option in
                let alreadyExists = result.contains {
                    $0.key.lowercased() == option.key.lowercased()
                }

                if !alreadyExists {
                    result.append(option)
                }
            }
    }

    var groupedSubcategoryItems: [SubcategoryListItem] {
        selectedCategoryKeys.reduce(into: [SubcategoryListItem]()) { result, categoryKey in
            guard let category = categoryOptions.first(where: {
                $0.key.lowercased() == categoryKey.lowercased()
            }) else {
                return
            }

            let options = subcategoryOptions(for: categoryKey)

            if options.isEmpty {
                return
            }

            result.append(.header(category.title))
            result.append(contentsOf: options.map { option in
                .option(option)
            })
        }
    }

    var selectedCategoryTitleText: String {
        let selectedOptions = categoryOptions.filter {
            selectedCategoryKeys.contains($0.key)
        }

        switch selectedOptions.count {
        case 0:
            return LocalizationManager.shared.localizeString(localizableString: "category")
        case 1:
            return selectedOptions[0].title
        default:
            return "\(selectedOptions.count) " + LocalizationManager.shared.localizeString(localizableString: "multiCatSelected")
        }
    }

    var selectedSubcategoryTitleText: String {
        let selectedOptions = subcategoryOptions.filter {
            selectedSubcategoryKeys.contains($0.key)
        }

        switch selectedOptions.count {
        case 0:
            return LocalizationManager.shared.localizeString(localizableString: "subcategory")
        case 1:
            return selectedOptions[0].title
        default:
            return "\(selectedOptions.count) " + LocalizationManager.shared.localizeString(localizableString: "multiSubcatSelected")
        }
    }

    var shouldShowSubcategoryFilter: Bool {
        !selectedCategoryKeys.isEmpty && !subcategoryOptions.isEmpty
    }

    func load() {
        UserDefaultsManager.getCachedLocations { [weak self] _ in
            guard let self else { return }

            DispatchQueue.main.async {
                let storedLocalities = LocalManager.shared.allLocations

                self.sourceLocalities = self.initiallyFilteredLocalities(
                    from: storedLocalities
                )
            }
        }
    }

    func toggleCategory(_ option: FilterOption) {
        if selectedCategoryKeys.contains(option.key) {
            selectedCategoryKeys.remove(option.key)
        } else {
            selectedCategoryKeys.insert(option.key)
        }

        pruneSelectedSubcategories()
    }

    func clearCategory() {
        selectedCategoryKeys.removeAll()
        selectedSubcategoryKeys.removeAll()
    }

    func toggleSubcategory(_ option: FilterOption) {
        if selectedSubcategoryKeys.contains(option.key) {
            selectedSubcategoryKeys.remove(option.key)
        } else {
            selectedSubcategoryKeys.insert(option.key)
        }
    }

    func clearSubcategory() {
        selectedSubcategoryKeys.removeAll()
    }

    private func pruneSelectedSubcategories() {
        let availableSubcategoryKeys = Set(
            subcategoryOptions.map { $0.key }
        )

        selectedSubcategoryKeys = selectedSubcategoryKeys.filter {
            availableSubcategoryKeys.contains($0)
        }
    }

    private func subcategoryOptions(for categoryKey: String) -> [FilterOption] {
        guard let category = allCategories.first(where: {
            $0.categoryLat.lowercased() == categoryKey.lowercased()
        }) else {
            return []
        }

        let localizedTitles: [String]

        switch UserDefaultsManager.language {
        case "sr-Latn":
            localizedTitles = category.subcategoryLat
        case "en":
            localizedTitles = category.subcategoryEng
        default:
            localizedTitles = category.subcategory
        }

        return zip(localizedTitles, category.subcategoryLat)
            .filter { title, key in
                !title.isEmpty
                && !key.isEmpty
                && key.lowercased() != category.categoryLat.lowercased()
            }
            .map { title, key in
                FilterOption(
                    id: key,
                    title: title,
                    key: key
                )
            }
    }

    private func initiallyFilteredLocalities(from localities: [Locality]) -> [Locality] {
        var result = localities

        if !initiallySelectedCategories.isEmpty {
            result = result.filter { locality in
                initiallySelectedCategories.contains { selectedCategory in
                    locality.subcat.contains {
                        $0.lowercased().contains(selectedCategory.lowercased())
                    }
                    ||
                    locality.category.contains {
                        $0.lowercased().contains(selectedCategory.lowercased())
                    }
                }
            }
        }

        if isAccessibilityEnabled {
            result = result.filter { $0.isAccessible }
        }

        return result
    }

    private func localizedCategoryTitle(_ category: DataModel) -> String {
        switch UserDefaultsManager.language {
        case "sr-Latn":
            return category.categoryLat
        case "en":
            return category.categoryEng
        default:
            return category.category
        }
    }
}
