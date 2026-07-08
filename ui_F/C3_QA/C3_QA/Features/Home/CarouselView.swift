//
//  CarouselView.swift
//  C3_QA
//
//  Created by Sunghyun Kim on 6/2/26.
//

import SwiftUI
internal import Combine

struct CarouselView: View {
    var images: [UIImage]
    var onIndexChange: ((Int) -> Void)? = nil

    @State private var position: Int = 0
    @State private var dragOffset: CGFloat = 0
    @State private var isUserInteracting = false

    private let cardWidth: CGFloat = 332
    private let cardHeight: CGFloat = 415
    private let peekAmount: CGFloat = 46

    private let timer = Timer.publish(
        every: 3,
        on: .main,
        in: .common
    ).autoconnect()

    private func image(for position: Int) -> UIImage {
        let count = images.count
        let index = ((position % count) + count) % count
        return images[index]
    }

    var body: some View {
        Group {
            if images.isEmpty {
                EmptyView()
            } else if images.count == 1 {
                Image(uiImage: images[0])
                    .resizable()
                    .scaledToFill()
                    .frame(width: cardWidth, height: cardHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .shadow(
                        color: .black.opacity(0.6),
                        radius: 10,
                        x: 0,
                        y: 4
                    )
                    .opacity(1.0)
                    .zIndex(1)
                    .scaleEffect(1.0)
            } else {
                GeometryReader { geometry in
                    let screenWidth = geometry.size.width
                    let itemSpacing = (screenWidth + cardWidth) / 2 - peekAmount

                    ZStack {
                        ForEach([position - 1, position, position + 1], id: \.self) { pos in
                            let relativeOffset = pos - position
                            let isCenter = relativeOffset == 0

                            Image(uiImage: image(for: pos))
                                .resizable()
                                .scaledToFill()
                                .frame(width: cardWidth, height: cardHeight)
                                .clipShape(RoundedRectangle(cornerRadius: 24))
                                .shadow(
                                    color: isCenter ? .black.opacity(0.6) : .clear,
                                    radius: isCenter ? 10 : 0,
                                    x: 0,
                                    y: isCenter ? 4 : 0
                                )
                                .opacity(isCenter ? 1.0 : 0.4)
                                .zIndex(isCenter ? 1 : 0)
                                .scaleEffect(isCenter ? 1.0 : 0.85)
                                .offset(x: CGFloat(relativeOffset) * itemSpacing + dragOffset)
                        }
                    }
                    .frame(width: screenWidth, height: cardHeight)
                    .clipped()
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 10)
                            .onChanged { value in
                                isUserInteracting = true
                                dragOffset = value.translation.width
                            }
                            .onEnded { value in
                                let threshold = cardWidth / 3
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    if value.translation.width < -threshold {
                                        position += 1
                                    } else if value.translation.width > threshold {
                                        position -= 1
                                    }
                                    dragOffset = 0
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    isUserInteracting = false
                                }
                            }
                    )
                }
                .frame(height: cardHeight)
                .onReceive(timer) { _ in
                    guard !isUserInteracting else { return }
                    withAnimation(.easeInOut(duration: 0.5)) {
                        position += 1
                    }
                }
            }
        }
        .onChange(of: position) { _, newPosition in
            guard !images.isEmpty else { return }
            let count = images.count
            let modularIndex = ((newPosition % count) + count) % count
            onIndexChange?(modularIndex)
        }
        .onAppear {
            guard !images.isEmpty else { return }
            let count = images.count
            let modularIndex = ((position % count) + count) % count
            onIndexChange?(modularIndex)
        }
    }
}
