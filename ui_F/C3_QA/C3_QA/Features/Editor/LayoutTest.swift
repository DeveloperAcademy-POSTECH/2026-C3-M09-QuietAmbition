//
//  LayoutTest.swift
//  C3_QA
//
//  Created by unsistty on 6/5/26.
//

import SwiftUI

// LayoutTest는 배경 / 메인 / 서브 / 데코레이션으로 분류된 결과를 확인하는 테스트용 View입니다.
struct LayoutTest: View {
    // 이전 화면에서 선택한 배경 이미지 상태를 받아옵니다.
    // @Binding이므로 이 View 안에서 값이 바뀌면 원본 데이터에도 반영됩니다.
    @Binding var backgroundState: BackgroundImageState

    // 이전 화면에서 만들어진 스티커 배열입니다.
    // 이 배열을 Main / Sub / Decoration으로 나누어 보여줍니다.
    @Binding var stickers: [Sticker]

    // Background 영역의 고정 너비입니다.
    private let previewWidth: CGFloat = 326

    // Background 이미지 비율에 맞춰 높이를 계산합니다.
    private var previewHeight: CGFloat {
        switch backgroundState.ratio {
        case "3:4": return 420      // 세로형 3:4 비율
        case "4:3": return 244      // 가로형 4:3 비율
        case "9:16": return 580     // 긴 세로형 9:16 비율
        case "16:9": return 184     // 긴 가로형 16:9 비율
        default: return 326          // 비율 정보가 없으면 정사각형으로 표시
        }
    }

    // 테스트 레이아웃에서 사용할 스티커 크기입니다.
    private let stickerSize: CGFloat = 82

