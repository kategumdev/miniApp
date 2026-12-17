//
//  LaunchView.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

struct LaunchView: View {
    var body: some View {
        VStack(spacing: 0) {
            Image(.launchAppIcon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 100)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.yellow.opacity(0.5).ignoresSafeArea())
    }
}

#Preview {
    LaunchView()
}
