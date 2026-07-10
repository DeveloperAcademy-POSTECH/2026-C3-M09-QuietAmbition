import SwiftUI

enum StarBackgroundStyle: String, CaseIterable, Hashable {
    case none
    case smallDecorations
    case diagonalStars
    case smallHearts
    case todayDate

    var title: String {
        switch self {
        case .none: return "없음"
        case .smallDecorations: return "작은 별"
        case .diagonalStars: return "큰 별"
        case .smallHearts: return "하트"
        case .todayDate: return "날짜"
        }
    }

    var iconName: String {
        switch self {
        case .none: return "slash.circle"
        case .smallDecorations: return "sparkles"
        case .diagonalStars: return "star.fill"
        case .smallHearts: return "heart.fill"
        case .todayDate: return "calendar"
        }
    }
}

struct StarBackgroundStyleSelector: View {
    @Binding var selection: StarBackgroundStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                ForEach(StarBackgroundStyle.allCases, id: \.self) { style in
                    Button {
                        selection = style
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: style.iconName)
                                .font(.system(size: 16, weight: .semibold))
                                .frame(width: 28, height: 22)

                            Text(style.title)
                                .font(.caption2.bold())
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(width: 66, height: 52)
                        .foregroundStyle(selection == style ? .black : .white)
                        .background(selection == style ? Color.white : Color.white.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(selection == style ? Color.white : Color.white.opacity(0.25), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: 360)
    }
}
