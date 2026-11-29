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
    @State private var showFullscreen = false

    // MARK: - Images

    private var images: [UIImage] {

        let savedImages = report.photos.compactMap {
            UIImage(data: $0)
        }

        if !savedImages.isEmpty {
            return savedImages
        }

        let sampleAsset: String

        switch report.name.lowercased() {

        case "luna":
            sampleAsset = "sample_luna"

        case "milo":
            sampleAsset = "sample_milo"

        case "max":
            sampleAsset = "sample_max"

        default:
            sampleAsset = "sample_found_dog"
        }

        if !report.isOwnReport,
           let image = UIImage(named: sampleAsset) {

            return [image]
        }

        return []
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 12) {

            if images.isEmpty {

                placeholderSection

            } else {

                gallerySection

                if images.count > 1 {
                    pageIndicators
                }

                instructionsSection
            }
        }
        .fullScreenCover(isPresented: $showFullscreen) {

            FullscreenPhotoView(
                images: images,
                selectedIndex: selectedIndex
            )
        }
        .onChange(of: images.count) { _, newCount in

            selectedIndex = min(
                selectedIndex,
                max(newCount - 1, 0)
            )
        }
    }

    // MARK: - Gallery

    private var gallerySection: some View {

        TabView(selection: $selectedIndex) {

            ForEach(images.indices, id: \.self) { index in

                Image(uiImage: images[index])
                    .resizable()
                    .scaledToFit()
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
                    .background(AppTheme.cardBackground)
                    .contentShape(Rectangle())
                    .onTapGesture {

                        selectedIndex = index
                        showFullscreen = true
                    }
                    .tag(index)
                    .accessibilityLabel(
                        "Fotografía \(index + 1)"
                    )
                    .accessibilityAddTraits(.isButton)
            }
        }
        .tabViewStyle(
            .page(indexDisplayMode: .never)
        )
        .frame(height: 280)
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
        .overlay(alignment: .topTrailing) {

            fullscreenButton
                .padding(12)
        }
    }

    // MARK: - Fullscreen Button

    private var fullscreenButton: some View {

        Button {

            showFullscreen = true

        } label: {

            Image(
                systemName: "arrow.up.left.and.arrow.down.right"
            )
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: 38, height: 38)
            .background(Color.black.opacity(0.55))
            .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ampliar fotografía")
    }

    // MARK: - Page Indicators

    private var pageIndicators: some View {

        HStack(spacing: 6) {

            ForEach(images.indices, id: \.self) { index in

                Capsule()
                    .fill(
                        selectedIndex == index
                            ? AppTheme.primary
                            : AppTheme.primary.opacity(0.20)
                    )
                    .frame(
                        width: selectedIndex == index ? 20 : 7,
                        height: 7
                    )
            }
        }
        .animation(
            .easeInOut(duration: 0.2),
            value: selectedIndex
        )
    }

    // MARK: - Instructions

    private var instructionsSection: some View {

        Label(
            "Toca la fotografía para ampliarla",
            systemImage: "hand.tap"
        )
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    // MARK: - Placeholder

    private var placeholderSection: some View {

        VStack(spacing: 12) {

            Image(systemName: "pawprint.fill")
                .font(.system(size: 55))
                .foregroundStyle(
                    AppTheme.primary.opacity(0.5)
                )

            Text("Sin fotografías")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 280)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }
}