    // Main 스티커는 배경 미리보기 크기의 50% 영역 안에서 비율을 유지하며 표시합니다.
    private var mainStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.6, height: previewHeight * 0.6)
    }

    // Sub 스티커는 배경 미리보기 크기의 30% 영역 안에서 비율을 유지하며 표시합니다.
    private var subStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.5, height: previewHeight * 0.5)
    }

    // Decoration 스티커는 배경 미리보기 크기의 30% 영역 안에서 비율을 유지하며 표시합니다.
    private var decorationStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.3, height: previewHeight * 0.3)
    }

    // Main 스티커가 들어갈 중앙 기준 좌표입니다.
    private var mainPosition: CGPoint {
        CGPoint(x: previewWidth / 2, y: previewHeight / 2)
    }

    // Sub 스티커가 들어갈 중앙 기준 좌표입니다.
    private var subPositions: [CGPoint] {
        [
            CGPoint(x: previewWidth / 2 - 80, y: previewHeight / 2 + 100),
            CGPoint(x: previewWidth / 2 + 100, y: previewHeight / 2 - 30)
        ]
    }

    // Decoration 스티커가 들어갈 중앙 기준 좌표입니다.
    private var decorationPositions: [CGPoint] {
        [
            CGPoint(x: previewWidth / 2 - 70, y: previewHeight / 2 - 100),
            CGPoint(x: previewWidth / 2 + 50, y: previewHeight / 2 - 150),
            CGPoint(x: previewWidth / 2 + 80, y: previewHeight / 2 + 120)
        ]
    }

    // 스티커가 배경 밖으로 나가지 않도록 중앙 좌표를 보정합니다.
    private func clampedPosition(_ position: CGPoint, frameSize: CGSize) -> CGPoint {
        let halfWidth = frameSize.width / 2
        let halfHeight = frameSize.height / 2
        let clampedX = min(max(position.x, halfWidth), previewWidth - halfWidth)
        let clampedY = min(max(position.y, halfHeight), previewHeight - halfHeight)
        return CGPoint(x: clampedX, y: clampedY)
    }

    // MARK: - Main
    // Main 카테고리에 해당하는 스티커만 모읍니다.
    private var mainStickers: [Sticker] {
        stickers.filter { $0.category == .main }
    }

    // MARK: - Sub
    // Sub 카테고리에 해당하는 스티커만 모읍니다.
    private var subStickers: [Sticker] {
        stickers.filter { $0.category == .sub }
    }

    // MARK: - Decoration
    // Decoration 카테고리에 해당하는 스티커만 모읍니다.
    private var decorationStickers: [Sticker] {
        stickers.filter { $0.category == .decoration }
    }

    var body: some View {
        // 화면 내용이 길어질 수 있으므로 스크롤 가능하게 만듭니다.
        ScrollView {
            // Background / Main / Sub / Decoration 순서로 보여줍니다.
            VStack(alignment: .leading, spacing: 24) {
                // 1. Background 영역입니다.
                backgroundPreview
                    .frame(maxWidth: .infinity)

                // 2. Main 스티커 영역입니다.
                stickerSection(title: "Main", stickers: mainStickers)

                // 3. Sub 스티커 영역입니다.
                stickerSection(title: "Sub", stickers: subStickers)

                // 4. Decoration 스티커 영역입니다.
                stickerSection(title: "Decoration", stickers: decorationStickers)
            }
            // 좌우 여백을 줍니다.
            .padding(.horizontal, 24)
            // 위아래 여백을 줍니다.
            .padding(.vertical, 20)
        }
        // 네비게이션 바 제목입니다.
        .navigationTitle("Layout Test")
        // 제목을 크게 띄우지 않고 작은 inline 형태로 표시합니다.
        .navigationBarTitleDisplayMode(.inline)
        // 전체 화면 배경색을 어두운 색으로 설정합니다.
        .background(Color(hue: 0, saturation: 0, brightness: 0.08))
    }

    // MARK: - Background
    // Background 이미지를 보여주는 영역입니다.
    private var backgroundPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Background 카테고리 제목입니다.
            categoryHeader(title: "Background", count: nil)

            // backgroundState 안에 이미지 데이터가 있고, UIImage로 변환 가능한 경우입니다.
            if let imageData = backgroundState.imageData,
               let uiImage = UIImage(data: imageData) {
                ZStack {
                    // 이미지 뒤에 깔리는 검은색 배경입니다.
                    Color.black

                    // 실제 배경 이미지를 표시합니다.
                    Image(uiImage: uiImage)
                        .resizable()
                        // 영역을 꽉 채우도록 표시합니다.
                        .aspectRatio(contentMode: .fill)
                        // 선택된 비율에 맞춰 미리보기 크기를 고정합니다.
                        .frame(width: previewWidth, height: previewHeight)
                        // 사용자가 조정한 확대/축소 값을 적용합니다.
                        .scaleEffect(backgroundState.scale)
                        // 사용자가 조정한 위치 이동 값을 적용합니다.
                        .offset(backgroundState.offset)

                    // Decoration 스티커를 가장 아래 스티커 레이어에 배치합니다.
                    ForEach(Array(decorationStickers.prefix(decorationPositions.count).enumerated()), id: \.offset) { index, sticker in
                        Image(uiImage: sticker.imageWithoutStroke)
                            .resizable()
                            .scaledToFit()
                            .frame(width: decorationStickerFrameSize.width, height: decorationStickerFrameSize.height)
                            .position(clampedPosition(decorationPositions[index], frameSize: decorationStickerFrameSize))
                    }

                    // Sub 스티커를 Decoration 위에 배치합니다.
                    ForEach(Array(subStickers.prefix(subPositions.count).enumerated()), id: \.offset) { index, sticker in
                        Image(uiImage: sticker.imageWithoutStroke)
                            .resizable()
                            .scaledToFit()
                            .frame(width: subStickerFrameSize.width, height: subStickerFrameSize.height)
                            .position(clampedPosition(subPositions[index], frameSize: subStickerFrameSize))
                    }

                    // Main 스티커를 가장 위 레이어에 배치합니다.
                    if let mainSticker = mainStickers.first {
                        Image(uiImage: mainSticker.imageWithoutStroke)
                            .resizable()
                            .scaledToFit()
                            .frame(width: mainStickerFrameSize.width, height: mainStickerFrameSize.height)
                            .position(clampedPosition(mainPosition, frameSize: mainStickerFrameSize))
                    }
                }
                // ZStack 전체 크기를 미리보기 크기로 고정합니다.
                .frame(width: previewWidth, height: previewHeight)
                // 둥근 모서리로 이미지를 잘라냅니다.
                .clipShape(RoundedRectangle(cornerRadius: 15))
                // 미리보기 영역에 얇은 테두리를 추가합니다.
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(.white.opacity(0.35), lineWidth: 1)
                }
            } else {
                // 배경 이미지가 없는 경우 빈 상태 UI를 보여줍니다.
                emptyState("No background")
                    .frame(width: previewWidth, height: previewHeight)
            }
        }
    }

    // Main / Sub / Decoration 섹션을 공통으로 만드는 함수입니다.
    // title에는 Main, Sub, Decoration 중 하나가 들어갑니다.
    private func stickerSection(title: String, stickers: [Sticker]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // 현재 섹션이 Main / Sub / Decoration 중 무엇인지 보여줍니다.
            categoryHeader(title: title, count: stickers.count)

            // 해당 카테고리에 스티커가 없을 때 보여줄 빈 상태 UI입니다.
            if stickers.isEmpty {
                emptyState("No stickers")
                    .frame(height: 96)
            } else {
                // 스티커가 있을 때는 그리드 형태로 보여줍니다.
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 12)], spacing: 12) {
                    // stickers 배열을 돌면서 스티커 미리보기 카드를 생성합니다.
                    ForEach(Array(stickers.enumerated()), id: \.offset) { _, sticker in
                        StickerPreview(sticker: sticker)
                    }
                }
            }
        }
    }

    // Background / Main / Sub / Decoration 이름을 표시하는 공통 헤더입니다.
    private func categoryHeader(title: String, count: Int?) -> some View {
        HStack(spacing: 10) {
            // Background / Main / Sub / Decoration 이름입니다.
            Text(title.uppercased())
                .font(.title3.bold())
                .foregroundStyle(.white)

            // Main / Sub / Decoration은 스티커 개수를 함께 표시합니다.
            if let count {
                Text("\(count)")
                    .font(.caption.bold())
                    .foregroundStyle(.black)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.white)
                    .clipShape(Capsule())
            }

            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.14))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // 데이터가 없을 때 공통으로 사용하는 빈 상태 UI입니다.
    private func emptyState(_ title: String) -> some View {
        ZStack {
            // 반투명한 흰색 배경 박스입니다.
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.08))

            // 빈 상태 안내 문구입니다.
            Text(title)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.6))
        }
    }
}

// Main / Sub / Decoration에 들어가는 스티커 하나를 보여주는 View입니다.
private struct StickerPreview: View {
    // 표시할 스티커 데이터입니다.
    let sticker: Sticker

    var body: some View {
        VStack(spacing: 8) {
            // 테두리가 없는 스티커 이미지만 보여줍니다.
            Image(uiImage: sticker.imageWithoutStroke)
                .resizable()
                .scaledToFit()
                .frame(width: 82, height: 82)
        }
        // 카드 높이를 고정합니다.
        .frame(height: 112)
        // 카드 내부 여백입니다.
        .padding(8)
        // 카드 배경색입니다.
        .background(Color.white.opacity(0.1))
        // 카드 모서리를 둥글게 만듭니다.
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// Xcode Preview용 샘플 화면입니다.
#Preview {
    NavigationStack {
        LayoutTest(
            // 배경 이미지가 없는 기본 상태를 넣어 Preview를 띄웁니다.
            backgroundState: .constant(BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero)),
            // 스티커가 없는 빈 배열을 넣어 Preview를 띄웁니다.
            stickers: .constant([])
        )
    }
}
