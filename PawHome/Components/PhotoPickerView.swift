//
//  PhotoPickerView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import PhotosUI
import UIKit

struct PhotoPickerView: View {

    @Binding var photos: [Data]

    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let maxPhotos = 5

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            if !photos.isEmpty {
                photoGallery
            }

            if photos.count < maxPhotos {

                PhotosPicker(
                    selection: $selectedItems,
                    maxSelectionCount: maxPhotos - photos.count,
                    matching: .images
                ) {
                    addPhotoButton
                }
                .disabled(isLoading)
            }

            if isLoading {
                ProgressView("Cargando fotografías...")
                    .font(.caption)
            }

            Text("\(photos.count) de \(maxPhotos) fotografías")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .onChange(of: selectedItems) { _, newItems in
            guard !newItems.isEmpty else { return }

            Task {
                await loadPhotos(from: newItems)
            }
        }
        .alert(
            "Error al cargar fotografías",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )
        ) {
            Button("Aceptar", role: .cancel) {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    // MARK: - Gallery

    private var photoGallery: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {

                ForEach(photos.indices, id: \.self) { index in

                    if let image = UIImage(data: photos[index]) {

                        ZStack(alignment: .topTrailing) {

                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 110, height: 110)
                                .clipped()
                                .clipShape(
                                    RoundedRectangle(
                                        cornerRadius: 14
                                    )
                                )

                            Button {
                                photos.remove(at: index)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.white)
                                    .background(
                                        Color.black.opacity(0.4)
                                    )
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Eliminar fotografía")
                            .disabled(isLoading)
                            .padding(6)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Add Photo Button

    private var addPhotoButton: some View {
        VStack(spacing: 10) {

            Image(systemName: "photo.badge.plus")
                .font(.system(size: 30))

            Text("Agregar fotografías")
                .font(.subheadline.bold())

            Text("Selecciona imágenes desde tu galería")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .foregroundStyle(AppTheme.primary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            AppTheme.primary.opacity(0.06)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    AppTheme.primary.opacity(0.5),
                    style: StrokeStyle(
                        lineWidth: 1.5,
                        dash: [6, 4]
                    )
                )
        }
    }

    // MARK: - Load Photos

    @MainActor
    private func loadPhotos(
        from items: [PhotosPickerItem]
    ) async {

        guard !isLoading else { return }

        isLoading = true

        defer {
            isLoading = false
            selectedItems = []
        }

        for item in items {

            guard photos.count < maxPhotos else {
                break
            }

            do {
                guard let data = try await item.loadTransferable(
                    type: Data.self
                ),
                let image = UIImage(data: data) else {

                    errorMessage = "No se pudo cargar una fotografía."
                    continue
                }

                let longestSide = max(
                    image.size.width,
                    image.size.height
                )

                guard longestSide > 0 else {
                    continue
                }

                let scale = min(1, 1600 / longestSide)

                let targetSize = CGSize(
                    width: image.size.width * scale,
                    height: image.size.height * scale
                )

                let format = UIGraphicsImageRendererFormat()
                format.scale = 1

                let resizedImage = UIGraphicsImageRenderer(
                    size: targetSize,
                    format: format
                ).image { _ in

                    image.draw(
                        in: CGRect(
                            origin: .zero,
                            size: targetSize
                        )
                    )
                }

                if let compressedData = resizedImage.jpegData(
                    compressionQuality: 0.75
                ) {
                    photos.append(compressedData)
                }

            } catch {
                errorMessage = "Ocurrió un error al cargar una fotografía."
            }
        }
    }
}
