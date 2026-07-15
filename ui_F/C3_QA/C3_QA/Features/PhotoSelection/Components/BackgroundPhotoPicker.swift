//
//  SelectBackgroundPhoto.swift
//  C3_PickPhotos
//
//  Created by YoonJung Kwak on 5/30/26.
//

import SwiftUI
import PhotosUI
import CoreLocation
import ImageIO

// 사용자가 편집한 배경의 최종 상태를 담는 구조체
struct BackgroundImageState: Hashable {
    var imageData: Data?       // 원본 이미지 데이터
    var ratio: String          // 선택한 비율 (예: "9:16")
    var scale: CGFloat         // 사용자가 확대한 배율
    var offset: CGSize         // 사용자가 이동시킨 위치
    var locationName: String? = nil
}

struct BackgroundPhotoPicker: View {
    
    // 상태 구조체를 바인딩으로 받습니다.
    @Binding var backgroundState: BackgroundImageState
    
    @Binding var newImage: PhotosPickerItem?
    @Binding var currentRatio: String
    @Binding var showBasicBackgroundModal: Bool
    
    // 탭했을 때 픽커를 띄우기 위한 상태 변수
    @State private var isPickerPresented: Bool = false
    
    @State private var currentScale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var currentOffset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    let containerWidth: CGFloat = 326
    
    var backgroundImageHeight: CGFloat {
        if currentRatio == "3:4" { return 420 }
        else if currentRatio == "4:3" { return 244 }
        else if currentRatio == "9:16" { return 580 }
        else if currentRatio == "16:9" { return 184 }
        else { return 326 }
    }
    
    var body: some View {
        ZStack {
            HStack {
                VStack {
                    Text("배경")
                        .padding(.horizontal, 20)
                        .padding(.top, 7)
                        .padding(.bottom, 50)
                        .foregroundColor(Color.black)
                        .background(
                            Color.white // 상단 텍스트 배경 (화면 구성에 맞게 유지)
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                        )
                    Spacer()
                }
                
                Spacer()
                
                VStack {
                    Button {
                        self.showBasicBackgroundModal = true
                    } label: {
                        Text("기본 배경")
                            .font(.footnote)
                    }
                    .sheet(isPresented: self.$showBasicBackgroundModal) {
                        BasicBackgroundModal(
                            imageData: Binding(
                                get: { backgroundState.imageData },
                                set: { newData in
                                    backgroundState.imageData = newData
                                    backgroundState.locationName = nil
                                }
                            ),
                            showBasicBackgroundModal: $showBasicBackgroundModal
                        )
                            .presentationDetents([.fraction(0.28)])
                            .presentationBackground(Color.black.opacity(0.7))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(hue: 2.4, saturation: 0.1, brightness: 0.26, opacity: 0.6))
                    
                    Spacer()
                }
            }
//            .zIndex(1)
            
            RoundedRectangle(cornerRadius: 15)
                .frame(width: containerWidth + 8, height: backgroundImageHeight + 8)
                .foregroundStyle(.white)
                .padding(.top, 36)
            
            imageContainer
                .padding(.top, 36)
        }
        .animation(.default, value: currentRatio)
        .onAppear {
            // 화면 켤 때 기존 상태 복구
            self.currentScale = backgroundState.scale
            self.lastScale = backgroundState.scale
            self.currentOffset = backgroundState.offset
            self.lastOffset = backgroundState.offset
        }
        // 제스처가 일어날 때마다 상위 뷰의 데이터 모델에 실시간 저장
        .onChange(of: currentScale) { _, newValue in backgroundState.scale = newValue }
        .onChange(of: currentOffset) { _, newValue in backgroundState.offset = newValue }
        .onChange(of: backgroundState.imageData) { _, _ in
            // 사진 자체가 바뀌면 제스처 상태 리셋
            resetGestureState()
        }
        // 비율이 바뀔 때 제스처 리셋 및 상태 업데이트
        .onChange(of: currentRatio) { _, newValue in
            backgroundState.ratio = newValue
            resetGestureState()
        }
        // 누락되었던 로직 복구: 픽커에서 사진을 골랐을 때 Data로 변환해서 저장
        .onChange(of: newImage) { _, newValue in
            guard let newValue else { return }
            Task {
                if let data = try? await newValue.loadTransferable(type: Data.self) {
                    let locationName = await extractCityName(from: data)
                    await MainActor.run {
                        resetGestureState()
                        self.backgroundState.imageData = data
                        self.backgroundState.locationName = locationName
                    }
                }
            }
        }
    } // 누락되었던 body 닫는 중괄호 복구 완료!
    
