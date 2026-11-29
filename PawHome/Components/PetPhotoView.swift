//
//  PetPhotoView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import UIKit

struct PetPhotoView: View {

    let report: PetReport

    var body: some View {
        GeometryReader { geometry in

            Group {
                if let photoData = report.primaryPhoto,
                   let image = UIImage(data: photoData) {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()

                } else if let assetName = sampleAssetName,
                          let image = UIImage(named: assetName) {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()

                } else {
                    placeholder
                }
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .clipped()
        }
    }

    private var sampleAssetName: String? {
        guard !report.isOwnReport else {
            return nil
        }

        switch report.name {
        case "Luna":
            return "sample_luna"
        case "Milo":
            return "sample_milo"
        case "Max":
            return "sample_max"
        default:
            return report.reportType == .found
                ? "sample_found_dog"
                : nil
        }
    }

    private var placeholder: some View {
        ZStack {
            AppTheme.secondary.opacity(0.25)

            Image(systemName: "pawprint.fill")
                .font(.system(size: 40))
                .foregroundStyle(AppTheme.primary)
        }
    }
}
