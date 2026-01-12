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
        let angle: Double = 165        // 恵方（南南東）
        let radius: CGFloat = 100     // 円の半径

        let radian = (angle - 90) * .pi / 180

        let x = cos(radian) * radius
        let y = sin(radian) * radius
        
        VStack(spacing: 16) {
            if let message = viewModel.errorMessage {
                Text(message)
                    .foregroundStyle(.red)
            }
            
            let rounded = Int((viewModel.heading).rounded())
            let display = rounded % 360
            Text("方位: \(display)°")
                .font(.largeTitle)
                .monospacedDigit()

            ZStack {
                ZStack {
                    Circle()
                        .strokeBorder(.secondary, lineWidth: 2)
                        .frame(width: 200, height: 200)
                }
                .rotationEffect(.degrees(viewModel.heading))
                
                ZStack {
                    Text("👹")
                        .offset(x: x, y: y)
//                    Image("compass")
//                        .resizable()
//                        .scaledToFit()
//                        .frame(width: 100, height: 100)
                }
                .rotationEffect(.degrees(-viewModel.heading))

            }

            if !viewModel.isAvailable {
                Text("コンパスが利用できない可能性があります")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.orange)
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
    }
}

#Preview {
    CompassView()
}