    private func clampOffset(_ offset: CGSize, scale: CGFloat, image: UIImage) -> CGSize {
        let containerSize = CGSize(width: containerWidth, height: backgroundImageHeight)
        
        let imageRatio = image.size.width / image.size.height
        let containerRatio = containerSize.width / containerSize.height
        
        var baseImageSize = CGSize.zero
        if imageRatio > containerRatio {
            baseImageSize.height = containerSize.height
            baseImageSize.width = containerSize.height * imageRatio
        } else {
            baseImageSize.width = containerSize.width
            baseImageSize.height = containerSize.width / imageRatio
        }
        
        let scaledImageWidth = baseImageSize.width * scale
        let scaledImageHeight = baseImageSize.height * scale
        
        let maxHorizontalOffset = max((scaledImageWidth - containerSize.width) / 2, 0)
        let maxVerticalOffset = max((scaledImageHeight - containerSize.height) / 2, 0)
        
        let clampedX = min(max(offset.width, -maxHorizontalOffset), maxHorizontalOffset)
        let clampedY = min(max(offset.height, -maxVerticalOffset), maxVerticalOffset)
        
        return CGSize(width: clampedX, height: clampedY)
    }
    
    private var imageContainer: some View {
        Group {
            if let imageData = backgroundState.imageData, let uiImage = UIImage(data: imageData) {
                ZStack {
                    Color.black
                    
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: containerWidth, height: backgroundImageHeight)
                        .scaleEffect(currentScale)
                        .offset(currentOffset)
                        .gesture(
                            DragGesture(minimumDistance: 20)
                                .onChanged { value in
                                    let proposedOffset = CGSize(
                                        width: lastOffset.width + value.translation.width,
                                        height: lastOffset.height + value.translation.height
                                    )
                                    currentOffset = clampOffset(proposedOffset, scale: currentScale, image: uiImage)
                                }
                                .onEnded { _ in
                                    lastOffset = currentOffset
                                }
                        )
                        .gesture(
                            MagnificationGesture()
                                .onChanged { value in
                                    currentScale = max(lastScale * value, 1.0)
                                    currentOffset = clampOffset(currentOffset, scale: currentScale, image: uiImage)
                                }
                                .onEnded { _ in
                                    lastScale = currentScale
                                    lastOffset = currentOffset
                                }
                        )
                }
                .frame(width: containerWidth, height: backgroundImageHeight)
                .contentShape(RoundedRectangle(cornerRadius: 15))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .clipped()
                .onTapGesture {
                    isPickerPresented = true
                }
                .photosPicker(isPresented: $isPickerPresented, selection: $newImage, matching: .images)
                
            } else {
                // 이미지가 없을 때의 초기 픽커 버튼
                photoPicker
            }
        }
    }
    
    // 이미지가 없을 때 보이는 버튼용 픽커
    private var photoPicker: some View {
        PhotosPicker(selection: $newImage, matching: .images) {
            Image(systemName: "plus.circle.fill")
                .font(.largeTitle)
                .foregroundStyle(Color(hue: 0, saturation: 0, brightness: 0.88, opacity: 0.7))
                .frame(maxWidth: containerWidth, maxHeight: backgroundImageHeight)
                .background(.black)
                .clipShape(RoundedRectangle(cornerRadius: 15))
        }
    }
    
    private func resetGestureState() {
        currentScale = 1.0
        lastScale = 1.0
        currentOffset = .zero
        lastOffset = .zero
        backgroundState.scale = 1.0
        backgroundState.offset = .zero
    }

    private func extractCityName(from imageData: Data) async -> String? {
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any],
              let gps = properties[kCGImagePropertyGPSDictionary as String] as? [String: Any],
              let latitude = coordinateValue(from: gps, valueKey: kCGImagePropertyGPSLatitude, referenceKey: kCGImagePropertyGPSLatitudeRef),
              let longitude = coordinateValue(from: gps, valueKey: kCGImagePropertyGPSLongitude, referenceKey: kCGImagePropertyGPSLongitudeRef) else {
            return nil
        }

        let geocoder = CLGeocoder()
        let location = CLLocation(latitude: latitude, longitude: longitude)

        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            let placemark = placemarks.first
            return placemark?.locality ?? placemark?.administrativeArea
        } catch {
            return nil
        }
    }

    private func coordinateValue(
        from gps: [String: Any],
        valueKey: CFString,
        referenceKey: CFString
    ) -> Double? {
        let rawValue = gps[valueKey as String]
        let value: Double?
        if let doubleValue = rawValue as? Double {
            value = doubleValue
        } else if let numberValue = rawValue as? NSNumber {
            value = numberValue.doubleValue
        } else {
            value = nil
        }

        guard let value else { return nil }
        let reference = gps[referenceKey as String] as? String
        return reference == "S" || reference == "W" ? -value : value
    }
}
