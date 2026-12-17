//
//  HomeViewModel.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI
import Combine

struct InspirationQuote: Equatable {
    let text: String
    let author: String
}

final class HomeViewModel: ObservableObject {
    @Published private(set) var currentQuote: InspirationQuote?
    
    private let quotes: [InspirationQuote] = [
        InspirationQuote(text: "The only way to do great work is to love what you do.", author: "Steve Jobs"),
        InspirationQuote(text: "Whether you think you can or you think you can't, you're right.", author: "Henry Ford"),
        InspirationQuote(text: "It always seems impossible until it's done.", author: "Nelson Mandela"),
        InspirationQuote(text: "Start where you are. Use what you have. Do what you can.", author: "Arthur Ashe"),
        InspirationQuote(text: "Don't watch the clock; do what it does. Keep going.", author: "Sam Levenson"),
        InspirationQuote(text: "The future depends on what you do today.", author: "Mahatma Gandhi")
    ]
    
    func showNextQuote() {
        // Avoid showing the same quote twice in a row
        let candidates = quotes.filter { $0 != currentQuote }
        withAnimation(.easeInOut(duration: 0.25)) {
            currentQuote = candidates.randomElement()
        }
    }
}
