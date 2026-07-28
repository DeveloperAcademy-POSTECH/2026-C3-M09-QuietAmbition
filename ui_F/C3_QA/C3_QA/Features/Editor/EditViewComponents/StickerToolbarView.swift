import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct StickerToolbarView: View {
    // 편집 캔버스에 배치된 전체 스티커
    @Binding var placedStickers: [StickerItem]

    // 현재 선택된 스티커 ID
    @Binding var selectedStickerID: UUID?
    @Binding var decorationPickerFrame: CGRect
    @Binding var stickerRowFrame: CGRect

    // 순서 변경 중인 스티커의 배열 인덱스
    @Binding var draggingItem: Int?

    @Binding var selectedDecorationStyle: CanvasDecorationStyle

    // 현재 스티커 목록의 가로 스크롤 위치
    @State private var scrollOffset: CGFloat = 0


    // 실제 ScrollView의 화면 너비
    @State private var scrollViewWidth: CGFloat = 0

    @State private var showPhotoPicker: Bool = false
    @State private var selectedPhotoItem: [PhotosPickerItem] = []

    // 스티커 변경 전 Undo 기록을 저장하는 함수
    let onWillChange: () -> Void

    let context = CIContext()

    var body: some View {
        VStack(spacing: 12) {
            decorationStylePicker
                // 장식 스타일 피커의 실제 화면 프레임 측정 (TipView 특수효과 안내 위치용)
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .global)
                } action: { newFrame in
                    decorationPickerFrame = newFrame
                }
            
            Text("스티커를 눌러서 레이아웃을 변경해보세요.")
                .font(.caption)
                .foregroundColor(.gray)

            // 스티커 썸네일을 보여주는 가로 스크롤 영역
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // 현재 존재하는 스티커 수만큼 썸네일 생성
                    ForEach(placedStickers.indices, id: \.self) { index in
                        stickerThumbnail(at: index)
                    }

                    if placedStickers.count < 9{
                        PhotosPicker(selection: $selectedPhotoItem, maxSelectionCount: (9 - placedStickers.count), matching: .images) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .foregroundStyle(.white)
                                .frame(width: 80, height: 80)
                                .background(Color.gray.opacity(0.3))
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                        }
                    }
                }
                // 스크롤 콘텐츠의 좌우 여백
                .padding(.horizontal, 16)
            }
            // 실제 ScrollView의 너비 측정
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { newWidth in
                scrollViewWidth = newWidth
            }
            // 실제 ScrollView의 가로 이동 거리 측정
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                max(geometry.contentOffset.x, 0)
            } action: { _, newOffset in
                scrollOffset = newOffset
            }
            // 스티커 목록(가로 스크롤 영역)의 실제 화면 프레임 측정 (TipView 스티커 추가 안내 위치용)
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .global)
            } action: { newFrame in
                stickerRowFrame = newFrame
            }

            // 하단 커스텀 스크롤바
            scrollIndicator
                .frame(height: 3)
                .padding(.horizontal, 16)
        }
        .onChange(of: selectedPhotoItem) { _, newValue in
            guard !newValue.isEmpty else { return }

            Task {
                var loadedDatas: [Data] = []
                for item in newValue {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        loadedDatas.append(data)
                    }
                }

                let generatedStickers = await processImagesToStickers(from: loadedDatas)

                await MainActor.run {
                    onWillChange()
                    for sticker in generatedStickers {
                        self.placedStickers.append(StickerItem(sticker: sticker))
                    }
                    self.selectedPhotoItem = []
                }
            }
        }
    }

    private var decorationStylePicker: some View {
        VStack(spacing: 8) {
            decorationStyleRow(styles: backgroundDecorationStyles)
            decorationStyleRow(styles: dateAndLocationStyles)
        }
    }

    private var backgroundDecorationStyles: [CanvasDecorationStyle] {
        CanvasDecorationStyle.allCases.filter {
            $0 != .cityText && $0 != .scrapbookDate
        }
    }

    private var dateAndLocationStyles: [CanvasDecorationStyle] {
        [.cityText, .scrapbookDate]
    }

    private func decorationStyleRow(styles: [CanvasDecorationStyle]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(styles, id: \.self) { style in
                    decorationStyleButton(for: style)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func decorationStyleButton(for style: CanvasDecorationStyle) -> some View {
        Button {
            selectedDecorationStyle = style
        } label: {
            VStack(spacing: 4) {
                Image(systemName: style.systemImageName)
                    .font(.system(size: 16, weight: .semibold))
                Text(style.title)
                    .font(.caption2.weight(.semibold))
            }
            .foregroundStyle(selectedDecorationStyle == style ? .black : .white)
            .frame(width: 58, height: 48)
            .background(selectedDecorationStyle == style ? Color.white : Color.gray.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    // 지정한 인덱스에 해당하는 스티커 썸네일 생성
    private func stickerThumbnail(at index: Int) -> some View {
        let sticker = placedStickers[index].sticker

        return Image(
            uiImage: sticker.isStroke
                ? sticker.imageWithStroke
                : sticker.imageWithoutStroke
        )
            .resizable()
            .scaledToFit()
            .frame(width: 80, height: 80)
            .contentShape(Rectangle())
            .overlay {
                // 선택된 스티커에만 파란 테두리 표시
                RoundedRectangle(cornerRadius: 15)
                    .stroke(
                        selectedStickerID == placedStickers[index].id
                            ? Color.blue
                            : Color.clear,
                        lineWidth: 3
                    )
            }
        .onTapGesture {
            if selectedStickerID == placedStickers[index].id {
                // 이미 선택된 스티커를 다시 누르면 테두리 효과 전환
                onWillChange()
                placedStickers[index].sticker.isStroke.toggle()
            } else {
                // 선택되지 않은 스티커를 누르면 선택 상태로 변경
                selectedStickerID = placedStickers[index].id
            }
        }
        .onDrag {
            // 순서 변경 전 현재 상태를 Undo 기록에 저장
            onWillChange()

            // 현재 드래그 중인 스티커 인덱스 저장
            draggingItem = index

            // DropDelegate에 전달할 인덱스 데이터
            return NSItemProvider(
                object: "\(index)" as NSString
            )
        } preview: {
            // 순서를 옮기는 동안 현재 스티커가 손가락을 따라다니도록 표시
            Image(
                uiImage: sticker.isStroke
                    ? sticker.imageWithStroke
                    : sticker.imageWithoutStroke
            )
            .resizable()
            .scaledToFit()
            .frame(width: 80, height: 80)
        }
        .onDrop(
            of: [.text],
            delegate: StickerDropDelegate(
                item: index,
                placedStickers: $placedStickers,
                draggingItem: $draggingItem
            )
        )
        .contextMenu {
            // 길게 눌렀을 때 스티커 삭제 메뉴 표시
            Button(role: .destructive) {
                onWillChange()

                let stickerID = placedStickers[index].id

                // 삭제할 스티커가 선택 상태라면 선택 해제
                if selectedStickerID == stickerID {
                    selectedStickerID = nil
                }

                // 동일한 ID를 가진 스티커 삭제
                placedStickers.removeAll {
                    $0.id == stickerID
                }
            } label: {
                Label("삭제", systemImage: "trash")
            }
        }
    }

    // 하단 커스텀 스크롤바
    private var scrollIndicator: some View {
        GeometryReader { geometry in
            // 회색 스크롤 트랙의 실제 너비
            let trackWidth = geometry.size.width

            // 썸네일 너비 + 간격 + 좌우 패딩으로 전체 콘텐츠 너비 계산
            let contentWidth =
                CGFloat(placedStickers.count) * 80
                + CGFloat(max(placedStickers.count - 1, 0)) * 12
                + 32

            // 0으로 나누는 상황을 막기 위한 최소 너비
            let visibleWidth = max(scrollViewWidth, 1)

            // 화면에 보이는 비율에 따라 흰색 바 너비 계산
            let calculatedBarWidth =
                trackWidth * visibleWidth / max(contentWidth, 1)

            // 흰색 바의 최소 너비는 40, 최대 너비는 트랙의 40%
            let barWidth = min(
                trackWidth * 0.25,
                max(40, calculatedBarWidth)
            )

            // 스크롤 가능한 전체 거리
            let scrollableWidth = max(
                contentWidth - visibleWidth,
                1
            )

            // 현재 스크롤 위치를 0~1 범위로 변환
            let progress = min(
                max(scrollOffset / scrollableWidth, 0),
                1
            )

            // 흰색 바가 이동할 수 있는 최대 거리
            let maximumBarOffset =
                trackWidth - barWidth

            ZStack(alignment: .leading) {
                // 고정된 회색 스크롤 트랙
                Capsule()
                    .fill(Color.gray.opacity(0.5))
                    .frame(
                        width: trackWidth,
                        height: 3
                    )

                // 실제 스크롤 위치에 따라 이동하는 흰색 바
                Capsule()
                    .fill(Color.white)
                    .frame(
                        width: barWidth,
                        height: 3
                    )
                    .offset(
                        x: maximumBarOffset * progress
                    )
            }
        }
    }

    private func processImagesToStickers(from datas: [Data]) async -> [Sticker] {
            await withTaskGroup(of: Sticker?.self) { group in
                for imageData in datas {
                    group.addTask {
                        await self.makeSticker(from: imageData)
                    }
                }

                var results: [Sticker] = []
                for await result in group {
                    if let sticker = result {
                        results.append(sticker)
                    }
                }
                return results
            }
        }

    private func makeSticker(from imageData: Data) async -> Sticker? {
        guard var image = CIImage(data: imageData) else {
            print("Fail to create image from selected photo")
            return nil
        }

        if let orientation = image.properties["Orientation"] as? Int32, orientation != 1 {
            image = image.oriented(forExifOrientation: orientation)
        }

        let helper = SegmentationHelper()
        let outputCIImages: [CIImage] = await withCheckedContinuation { cont in
            helper.removeBackGround(from: image) { images in
                cont.resume(returning: images)
            }
        }

        guard outputCIImages.count >= 2 else {
            print("Invalid segmentation result")
            return nil
        }

        let outputCIImage = outputCIImages[0]
        let outputStrokedCIImage = outputCIImages[1]

        guard let outputCGImage = context.createCGImage(outputCIImage, from: outputCIImage.extent),
              let outputStrokedCGImage = context.createCGImage(outputStrokedCIImage, from: outputStrokedCIImage.extent) else {
            return nil
        }

        let outputUIImage = UIImage(cgImage: outputCGImage)
        let outputStrokedUIImage = UIImage(cgImage: outputStrokedCGImage)

        return Sticker(
            imageWithStroke: outputStrokedUIImage,
            imageWithoutStroke: outputUIImage,
            isStroke: false,
            score: 0.0,
            labels: [],
            category: .decoration
        )
    }
}
