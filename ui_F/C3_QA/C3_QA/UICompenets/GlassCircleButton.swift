import SwiftUI

/// 화면 상단에 뜨는 원형 리퀴드 글래스 버튼의 공통 규격.
///
/// 기준은 내비게이션 스택이 왼쪽 위에 자동으로 만드는 뒤로가기 버튼이다.
/// iOS 26.2 시뮬레이터에서 실측한 결과 지름이 44pt(3x에서 132px)였다.
enum GlassCircleStyle {
    /// 뒤로가기 버튼과 같은 원 지름.
    /// 툴바 밖(HomeView)에서는 시스템이 크기를 잡아주지 않으므로 이 값을 직접 쓴다.
    static let diameter: CGFloat = 44

    /// 원형 글래스 버튼 아이콘 폰트.
    /// 홈 / 하루 모음 / 세부 기록 화면의 '...', 사진, 달력 아이콘이
    /// 모두 같은 굵기·크기로 보이도록 한 곳에서 정의한다.
    static let iconFont: Font = .system(size: 17, weight: .semibold)
}

extension View {
    /// 툴바 **밖**에서 쓰는 원형 글래스 버튼 아이콘 스타일.
    /// `glassCircleBackground()`와 함께 써서 44pt 원과 히트 영역을 만든다.
    func glassCircleIcon(font: Font = GlassCircleStyle.iconFont) -> some View {
        self
            .font(font)
            .foregroundStyle(.white)
    }

    /// 툴바(ToolbarItem) **안**에서 쓰는 원형 글래스 버튼 아이콘 스타일.
    ///
    /// 원과 배경은 시스템이 뒤로가기 버튼과 똑같이 그려주므로 건드리지 않는다.
    /// 다만 툴바는 라벨에 준 `.font`를 무시하고 자체 크기(실측 20pt)를 쓰기 때문에,
    /// 툴바에서도 먹히는 `.imageScale`로 홈 화면 아이콘과 같은 16pt에 맞춘다.
    func glassCircleToolbarIcon() -> some View {
        self.imageScale(.medium)
    }

    /// 툴바 밖에서 쓰는 44pt 원형 리퀴드 글래스 버튼 배경.
    /// Button 또는 Menu **바깥**에 적용한다.
    ///
    /// `.buttonStyle(.glass)`는 아이콘 내용 크기에 맞춰 원이 줄어들어
    /// (실측: 사진 37pt, '...' 21pt) 뒤로가기 버튼과 크기가 맞지 않으므로 쓰지 않는다.
    ///
    /// 툴바 안에서는 이 modifier를 쓰지 말고 시스템 기본 처리에 맡길 것.
    /// (`.sharedBackgroundVisibility(.hidden)`도 함께 빼야 시스템이 44pt 원을 그린다)
    func glassCircleBackground() -> some View {
        self
            .frame(width: GlassCircleStyle.diameter, height: GlassCircleStyle.diameter)
            .contentShape(Circle()) // 터치 가능 영역 원형으로 지정
            .glassEffect(.regular.interactive(), in: Circle())
    }
}

/// 툴바 밖에서 쓰는 원형 리퀴드 글래스 버튼. 지름은 뒤로가기 버튼과 같은 44pt.
struct GlassCircleButton<Label: View>: View {
    var iconFont: Font = GlassCircleStyle.iconFont
    let action: () -> Void
    @ViewBuilder let label: () -> Label

    var body: some View {
        Button(action: action) {
            label().glassCircleIcon(font: iconFont)
        }
        .buttonStyle(.plain)
        .glassCircleBackground()
    }
}
