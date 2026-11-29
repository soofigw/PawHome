//
//  HomeView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "pawprint.fill")
                .font(.system(size: 60))
                .foregroundStyle(AppTheme.primary)

            Text("Ayudemos a que regresen a casa")
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            Text("Encuentra mascotas y ayuda a tu comunidad.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .navigationTitle("PawHome")
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
}
