//
//  CustomButton.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

struct CustomButton: View {
    @Environment(\.haptics) private var haptics
    @Binding var isDisabled: Bool
    @Binding var title: String
    var textColor = Color.white
    var textFont: Font = .regular()
    var btnColor = Color(hex: "9557f0")
    var bottomPadding: CGFloat = C.bottomPadding
    var imageSystemName: String?
    var customImageName: String?
    var imageFont: Font? = .system(size: 21, weight: .regular)
    var spacing: CGFloat = 7
    var btnHeight: CGFloat = C.mainButtonHeight
    let action: () -> ()
    
    var body: some View {
        button.padding(.bottom, bottomPadding)
    }
    
    private var button: some View {
        Button {
            haptics.play()
            action()
        } label: {
            HStack(spacing: spacing) {
                if let imageSystemName = imageSystemName {
                    Image(systemName: imageSystemName)
                        .renderingMode(.template)
                        .foregroundStyle(textColor)
                        .font(imageFont)
                }
                
                if let customImageName = customImageName {
                    let width: CGFloat = customImageName == "copy" ? 22 : 19
                    Image(ImageResource(name: customImageName, bundle: .main))
                        .resizable()
                        .frame(width: width, height: width)
                        .offset(y: customImageName == "house" ? -2 : 0)
                }
                
                Text(title)
                    .font(textFont)
                    .foregroundStyle(isDisabled ? .black : textColor)
            }
            .frame(maxWidth: .infinity)
            .frame(height: btnHeight)
            .background { isDisabled ? .gray : btnColor }
            .clipShape(.rect(cornerRadius: 24))
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.2 : 1)
    }
}

#Preview("Enabled and disabled") {
    VStack(spacing: 16) {
        CustomButton(isDisabled: .constant(false), title: .constant("Continue"), bottomPadding: 0) {}
        CustomButton(isDisabled: .constant(true), title: .constant("Continue"), bottomPadding: 0) {}
        CustomButton(isDisabled: .constant(false),
                     title: .constant("Locked"),
                     bottomPadding: 0,
                     imageSystemName: "lock.fill") {}
    }
    .padding(.horizontal, C.horzPadding)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.yellow.opacity(0.3))
}

