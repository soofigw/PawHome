//
//  ZoomableImageView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import UIKit

struct ZoomableImageView: View {

    let image: UIImage

    @State private var scale: CGFloat = 1
    @State private var lastScale: CGFloat = 1

    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    private let minimumScale: CGFloat = 1
    private let maximumScale: CGFloat = 5

    // MARK: - Body

    var body: some View {

        GeometryReader { geometry in

            let imageSize = fittedImageSize(
                in: geometry.size
            )

            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(
                    width: imageSize.width,
                    height: imageSize.height
                )
                .scaleEffect(scale)
                .offset(offset)
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .contentShape(Rectangle())
                .clipped()
                .gesture(
                    magnificationGesture(
                        containerSize: geometry.size,
                        imageSize: imageSize
                    )
                )
                .simultaneousGesture(
                    dragGesture(
                        containerSize: geometry.size,
                        imageSize: imageSize
                    )
                )
                .onTapGesture(count: 2) {
                    toggleZoom()
                }
        }
        .accessibilityLabel("Fotografía de la mascota")
        .accessibilityHint(
            "Toca dos veces para ampliar o reducir la fotografía."
        )
    }

    // MARK: - Magnification Gesture

    private func magnificationGesture(
        containerSize: CGSize,
        imageSize: CGSize
    ) -> some Gesture {

        MagnifyGesture()
            .onChanged { value in

                scale = min(
                    max(
                        lastScale * value.magnification,
                        minimumScale
                    ),
                    maximumScale
                )

                offset = limitedOffset(
                    offset,
                    containerSize: containerSize,
                    imageSize: imageSize
                )
            }
            .onEnded { _ in

                lastScale = scale

                withAnimation(.easeOut(duration: 0.2)) {

                    if scale <= minimumScale {
                        resetZoom()
                    } else {

                        offset = limitedOffset(
                            offset,
                            containerSize: containerSize,
                            imageSize: imageSize
                        )

                        lastOffset = offset
                    }
                }
            }
    }

    // MARK: - Drag Gesture

    private func dragGesture(
        containerSize: CGSize,
        imageSize: CGSize
    ) -> some Gesture {

        DragGesture()
            .onChanged { value in

                guard scale > minimumScale else {
                    return
                }

                let newOffset = CGSize(
                    width: lastOffset.width +
                        value.translation.width,
                    height: lastOffset.height +
                        value.translation.height
                )

                offset = limitedOffset(
                    newOffset,
                    containerSize: containerSize,
                    imageSize: imageSize
                )
            }
            .onEnded { _ in

                lastOffset = offset
            }
    }

    // MARK: - Double Tap

    private func toggleZoom() {

        withAnimation(.easeInOut(duration: 0.25)) {

            if scale > minimumScale {

                resetZoom()

            } else {

                scale = 2.5
                lastScale = scale

                offset = .zero
                lastOffset = .zero
            }
        }
    }

    // MARK: - Reset Zoom

    private func resetZoom() {

        scale = minimumScale
        lastScale = minimumScale

        offset = .zero
        lastOffset = .zero
    }

    // MARK: - Image Size

    private func fittedImageSize(
        in containerSize: CGSize
    ) -> CGSize {

        guard image.size.width > 0,
              image.size.height > 0 else {

            return containerSize
        }

        let ratio = min(
            containerSize.width / image.size.width,
            containerSize.height / image.size.height
        )

        return CGSize(
            width: image.size.width * ratio,
            height: image.size.height * ratio
        )
    }

    // MARK: - Offset Limits

    private func limitedOffset(
        _ proposedOffset: CGSize,
        containerSize: CGSize,
        imageSize: CGSize
    ) -> CGSize {

        let maxX = max(
            0,
            (imageSize.width * scale -
             containerSize.width) / 2
        )

        let maxY = max(
            0,
            (imageSize.height * scale -
             containerSize.height) / 2
        )

        return CGSize(
            width: min(
                max(proposedOffset.width, -maxX),
                maxX
            ),
            height: min(
                max(proposedOffset.height, -maxY),
                maxY
            )
        )
    }
}
