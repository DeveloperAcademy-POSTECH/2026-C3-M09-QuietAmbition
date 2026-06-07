import SwiftUI

enum EditorLayoutCalculator {
    static func makeStickerItems(
        stickers: [Sticker],//스티커 배열
        canvasSize: CGSize, //캔버스 크기
        selectedLayoutIndex: Int //선택된 레이아웃 인덱스
    ) -> [StickerItem] { //배치된 스티커 배열
        let center = CGPoint(
            x: canvasSize.width / 2,
            y: canvasSize.height / 2
        ) //캔버스 중앙 좌표 미리 계산해서 저장

        if stickers.count <= 3 { //1-3장
            return makeSmallLayout(
                stickers: stickers,
                canvasSize: canvasSize,
                selectedLayoutIndex: selectedLayoutIndex,
                center: center
            )
        }

        if stickers.count <= 6 { //4-6장
            return makeMediumLayout(
                stickers: stickers,
                canvasSize: canvasSize,
                selectedLayoutIndex: selectedLayoutIndex,
                center: center
            )
        }

        return makeLargeLayout( //7-9장
            stickers: stickers,
            canvasSize: canvasSize,
            selectedLayoutIndex: selectedLayoutIndex,
            center: center
        )
    }

    private static func makeSmallLayout(
        stickers: [Sticker],
        canvasSize: CGSize,
        selectedLayoutIndex: Int,
        center: CGPoint
    ) -> [StickerItem] {
        let placements = SmallLayoutPlacement.placements( //SmallLayoutPlacement한테 위치/크기/회전 계산 맡기고 결과 저장한다.
            for: stickers,
            canvasSize: canvasSize,
            optionIndex: selectedLayoutIndex
        ).stickerPlacements

        var result: [StickerItem] = [] //빈 배열 준비

        for index in stickers.indices { //스티커 0번부터 끝까지 반복한다.
            let sticker = stickers[index] // index번째 스티커 꺼내기
            let position = index < placements.count ? placements[index].position : center // placements에 값 있으면 계산된 위치, 없으면 중앙
            let scale = index < placements.count ? placements[index].scale : 1.0 // placements에 값 있으면 계산된 크기, 없으면 1.0
            let rotation = index < placements.count ? placements[index].rotation : Angle.zero // placements에 값 있으면 계산된 회전, 없으면 0도

            let item = StickerItem( // StickerItem 만들기
                sticker: sticker,
                position: position,
                scale: scale,
                rotation: rotation
            )
            result.append(item) // 배열에 추가
        }
 
        return result // 완성된 배열 반환
    }

    private static func makeMediumLayout(
        stickers: [Sticker],
        canvasSize: CGSize,
        selectedLayoutIndex: Int,
        center: CGPoint
    ) -> [StickerItem] {
        var orderedStickers: [Sticker] = []
        for sticker in stickers where sticker.category == .main { orderedStickers.append(sticker) }
        for sticker in stickers where sticker.category == .sub { orderedStickers.append(sticker) }
        for sticker in stickers where sticker.category == .decoration { orderedStickers.append(sticker) }

        let positions = mediumPositions(
            canvasSize: canvasSize,
            selectedLayoutIndex: selectedLayoutIndex,
            center: center
        )
        let scales: [CGFloat] = [2.2, 1.4, 1.4, 0.9, 0.9, 0.9]

        var result: [StickerItem] = []

        for index in orderedStickers.indices {
            let sticker = orderedStickers[index]
            let position = index < positions.count ? positions[index] : center
            let scale = index < scales.count ? scales[index] : 1.0

            let item = StickerItem(
                sticker: sticker,
                position: position,
                scale: scale,
                rotation: Angle.zero
            )
            result.append(item)
        }

        return result
    }

    private static func mediumPositions(
        canvasSize: CGSize,
        selectedLayoutIndex: Int,
        center: CGPoint
    ) -> [CGPoint] {
        let width = canvasSize.width
        let height = canvasSize.height

        switch selectedLayoutIndex {
        case 0:
            return [
                center,
                CGPoint(x: center.x - width * 0.18, y: center.y + height * 0.16),
                CGPoint(x: center.x + width * 0.20, y: center.y - height * 0.10),
                CGPoint(x: center.x - width * 0.20, y: center.y - height * 0.18),
                CGPoint(x: center.x + width * 0.16, y: center.y + height * 0.18),
                CGPoint(x: center.x, y: center.y - height * 0.24)
            ]
        case 1:
            return [
                center,
                CGPoint(x: center.x - width * 0.24, y: center.y + height * 0.22),
                CGPoint(x: center.x + width * 0.24, y: center.y - height * 0.18),
                CGPoint(x: center.x - width * 0.28, y: center.y - height * 0.08),
                CGPoint(x: center.x + width * 0.26, y: center.y + height * 0.10),
                CGPoint(x: center.x, y: center.y - height * 0.30)
            ]
        default:
            return [
                CGPoint(x: center.x, y: center.y - height * 0.05),
                CGPoint(x: center.x - width * 0.22, y: center.y + height * 0.20),
                CGPoint(x: center.x + width * 0.22, y: center.y + height * 0.20),
                CGPoint(x: center.x - width * 0.28, y: center.y - height * 0.22),
                CGPoint(x: center.x + width * 0.28, y: center.y - height * 0.22),
                CGPoint(x: center.x, y: center.y + height * 0.32)
            ]
        }
    }

    private static func makeLargeLayout(
        stickers: [Sticker],
        canvasSize: CGSize,
        selectedLayoutIndex: Int,
        center: CGPoint
    ) -> [StickerItem] {
        let placements = LargeLayoutPlacement.placements(
            for: stickers,
            canvasSize: canvasSize,
            optionIndex: selectedLayoutIndex
        )

        var result: [StickerItem] = []

        for index in stickers.indices {
            let sticker = stickers[index]
            let position = index < placements.count ? placements[index].position : center
            let scale = index < placements.count ? placements[index].scale : 1.0
            let rotation = index < placements.count ? placements[index].rotation : Angle.zero

            let item = StickerItem(
                sticker: sticker,
                position: position,
                scale: scale,
                rotation: rotation
            )
            result.append(item)
        }

        return result
    }
}
