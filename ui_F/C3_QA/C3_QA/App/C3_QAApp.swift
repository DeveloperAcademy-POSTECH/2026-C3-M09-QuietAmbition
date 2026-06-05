//
//  C3_QAApp.swift
//  C3_QA
//
//  Created by unsistty on 6/1/26.
//

import SwiftUI
import SwiftData

@main
struct C3_QAApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack{
                OnboardingView()
            }
        }
        .modelContainer(for: DailyCollection.self)
    }
}
