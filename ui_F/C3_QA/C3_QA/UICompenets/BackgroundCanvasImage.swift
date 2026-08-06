import SwiftUI

extension BackgroundImageState {
    /// 배경 사진을 처음 편집하는 화면의 기준 캔버스 크기입니다.
    var referenceCanvasSize: CGSize {
        let width: CGFloat = 326

        switch ratio {
        case "3:4":
            return CGSize(width: width, height: 420)
        case "4:3":
            return CGSize(width: width, height: 244)
        case "9:16":
            return CGSize(width: width, height: 580)
        case "16:9":
            return CGSize(width: width, height: 184)
        default:
            return CGSize(width: width, height: width)
        }
    }

    /// 기준 캔버스에서 저장한 이동값을 실제 렌더링 캔버스 크기에 맞게 변환합니다.
    func renderedOffset(in canvasSize: CGSize) -> CGSize {
        let referenceSize = referenceCanvasSize

        guard referenceSize.width > 0, referenceSize.height > 0 else {
            return offset
        }

        return CGSize(
            width: offset.width * canvasSize.width / referenceSize.width,
            height: offset.height * canvasSize.height / referenceSize.height
        )
    }
}

/// 선택 화면에서 조정한 배율과 위치를 모든 캔버스에서 동일하게 재현하는 배경 뷰입니다.
struct BackgroundCanvasImage: View {
    let state: BackgroundImageState
    let canvasSize: CGSize

    var body: some View {
        ZStack {
            Color.black

            if let imageData = state.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: canvasSize.width, height: canvasSize.height)
                    .scaleEffect(state.scale)
                    .offset(state.renderedOffset(in: canvasSize))
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
        .clipped()
        .allowsHitTesting(false)
    }
}
