//
//  OnboardingStep.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

enum OnboardingStep: Int, CaseIterable, Identifiable {
    case one = 1
    case two = 2
    case three = 3
    case four = 4
    
    var id: String { UUID().uuidString }
}
