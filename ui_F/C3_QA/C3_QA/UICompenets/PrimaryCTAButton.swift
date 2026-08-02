import SwiftUI

/// 앱 전역 주요 CTA 라벨. 여백 없이 모양만 담당한다.
/// (HStack에 두 개를 나란히 놓는 경우처럼 여백을 바깥에서 제어해야 할 때 직접 사용)
struct PrimaryCTAButtonLabel: View {
    let title: String
    var style: PrimaryCTAButton.Style = .primary

    var body: some View {
        Text(title)
            .font(.title3.bold())
            .frame(maxWidth: .infinity)
            .frame(height: PrimaryCTAButton.height)
            .foregroundStyle(style.foreground)
            .background(style.background)
            .clipShape(RoundedRectangle(cornerRadius: 30))
    }
}

/// 앱 전역 주요 CTA 버튼.
/// 여백(좌우 28 / 위 8 / 아래 2, HomeView 기준)까지 컴포넌트가 소유하므로,
/// 호출부는 수직 스택의 마지막 요소로 그대로 배치만 한다.
/// 시트처럼 다른 여백이 필요한 곳은 topPadding / bottomPadding으로 덮어쓴다.
struct PrimaryCTAButton: View {
    /// HomeView의 `.borderedProminent` CTA를 iPhone 17 Pro 시뮬레이터에서 실측한 값 (346 x 54).
    static let height: CGFloat = 54

    enum Style {
        case primary    // 흰 배경, 검은 텍스트
        case secondary  // 반투명 흰 배경, 흰 텍스트 (취소 등)

        var foreground: Color { self == .primary ? .black : .white }
        var background: Color { self == .primary ? .white : Color.white.opacity(0.08) }
    }

    let title: String
    var isEnabled: Bool = true
    var style: Style = .primary
    /// 좌우 여백. 기본 28 (HomeView 기준). 부모가 이미 좌우 패딩을 주는 화면에서는 0을 넘긴다.
    var horizontalPadding: CGFloat = 28
    /// 위/아래 여백. 기본 8 / 2 (HomeView 기준). 시트 등 예외 화면에서만 덮어쓴다.
    var topPadding: CGFloat = 8
    var bottomPadding: CGFloat = 2
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            PrimaryCTAButtonLabel(title: title, style: style)
        }
        .buttonStyle(PrimaryCTAButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.45)
        .padding(.horizontal, horizontalPadding)
        .padding(.top, topPadding)
        .padding(.bottom, bottomPadding)
    }
}

/// `internal` 이어야 한다 — DailyCollectionDetailView의 취소/저장 쌍이 직접 사용한다.
struct PrimaryCTAButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.75 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
