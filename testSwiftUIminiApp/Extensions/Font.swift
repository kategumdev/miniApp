//
//  Font.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

extension Font {
    static func regular(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .regular)
    }
    
    static func light(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .light)
    }
    
    static func medium(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .medium)
    }
    
    static func semibold(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .semibold)
    }
    
    static func bold(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .bold)
    }
    
    static func heavy(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .heavy)
    }
    
    static func black(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .black)
    }
}
