//
//  FullscreenPhotoView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import UIKit

struct FullscreenPhotoView: View {

    let images: [UIImage]

    @State var selectedIndex: Int

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - Body

    var body: some View {

        ZStack {

            Color.black
                .ignoresSafeArea()

            VStack(spacing: 16) {

                headerSection

                Spacer(minLength: 0)

                if images.indices.contains(selectedIndex) {

                    ZoomableImageView(
                        image: images[selectedIndex]
                    )
                    .id(selectedIndex)
                }

                Spacer(minLength: 0)

                if images.count > 1 {
                    navigationSection
                }

                instructionsSection
            }
            .padding(20)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var headerSection: some View {

        HStack {

            Text("Fotografías")
                .font(.headline)
                .foregroundStyle(.white)

            Spacer()

            Text("\(selectedIndex + 1) / \(images.count)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.white.opacity(0.7))

            Button {

                dismiss()

            } label: {

                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Cerrar fotografías")
        }
    }

    // MARK: - Navigation

    private var navigationSection: some View {

        HStack(spacing: 20) {

            Button {

                if selectedIndex > 0 {
                    selectedIndex -= 1
                }

            } label: {

                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.12))
                    .clipShape(Circle())
            }
            .disabled(selectedIndex == 0)
            .opacity(selectedIndex == 0 ? 0.3 : 1)

            ScrollView(.horizontal, showsIndicators: false) {

                HStack(spacing: 8) {

                    ForEach(images.indices, id: \.self) { index in

                        Button {

                            selectedIndex = index

                        } label: {

                            Image(uiImage: images[index])
                                .resizable()
                                .scaledToFill()
                                .frame(width: 50, height: 50)
                                .clipShape(
                                    RoundedRectangle(
                                        cornerRadius: 8
                                    )
                                )
                                .overlay {

                                    RoundedRectangle(
                                        cornerRadius: 8
                                    )
                                    .stroke(
                                        selectedIndex == index
                                            ? AppTheme.primary
                                            : Color.clear,
                                        lineWidth: 3
                                    )
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            "Fotografía \(index + 1)"
                        )
                    }
                }
                .padding(3)
            }

            Button {

                if selectedIndex < images.count - 1 {
                    selectedIndex += 1
                }

            } label: {

                Image(systemName: "chevron.right")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.12))
                    .clipShape(Circle())
            }
            .disabled(selectedIndex == images.count - 1)
            .opacity(
                selectedIndex == images.count - 1
                    ? 0.3 : 1
            )
        }
        .foregroundStyle(.white)
        .buttonStyle(.plain)
    }

    // MARK: - Instructions

    private var instructionsSection: some View {

        HStack(spacing: 8) {

            Image(systemName: "hand.tap")

            Text(
                "Pellizca o toca dos veces para ampliar"
            )
        }
        .font(.caption)
        .foregroundStyle(.white.opacity(0.65))
        .padding(.bottom, 8)
    }
}
