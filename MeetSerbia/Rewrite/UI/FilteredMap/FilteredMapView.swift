//
//  FilteredMapView.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 5. 2026..
//

import SwiftUI
import MapboxCommon

struct FilteredMapView: View {
    @Environment(\.dismiss) private var dismiss

    @StateObject private var viewModel: FilteredMapViewModel

    @State private var isCategorySheetPresented = false
    @State private var isSubcategorySheetPresented = false

    let onSelectLocality: (Locality) -> Void

    init(
        selectedCategories: [String],
        isAccessibilityEnabled: Bool = false,
        onSelectLocality: @escaping (Locality) -> Void
    ) {
        _viewModel = StateObject(
            wrappedValue: FilteredMapViewModel(
                selectedCategories: selectedCategories,
                isAccessibilityEnabled: isAccessibilityEnabled
            )
        )

        self.onSelectLocality = onSelectLocality
    }

    var body: some View {
        ZStack(alignment: .top) {
            LocalitiesMapView(
                localities: viewModel.filteredLocalities,
                onSelectLocality: onSelectLocality
            )
            .ignoresSafeArea()

            overlay
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.load()
            localiseMap()
        }
        .sheet(isPresented: $isCategorySheetPresented) {
            categorySelectionSheet
        }
        .sheet(isPresented: $isSubcategorySheetPresented) {
            subcategorySelectionSheet
        }
    }

    private var overlay: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.black.opacity(0.45))
                        .clipShape(Circle())
                }

                searchField
            }

            categoryButton

            if viewModel.shouldShowSubcategoryFilter {
                subcategoryButton
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.gray)

            TextField(
                LocalizationManager.shared.localizeString(localizableString: "searchOnMap"),
                text: $viewModel.searchQuery
            )
            .font(.system(size: 16))
            .foregroundColor(.black)
            .autocorrectionDisabled(true)

            if !viewModel.searchQuery.isEmpty {
                Button {
                    viewModel.searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
    }

    private var categoryButton: some View {
        Button {
            isCategorySheetPresented = true
        } label: {
            dropdownLabel(
                title: viewModel.selectedCategoryTitleText
            )
        }
    }

    private var subcategoryButton: some View {
        Button {
            isSubcategorySheetPresented = true
        } label: {
            dropdownLabel(
                title: viewModel.selectedSubcategoryTitleText
            )
        }
    }

    private var categorySelectionSheet: some View {
        NavigationView {
            List {
                Button {
                    viewModel.clearCategory()
                } label: {
                    selectionRow(
                        title: LocalizationManager.shared.localizeString(localizableString: "allCategories"),
                        isSelected: viewModel.selectedCategoryKeys.isEmpty
                    )
                }

                ForEach(viewModel.categoryOptions) { option in
                    Button {
                        viewModel.toggleCategory(option)
                    } label: {
                        selectionRow(
                            title: option.title,
                            isSelected: viewModel.selectedCategoryKeys.contains(option.key)
                        )
                    }
                }
            }
            .navigationTitle(LocalizationManager.shared.localizeString(localizableString: "category"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button(LocalizationManager.shared.localizeString(localizableString: "done")) {
                    isCategorySheetPresented = false
                }
            )
        }
    }

    private var subcategorySelectionSheet: some View {
        NavigationView {
            List {
                Button {
                    viewModel.clearSubcategory()
                } label: {
                    selectionRow(
                        title: LocalizationManager.shared.localizeString(localizableString: "allCategories"),
                        isSelected: viewModel.selectedSubcategoryKeys.isEmpty
                    )
                }

                ForEach(viewModel.groupedSubcategoryItems) { item in
                    switch item {
                    case .header(let title):
                        Text(title)
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding(.top, 8)

                    case .option(let option):
                        Button {
                            viewModel.toggleSubcategory(option)
                        } label: {
                            selectionRow(
                                title: option.title,
                                isSelected: viewModel.selectedSubcategoryKeys.contains(option.key)
                            )
                        }
                    }
                }
            }
            .navigationTitle(LocalizationManager.shared.localizeString(localizableString: "subcategory"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button(LocalizationManager.shared.localizeString(localizableString: "done")) {
                    isSubcategorySheetPresented = false
                }
            )
        }
    }

    private func selectionRow(
        title: String,
        isSelected: Bool
    ) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.black)

            Spacer()

            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.blue)
            }
        }
        .contentShape(Rectangle())
    }

    private func dropdownLabel(title: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black)

            Spacer()

            Image(systemName: "chevron.down")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.black)
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .background(Color.white)
        .cornerRadius(6)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.gray.opacity(0.25), lineWidth: 1)
        )
    }

    private func localiseMap() {
        var settingServices: SettingsService {
            SettingsServiceFactory.getInstance(storageType: .persistent)
        }

        settingServices.set(
            key: MapboxCommonSettings.language,
            value: Constants().getMapLanguage()
        )
    }
}
