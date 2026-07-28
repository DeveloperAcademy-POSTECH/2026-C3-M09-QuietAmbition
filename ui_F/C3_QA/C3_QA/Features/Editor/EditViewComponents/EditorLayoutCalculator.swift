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

        let result: [StickerItem] //분기 결과를 담아뒀다가 마지막에 한 번만 정렬하기 위한 변수

        if stickers.count <= 3 { //1-3장
            result = makeSmallLayout(
                stickers: stickers,
                canvasSize: canvasSize,
                selectedLayoutIndex: selectedLayoutIndex,
                center: center
            )
        } else if stickers.count <= 6 { //4-6장
            result = MediumLayoutPlacement.stickerItems(
                stickers: stickers,
                canvasSize: canvasSize,
                optionIndex: selectedLayoutIndex,
                fallbackPosition: center
            )
        } else { //7-9장
            result = makeLargeLayout(
                stickers: stickers,
                canvasSize: canvasSize,
                selectedLayoutIndex: selectedLayoutIndex,
                center: center
            )
        }

        return sortedByCategory(result) //메인 -> 보조 -> 장식 순으로 정렬해서 반환
    }

    // 메인 -> 보조 -> 장식 순으로 정렬
    private static func sortedByCategory(_ items: [StickerItem]) -> [StickerItem] {
        func priority(_ category: Sticker.StickerCategory) -> Int {
            switch category {
            case .main: return 0
            case .sub: return 1
            case .decoration: return 2
            }
        }
        return items.sorted { priority($0.sticker.category) < priority($1.sticker.category) }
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
