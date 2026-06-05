//
//  SegmentationHelper.swift
//  C3_QA
//
//  Created by YoonJung Kwak on 6/3/26.
//

import Foundation
import CoreImage
import Vision

class SegmentationHelper {
    func removeBackGround(from image: CIImage, completion: @escaping ([CIImage]) -> Void) {
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(ciImage: image)
        
        DispatchQueue(label: "EffectProcessing").async {
            do {
                try handler.perform([request])
            } catch {
                print("Fail to perform vision request")
                completion([])
                return
            }
            
            guard let result = request.results?.first else {
                print("No subject observations found, Return original one")
                completion([image])
                return
            }
            
            var segmentedImages: [CIImage] = []
            
            do {
                let maskedImage = try result.generateMaskedImage(ofInstances: result.allInstances, from: handler, croppedToInstancesExtent: false)
                
                let ciImage = CIImage(cvPixelBuffer: maskedImage)
                
                let imageWidth = ciImage.extent.width
                let dynamicThickness = Float(imageWidth * 0.025)
                
                guard let strokedImage = self.applyStroke(to: ciImage, thickness: dynamicThickness, color: .white) else {
                    completion([ciImage])
                    return
                }
                
                let targetSize: CGFloat = 500.0

                let currentSize = strokedImage.extent.size
                let maxDimension = max(currentSize.width, currentSize.height)

                let scale = targetSize / maxDimension

                let resizedCiImage = ciImage.applyingFilter("CILanczosScaleTransform", parameters: [
                    kCIInputScaleKey: scale
                ])
                
                let resizedStrokedImage = strokedImage.applyingFilter("CILanczosScaleTransform", parameters: [
                    kCIInputScaleKey: scale
                ])
                
                segmentedImages.append(resizedCiImage)
                segmentedImages.append(resizedStrokedImage)
                
                completion(segmentedImages)
            } catch {
                print("Failed to generate masked image")
                completion([])
            }
        }
    }
    
    private func applyStroke(to image: CIImage, thickness: Float, color: CIColor) -> CIImage? {
        // 이미지의 알파(투명도) 채널 추출
        guard let alphaMask = CIFilter(name: "CIColorMatrix", parameters: [
            kCIInputImageKey: image,
            "inputRVector": CIVector(x: 0, y: 0, z: 0, w: 0),
            "inputGVector": CIVector(x: 0, y: 0, z: 0, w: 0),
            "inputBVector": CIVector(x: 0, y: 0, z: 0, w: 0),
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1) // 알파 채널만 1로 유지
        ])?.outputImage else { return nil }
        
        // 마스크 영역 확장
        guard let expandedMask = CIFilter(name: "CIMorphologyRectangleMaximum", parameters: [
            kCIInputImageKey: alphaMask,
            "inputWidth": thickness, // 윤곽선 두께 (가로)
            "inputHeight": thickness // 윤곽선 두께 (세로)
        ])?.outputImage else { return nil }
        
        // 투명한 배경 이미지 생성
        let transparentBG = CIImage(color: CIColor.clear).cropped(to: image.extent)
        
        // 배경 이미지 위에 색상을 채운 윤곽선 합성
        guard let coloredOutline = CIFilter(name: "CIBlendWithAlphaMask", parameters: [
            kCIInputImageKey: CIImage(color: color).cropped(to: expandedMask.extent),
            kCIInputBackgroundImageKey: transparentBG,
            kCIInputMaskImageKey: expandedMask
        ])?.outputImage else { return nil }
        
        // 이미지 + 윤곽선 합성
        return image.applyingFilter("CISourceOverCompositing", parameters: [
            kCIInputBackgroundImageKey: coloredOutline
        ])
    }
}
