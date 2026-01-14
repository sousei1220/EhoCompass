//
//  CompassView.swift
//  EhoCompass
//
//  Created by 大塚創生 on 2026/01/11.
//

import SwiftUI
import UIKit

struct CompassView: View {
    @StateObject private var viewModel = CompassViewModel()
    @State private var didHaptic: Bool = false
    var body: some View {
        let angle: Double = 165 // 恵方（南南東）
        let radius: CGFloat = 100

        let radian = (angle - 90) * .pi / 180
        let x = cos(radian) * radius
        let y = sin(radian) * radius
        
        let rounded = Int((viewModel.heading).rounded())
        let display = rounded % 360
        
        let isWithinTarget = abs(display - Int(angle)) <= 2
        let backgroundColor: Color = isWithinTarget ? .green : .orange
                
        VStack(spacing: 16) {
            if let message = viewModel.errorMessage {
                Text(message)
                    .foregroundStyle(.red)
            }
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
        .background(backgroundColor)
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
        .onChange(of: isWithinTarget) {
            if isWithinTarget {
                didHaptic.toggle()
            }
        }
        .sensoryFeedback(.success, trigger: didHaptic)
    }
}

func notify(_ type: UINotificationFeedbackGenerator.FeedbackType) {
    let generator = UINotificationFeedbackGenerator()
    generator.prepare()
    generator.notificationOccurred(type)
}

#Preview {
    CompassView()
}

