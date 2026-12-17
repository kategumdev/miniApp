//
//  ConnectionErrorView.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

struct ConnectionErrorView: View {
    @Environment(\.screenSize) private var screenSize
    
    var body: some View {
        VStack {
            Text(S.noConnection.localized)
                .foregroundStyle(.white)
                .font(.bold(36))
                .padding(.horizontal, C.horzPadding)
                .offset(y: screenSize.height * 0.15)
            
            Spacer()
            
            CustomButton(isDisabled: .constant(false), title: .constant(S.update.localized)) {
                // do nothing
            }
            .padding(.horizontal, C.horzPadding)
            .padding(.bottom, C.bottomPadding)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .background {
            ZStack {
                Color(hex: "f88d59")
                
                Image(.noConnection)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .ignoresSafeArea()
            }
            .ignoresSafeArea()
        }
    }
}

#Preview {
    ConnectionErrorView()
}
