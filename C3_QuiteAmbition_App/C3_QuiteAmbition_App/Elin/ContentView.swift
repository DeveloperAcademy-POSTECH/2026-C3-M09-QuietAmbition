//
//  ContentView.swift
//  record_detailPage
//
//  Created by 김도현 on 5/30/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        DailyCollectionListView()
            .modelContainer(for: DailyCollection.self)
    }
}

#Preview {
    ContentView()
}
