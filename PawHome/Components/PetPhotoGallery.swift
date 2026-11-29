//
//  PetPhotoGallery.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import UIKit

struct PetPhotoGallery: View {

    let report: PetReport

    @State private var selectedIndex = 0

    var body: some View {
        VStack(spacing: 12) {

            if report.photos.isEmpty {

                PetPhotoView(report: report)
                    .frame(height: 310)
                    .clipped()

            } else {

                TabView(selection: $selectedIndex) {

                    ForEach(report.photos.indices, id: \.self) { index in

                        photoView(
                            data: report.photos[index]
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(
                    .page(indexDisplayMode: .never)
                )
                .frame(height: 310)

                if report.photos.count > 1 {

                    HStack(spacing: 6) {

                        ForEach(
                            report.photos.indices,
                            id: \.self
                        ) { index in

                            Circle()
                                .fill(
                                    selectedIndex == index
                                    ? AppTheme.primary
                                    : Color.gray.opacity(0.3)
                                )
                                .frame(width: 7, height: 7)
                        }
                    }

                    Text(
                        "\(selectedIndex + 1) de \(report.photos.count) fotografías"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .onChange(of: report.photos.count) { _, _ in
            selectedIndex = 0
        }
    }

    private func photoView(data: Data) -> some View {

        GeometryReader { geometry in

            Group {

                if let image = UIImage(data: data) {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()

                } else {

                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(AppTheme.primary)
                }
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .background(AppTheme.cardBackground)
            .clipped()
        }
    }
}
