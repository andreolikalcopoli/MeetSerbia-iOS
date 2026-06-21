//
//  FavouriteRoutesView.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 8. 6. 2026..
//

import SwiftUI

struct FavouriteRoutesScreen: View {
    
    @Environment(\.dismiss) private var dismiss
    @StateObject var viewModel: FavouriteRoutesViewModel
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                topBar
                
                if viewModel.routes.isEmpty {
                    emptyState
                } else {
                    routeList
                }
            }
        }
        .alert(
            viewModel.toastMessage ?? "",
            isPresented: Binding(
                get: { viewModel.toastMessage != nil },
                set: { if !$0 { viewModel.toastMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {
                viewModel.toastMessage = nil
            }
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
            
            Text(LocalizationManager.shared.localizeString(localizableString: "routes_saved"))
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 12)
    }
    
    private var routeList: some View {
        List {
            ForEach(viewModel.routes, id: \.id) { route in
                Button {
                    viewModel.openRoute(route)
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "map")
                            .foregroundColor(.blue)
                            .frame(width: 44, height: 44)
                            .background(Color.blue.opacity(0.1))
                            .clipShape(Circle())
                        
                        Text(route.name)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 10)
                }
                .swipeActions {
                    Button(role: .destructive) {
                        Task {
                            await viewModel.deleteRoute(route)
                        }
                    } label: {
                        Text(LocalizationManager.shared.localizeString(localizableString: "deleteText"))
                    }
                }
            }
        }
        .listStyle(.plain)
    }
    
    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            
            Image(systemName: "map")
                .font(.system(size: 44))
                .foregroundColor(.gray)
            
            Text(LocalizationManager.shared.localizeString(localizableString: "routes_saved"))
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.black)
            
            Spacer()
        }
    }
}
