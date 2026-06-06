import SwiftUI

struct StickerLayoutTemplate {
    let mainPosition: CGPoint
    let subPositions: [CGPoint]
    let decorationPositions: [CGPoint]
}

struct StickerLayoutTemplates {
    static func template(
        stickerCount: Int,
        optionIndex: Int
    ) -> StickerLayoutTemplate? {
        let templates: [StickerLayoutTemplate]

        switch stickerCount {
        case 1...3:
            templates = smallTemplates
        case 4...6:
            templates = mediumTemplates
        case 7...9:
            templates = largeTemplates
        default:
            return nil
        }

        let safeIndex = min(max(optionIndex, 0), templates.count - 1)
        return templates[safeIndex]
    }

    private static let smallTemplates: [StickerLayoutTemplate] = [
        StickerLayoutTemplate(
            mainPosition: CGPoint(x: 0.50, y: 0.48),
            subPositions: [
                CGPoint(x: 0.25, y: 0.72),
                CGPoint(x: 0.76, y: 0.28)
            ],
            decorationPositions: []
        ),
        StickerLayoutTemplate(
            mainPosition: CGPoint(x: 0.32, y: 0.34),
            subPositions: [
                CGPoint(x: 0.58, y: 0.56),
                CGPoint(x: 0.76, y: 0.76)
            ],
            decorationPositions: []
        ),
        StickerLayoutTemplate(
            mainPosition: CGPoint(x: 0.50, y: 0.30),
            subPositions: [
                CGPoint(x: 0.25, y: 0.72),
                CGPoint(x: 0.75, y: 0.72)
            ],
            decorationPositions: []
        )
    ]

    private static let mediumTemplates: [StickerLayoutTemplate] = [
        StickerLayoutTemplate(
            mainPosition: CGPoint(x: 0.50, y: 0.48),
            subPositions: [
                CGPoint(x: 0.24, y: 0.28),
                CGPoint(x: 0.76, y: 0.28)
            ],
            decorationPositions: [
                CGPoint(x: 0.22, y: 0.76),
                CGPoint(x: 0.50, y: 0.84),
                CGPoint(x: 0.78, y: 0.76)
            ]
        ),
        StickerLayoutTemplate(
            mainPosition: CGPoint(x: 0.30, y: 0.34),
            subPositions: [
                CGPoint(x: 0.56, y: 0.48),
                CGPoint(x: 0.76, y: 0.66)
            ],
            decorationPositions: [
                CGPoint(x: 0.76, y: 0.22),
                CGPoint(x: 0.22, y: 0.68),
                CGPoint(x: 0.48, y: 0.82)
            ]
        ),
        StickerLayoutTemplate(
            mainPosition: CGPoint(x: 0.50, y: 0.30),
            subPositions: [
                CGPoint(x: 0.28, y: 0.58),
                CGPoint(x: 0.72, y: 0.58)
            ],
            decorationPositions: [
                CGPoint(x: 0.18, y: 0.24),
                CGPoint(x: 0.50, y: 0.82),
                CGPoint(x: 0.82, y: 0.24)
            ]
        )
    ]

    private static let largeTemplates: [StickerLayoutTemplate] = [
        StickerLayoutTemplate(
            mainPosition: CGPoint(x: 0.50, y: 0.50),
            subPositions: [
                CGPoint(x: 0.20, y: 0.24),
                CGPoint(x: 0.50, y: 0.20),
                CGPoint(x: 0.80, y: 0.24)
            ],
            decorationPositions: [
                CGPoint(x: 0.18, y: 0.52),
                CGPoint(x: 0.82, y: 0.52),
                CGPoint(x: 0.20, y: 0.82),
                CGPoint(x: 0.50, y: 0.84),
                CGPoint(x: 0.80, y: 0.82)
            ]
        ),
        StickerLayoutTemplate(
            mainPosition: CGPoint(x: 0.30, y: 0.32),
            subPositions: [
                CGPoint(x: 0.58, y: 0.38),
                CGPoint(x: 0.76, y: 0.58),
                CGPoint(x: 0.50, y: 0.68)
            ],
            decorationPositions: [
                CGPoint(x: 0.78, y: 0.20),
                CGPoint(x: 0.20, y: 0.58),
                CGPoint(x: 0.22, y: 0.82),
                CGPoint(x: 0.52, y: 0.86),
                CGPoint(x: 0.82, y: 0.82)
            ]
        ),
        StickerLayoutTemplate(
            mainPosition: CGPoint(x: 0.50, y: 0.34),
            subPositions: [
                CGPoint(x: 0.22, y: 0.50),
                CGPoint(x: 0.78, y: 0.50),
                CGPoint(x: 0.50, y: 0.68)
            ],
            decorationPositions: [
                CGPoint(x: 0.20, y: 0.20),
                CGPoint(x: 0.80, y: 0.20),
                CGPoint(x: 0.18, y: 0.80),
                CGPoint(x: 0.50, y: 0.86),
                CGPoint(x: 0.82, y: 0.80)
            ]
        )
    ]
}
