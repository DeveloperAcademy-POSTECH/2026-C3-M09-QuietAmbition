import SwiftUI

struct SmallLayoutPreview: View {
    let backgroundState: BackgroundImageState
    let stickers: [Sticker]
    let optionIndex: Int
    let previewWidth: CGFloat
    
    var cornerRadius: CGFloat = 16
    var showsBorder: Bool = true
    
    private var previewHeight: CGFloat {
        switch backgroundState.ratio {
        case "3:4": return previewWidth * 420 / 326
        case "4:3": return previewWidth * 244 / 326
        case "9:16": return previewWidth * 580 / 326
        case "16:9": return previewWidth * 184 / 326
        default: return previewWidth
        }
    }
    
    private var canvasSize: CGSize {
        CGSize(width: previewWidth, height: previewHeight)
    }
    
    var body: some View {
        ZStack {
            Color.black
            
            if let imageData = backgroundState.imageData,
               let uiImage = ImageMemoryCache.shared.thumbnail(for: imageData, maxPixelSize: previewWidth * 3) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: previewWidth, height: previewHeight)
            }
            
            let result = SmallLayoutPlacement.placements(for: stickers, canvasSize: canvasSize, optionIndex: optionIndex)
            let placements = result.stickerPlacements

            // 별/도트 장식
            ForEach(result.decorations.indices, id: \.self) { i in
                let deco = result.decorations[i]
                if deco.shape == .star {
                    Image(systemName: "star.fill")
                        .resizable()
                        .frame(width: deco.size, height: deco.size)
                        .foregroundColor(deco.color)
                        .rotationEffect(deco.rotation)
                        .position(deco.position)
                } else {
                    Circle()
                        .fill(deco.color)
                        .frame(width: deco.size, height: deco.size)
                        .position(deco.position)
                }
            }

            // 스티커
            ForEach(stickers.indices, id: \.self) { index in
                if index < placements.count {
                    Image(uiImage: stickers[index].isStroke ? stickers[index].imageWithStroke : stickers[index].imageWithoutStroke)
                        .resizable()
                        .scaledToFit()
                        .frame(width: previewWidth * 0.25, height: previewWidth * 0.25)
                        .scaleEffect(placements[index].scale)
                        .rotationEffect(placements[index].rotation)
                        .position(placements[index].position)
                }
            }
        }
        .frame(width: previewWidth, height: previewHeight)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay {
            if showsBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white, lineWidth: previewWidth > 100 ? 5 : 2)
            }
        }
    }
}
