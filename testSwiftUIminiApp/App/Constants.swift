//
//  Constants.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation
import UIKit

typealias C = Constants

enum Constants {
    static let appleAppID = ""
    static let appUrlString = "http://itunes.apple.com/app/id\(appleAppID)"
    
    static let apphudK = ""
    
    static let defaultPaywall = PaywallKind.one

    static let termsUrlString = "https://www.google.com"
    static let privacyUrlString = "https://www.google.com"
    
#warning("Add REAL apphudK and privacy and terms links")
      
    static let horzPadding: CGFloat = 15
    static let bottomPadding: CGFloat = 30
    static let mainButtonHeight: CGFloat = 70
}
