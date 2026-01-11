//
//  CompassView.swift
//  EhoCompass
//
//  Created by 大塚創生 on 2026/01/11.
//

import SwiftUI

struct CompassView: View {
    @StateObject private var viewModel = CompassViewModel()

    var body: some View {
        VStack(spacing: 16) {
            if let message = viewModel.errorMessage {
                Text(message)
                    .foregroundStyle(.red)
            }

            Text(String(format: "方位: %.0f°", viewModel.heading))
                .font(.largeTitle)
                .monospacedDigit()

            // Simple visual indicator rotating with heading
            ZStack {
                Circle()
                    .strokeBorder(.secondary, lineWidth: 2)
                    .frame(width: 200, height: 200)
                Rectangle()
                    .fill(.blue)
                    .frame(width: 2, height: 90)
                    .offset(y: -45)
            }
            .rotationEffect(.degrees(viewModel.heading))
            .animation(.easeInOut(duration: 0.1), value: viewModel.heading)

            if !viewModel.isAvailable {
                Text("コンパスが利用できない可能性があります")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
    }
}

#Preview {
    CompassView()
}
