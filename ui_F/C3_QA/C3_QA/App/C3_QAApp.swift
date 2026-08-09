//
//  C3_QAApp.swift
//  C3_QA
//
//  Created by QuietAmbition on 6/1/26.
//

import SwiftUI
import SwiftData

@main
struct C3_QAApp: App {
    @AppStorage("isFirstLaunch") private var isFirstLaunch: Bool = true
    
    var body: some Scene {
        WindowGroup {
            Group {
                if isFirstLaunch {
                    OnboardingView(isFirstLaunch: $isFirstLaunch)
                } else {
                    HomeView()
                }
            }
            .preferredColorScheme(.dark)
        }
        .modelContainer(for: [DailyCollection.self, Diary.self])
    }
}
