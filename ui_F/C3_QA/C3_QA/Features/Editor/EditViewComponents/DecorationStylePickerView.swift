import SwiftUI

/// 편집 화면의 정보 표시 및 배경 꾸미기 옵션을 선택하는 컴포넌트입니다.
struct DecorationStylePickerView: View {
    @Binding var selectedDecorationStyle: CanvasDecorationStyle
    @Binding var selectedInformationStyles: Set<CanvasDecorationStyle>

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            pickerSection(
                title: "정보 표시",
                guide: "드래그로 이동하고 두 손가락으로 크기를 조절해요",
                styles: informationStyles,
                allowsMultipleSelection: true
            )

            pickerSection(
                title: "배경 꾸미기",
                guide: "한 가지 스타일을 선택해 사진을 꾸며보세요",
                styles: backgroundDecorationStyles,
                allowsMultipleSelection: false
            )
        }
    }

    private var informationStyles: [CanvasDecorationStyle] {
        [.cityText, .scrapbookDate]
    }

    private var backgroundDecorationStyles: [CanvasDecorationStyle] {
        CanvasDecorationStyle.allCases.filter {
            $0 != .cityText && $0 != .scrapbookDate
        }
    }

    private func pickerSection(
        title: String,
        guide: String,
        styles: [CanvasDecorationStyle],
        allowsMultipleSelection: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                Text(guide)
                    .font(.caption2)
                    .foregroundStyle(.gray)
            }
            .padding(.horizontal, 16)

            styleRow(
                styles: styles,
                allowsMultipleSelection: allowsMultipleSelection
            )
        }
    }

    private func styleRow(
        styles: [CanvasDecorationStyle],
        allowsMultipleSelection: Bool
    ) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(styles, id: \.self) { style in
                    styleButton(
                        for: style,
                        allowsMultipleSelection: allowsMultipleSelection
                    )
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func styleButton(
        for style: CanvasDecorationStyle,
        allowsMultipleSelection: Bool
    ) -> some View {
        let isSelected = allowsMultipleSelection
            ? selectedInformationStyles.contains(style)
            : selectedDecorationStyle == style
        let buttonWidth: CGFloat = switch style {
        case .afternoonLabel: 86
        case .goodMorningLabel: 74
        default: 58
        }

        return Button {
            updateSelection(
                of: style,
                isSelected: isSelected,
                allowsMultipleSelection: allowsMultipleSelection
            )
        } label: {
            VStack(spacing: 4) {
                Image(systemName: style.systemImageName)
                    .font(.system(size: 16, weight: .semibold))

                Text(style.title)
                    .font(.caption2.weight(.semibold))
            }
            .foregroundStyle(isSelected ? .black : .white)
            .frame(width: buttonWidth, height: 48)
            .background(isSelected ? Color.white : Color.gray.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func updateSelection(
        of style: CanvasDecorationStyle,
        isSelected: Bool,
        allowsMultipleSelection: Bool
    ) {
        if allowsMultipleSelection {
            if isSelected {
                selectedInformationStyles.remove(style)
            } else {
                selectedInformationStyles.insert(style)
            }
        } else {
            selectedDecorationStyle = style
        }
    }
}
