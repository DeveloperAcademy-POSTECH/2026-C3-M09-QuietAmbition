# 하루 한 장

> 하루 동안 찍은 사진을 고르면 자동으로 스티커를 만들고, 오늘을 기억할 한 장의 사진 다이어리로 완성하는 iOS 앱입니다.

<p align="center">
  <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example1.imageset/example1.jpeg" width="240" alt="하루 한 장 예시 이미지"/>
</p>

![Swift](https://img.shields.io/badge/Swift-FA7343?style=flat&logo=Swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0D96F6?style=flat&logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=flat&logo=apple&logoColor=white)
![SwiftData](https://img.shields.io/badge/SwiftData-111111?style=flat&logo=apple&logoColor=white)
![CoreML](https://img.shields.io/badge/CoreML-FF9F0A?style=flat&logo=apple&logoColor=white)
![Vision](https://img.shields.io/badge/Vision-34C759?style=flat&logo=apple&logoColor=white)

## :iphone: Project/App Name

**하루 한 장**

오늘의 배경 사진과 스티커 사진을 선택하면, 앱이 스티커 배경을 제거하고 사진의 중요도를 분류해 자동 레이아웃을 제안합니다. 사용자는 마음에 드는 배치를 고르고 직접 편집한 뒤, 짧은 기록과 함께 하루의 이미지를 저장하거나 공유할 수 있습니다.

## :fireworks: Screenshots

| Sample 1 | Sample 2 | Sample 3 |
| --- | --- | --- |
| <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example1.imageset/example1.jpeg" width="220"/> | <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example2.imageset/example2.jpeg" width="220"/> | <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example3.imageset/example3.jpeg" width="220"/> |

| Reference 1 | Reference 2 | Reference 3 |
| --- | --- | --- |
| <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/reference1.imageset/reference1%203.png" width="220"/> | <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/reference2.imageset/reference2%204.png" width="220"/> | <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/reference3.imageset/reference3%201.png" width="220"/> |

## :framed_picture: Demo

- [Onboarding demo 1](./C3_QA/C3_QA/Resources/Videos/onboarding_edit1.mp4)
- [Onboarding demo 2](./C3_QA/C3_QA/Resources/Videos/onboarding_edit2.mp4)

## :pushpin: Features

- **사진 기반 하루 기록 생성**: 배경 사진과 최대 9장의 스티커 사진을 골라 오늘의 한 장을 만듭니다.
- **스티커 자동 생성**: Vision 기반 이미지 세그멘테이션으로 선택한 사진의 배경을 제거해 스티커처럼 활용합니다.
- **Core ML 스티커 분류**: `DrinkClassifier` 모델을 사용해 스티커의 점수와 카테고리를 계산하고, 메인/서브/장식 요소로 배치합니다.
- **비율 선택**: 1:1, 3:4, 4:3, 9:16, 16:9 등 원하는 이미지 비율에 맞게 결과물을 구성합니다.
- **자동 레이아웃 추천**: 선택한 사진과 스티커 개수에 맞춰 3가지 레이아웃 미리보기를 제공합니다.
- **직접 편집**: 스티커 위치, 크기, 회전을 조정하고 undo/redo로 편집 흐름을 관리할 수 있습니다.
- **기록 작성**: 완성한 이미지에 짧은 일기 텍스트를 함께 남길 수 있습니다.
- **저장 및 공유**: 완성 이미지를 사진 앨범에 저장하거나 iOS 공유 기능으로 내보낼 수 있습니다.
- **지난 기록 모아보기**: SwiftData에 저장된 하루 한 장을 날짜별 컬렉션으로 다시 확인할 수 있습니다.

## :sparkles: Skills & Tech Stack

### App

<img src="https://img.shields.io/badge/Swift-FA7343?style=flat&logo=Swift&logoColor=white"/>
<img src="https://img.shields.io/badge/SwiftUI-0D96F6?style=flat&logo=swift&logoColor=white"/>
<img src="https://img.shields.io/badge/iOS-000000?style=flat&logo=apple&logoColor=white"/>
<img src="https://img.shields.io/badge/Xcode-147EFB?style=flat&logo=xcode&logoColor=white"/>

### Data & Media

<img src="https://img.shields.io/badge/SwiftData-111111?style=flat&logo=apple&logoColor=white"/>
<img src="https://img.shields.io/badge/PhotosUI-5856D6?style=flat&logo=apple&logoColor=white"/>
<img src="https://img.shields.io/badge/Core_Image-5AC8FA?style=flat&logo=apple&logoColor=white"/>

### ML

<img src="https://img.shields.io/badge/CoreML-FF9F0A?style=flat&logo=apple&logoColor=white"/>
<img src="https://img.shields.io/badge/Vision-34C759?style=flat&logo=apple&logoColor=white"/>

## :open_file_folder: Project Structure

```text
C3_QA/
├── C3_QA/
│   ├── App/                    # App entry point
│   ├── Features/
│   │   ├── Onboarding/         # First launch onboarding
│   │   ├── Home/               # Home and navigation route
│   │   ├── PhotoSelection/     # Background/sticker photo selection
│   │   ├── Classification/     # Core ML sticker classifier
│   │   ├── Editor/             # Layout selection, text, editing, result
│   │   └── DailyCollection/    # Saved diary collection
│   ├── Resources/              # Assets, videos, fonts
│   └── UICompenets/            # Shared UI components
└── C3_QA.xcodeproj
```

## :rocket: Getting Started

1. `C3_QA/C3_QA.xcodeproj`를 Xcode에서 엽니다.
2. iOS Simulator 또는 실제 iPhone 기기를 선택합니다.
3. `C3_QA` scheme을 실행합니다.

## :people_hugging: Authors

- @unsistty
- Sunghyun Kim
- YoonJung Kwak
- yunseo
- @bino
- @elin
- @ellie
- @iri
- @kou
- @mulgae
