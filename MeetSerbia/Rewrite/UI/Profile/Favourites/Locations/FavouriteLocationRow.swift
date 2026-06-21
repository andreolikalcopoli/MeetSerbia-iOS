//
//  FavouriteLocationRow.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 8. 6. 2026..
//

import SwiftUI

struct FavouriteLocationRow: View {
    
    let location: Locality
    let title: String
    
    private var imageURL: URL? {
        guard let path = location.images.first,
              !path.isEmpty,
              let encodedPath = path.codeImagePath()
        else {
            return nil
        }

        return URL(string: Constants.BASE_URL + "/files/" + encodedPath)
    }
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: imageURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                    
                case .failure:
                    Image("noimg")
                        .resizable()
                        .scaledToFill()
                    
                case .empty:
                    Color.gray.opacity(0.15)
                    
                @unknown default:
                    Color.gray.opacity(0.15)
                }
            }
            .frame(height: 180)
            .clipped()
            
            LinearGradient(
                colors: [
                    Color.black.opacity(0.65),
                    Color.black.opacity(0.05)
                ],
                startPoint: .bottom,
                endPoint: .top
            )
            
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(16)
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
