//
//  FavouriteLocationsScreen.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 8. 6. 2026..
//

import SwiftUI

struct FavouriteLocationsScreen: View {
    
    @Environment(\.dismiss) private var dismiss
    @StateObject var viewModel: FavouriteLocationsViewModel
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                topBar
                
                if viewModel.locations.isEmpty {
                    emptyState
                } else {
                    locationList
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .favouriteLocationsChanged)) { notification in
            guard let id = notification.object as? String else { return }
            viewModel.locations.removeAll { $0.id == id }
        }
    }
    
    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(width: 44, height: 44)
                    .background(Color.gray.opacity(0.12))
                    .clipShape(Circle())
            }
            
            Text(LocalizationManager.shared.localizeString(localizableString: "savedLocations"))
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)
            
            Spacer()
            
            Button {
                viewModel.openMap()
            } label: {
                Image(systemName: "map.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.blue)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 12)
    }
    
    private var locationList: some View {
        List {
            ForEach(viewModel.locations, id: \.id) { location in
                Button {
                    viewModel.openLocation(location)
                } label: {
                    FavouriteLocationRow(
                        location: location,
                        title: viewModel.localizedName(for: location)
                    )
                }
                .buttonStyle(.plain)
                .swipeActions {
                    Button(role: .destructive) {
                        Task {
                            await viewModel.deleteLocation(location)
                        }
                    } label: {
                        Text(LocalizationManager.shared.localizeString(localizableString: "deleteText"))
                    }
                }
                .listRowSeparator(.hidden)
                .listRowInsets(
                    EdgeInsets(
                        top: 7,
                        leading: 20,
                        bottom: 7,
                        trailing: 20
                    )
                )
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
    
    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            
            Image(systemName: "heart")
                .font(.system(size: 44))
                .foregroundColor(.gray)
            
            Text(LocalizationManager.shared.localizeString(localizableString: "savedLocations"))
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.black)
            
            Spacer()
        }
    }
}
