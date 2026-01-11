//
//  ContentView.swift
//  EhoCompass
//
//  Created by 大塚創生 on 2026/01/11.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            CompassView()
                .tabItem {
                    Image(systemName: "location.north.line")
                    Text("恵方")
                }

            KnowledgeView()
                .tabItem {
                    Image(systemName: "book")
                    Text("知識")
                }
        }
    }
}

#Preview {
    ContentView()
}
