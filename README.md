<div align="center">

  <br/>

  <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example1.imageset/example1.jpeg" width="310" alt="하루 한 장 cover image"/>

  <h1>하루 한 장</h1>

  <p>
    <sub>one day, one frame</sub>
  </p>

  <p>
    오늘의 사진들이 흩어지기 전에,<br/>
    가장 선명한 감정만 남겨 한 장의 이미지로 완성합니다.
  </p>

  <p>
    <img src="https://img.shields.io/badge/Swift-FA7343?style=for-the-badge&logo=Swift&logoColor=white"/>
    <img src="https://img.shields.io/badge/SwiftUI-0D96F6?style=for-the-badge&logo=swift&logoColor=white"/>
    <img src="https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white"/>
    <img src="https://img.shields.io/badge/CoreML-FF9F0A?style=for-the-badge&logo=apple&logoColor=white"/>
    <img src="https://img.shields.io/badge/Vision-34C759?style=for-the-badge&logo=apple&logoColor=white"/>
  </p>

  <br/>

  <p>
    <b>사진 다이어리</b> · <b>자동 스티커 생성</b> · <b>감성 레이아웃 편집</b>
  </p>

</div>

<br/>

---

<br/>

## :iphone: 작품 소개

> "하루를 설명하는 대신, 하루를 바라볼 수 있게."

**하루 한 장**은 하루 동안 찍은 사진을 재료로 삼아, 사용자의 오늘을 하나의 시각적 기록으로 완성하는 iOS 사진 다이어리 앱입니다.

배경 사진은 하루의 무대가 되고, 선택한 사진들은 배경이 지워진 스티커가 됩니다. 앱은 Core ML과 Vision을 통해 이미지 속 요소를 분리하고 분류한 뒤, 오늘의 분위기에 어울리는 레이아웃을 제안합니다. 사용자는 그 위에 직접 위치와 크기, 회전, 기록 텍스트를 더해 자신만의 한 장을 완성합니다.

이 앱이 남기고 싶은 것은 많은 사진이 아니라, 다시 보았을 때 그날의 공기까지 떠오르는 **하나의 장면**입니다.

<br/>

## :framed_picture: Gallery

<div align="center">

  <table>
    <tr>
      <td align="center">
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example1.imageset/example1.jpeg" width="230"/><br/>
        <sub>Frame 01</sub>
      </td>
      <td align="center">
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example2.imageset/example2.jpeg" width="230"/><br/>
        <sub>Frame 02</sub>
      </td>
      <td align="center">
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example3.imageset/example3.jpeg" width="230"/><br/>
        <sub>Frame 03</sub>
      </td>
    </tr>
  </table>

</div>

<br/>

## :art: Visual Moodboard

<div align="center">

  <table>
    <tr>
      <td align="center">
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/reference1.imageset/reference1%203.png" width="230"/><br/>
        <sub>Composition</sub>
      </td>
      <td align="center">
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/reference2.imageset/reference2%204.png" width="230"/><br/>
        <sub>Texture</sub>
      </td>
      <td align="center">
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/reference3.imageset/reference3%201.png" width="230"/><br/>
        <sub>Memory</sub>
      </td>
    </tr>
  </table>

</div>

<br/>

## :movie_camera: Demo

| Scene | Preview |
| --- | --- |
| Onboarding 01 | [Watch the motion](./C3_QA/C3_QA/Resources/Videos/onboarding_edit1.mp4) |
| Onboarding 02 | [Watch the motion](./C3_QA/C3_QA/Resources/Videos/onboarding_edit2.mp4) |

<br/>

## :sparkles: 핵심 경험

| Moment | Experience |
| --- | --- |
| :camera: Collect | 배경 사진과 최대 9장의 스티커 사진을 선택해 오늘의 재료를 모읍니다. |
| :scissors: Cut out | Vision 기반 세그멘테이션으로 사진의 배경을 제거해 스티커를 만듭니다. |
| :brain: Curate | Core ML 모델이 스티커의 중요도를 계산하고 메인/서브/장식 요소로 분류합니다. |
| :triangular_ruler: Compose | 사진 수와 비율에 맞춰 3가지 레이아웃을 제안합니다. |
| :pencil2: Touch | 스티커 위치, 크기, 회전을 직접 조정하고 undo/redo로 편집합니다. |
| :memo: Write | 완성된 이미지 위에 오늘의 기록을 짧게 남깁니다. |
| :floppy_disk: Archive | 완성한 하루를 사진 앨범과 앱 컬렉션에 저장합니다. |
| :paperclip: Share | iOS 공유 기능으로 오늘의 한 장을 다른 사람에게 건넵니다. |

<br/>

## :hammer_and_wrench: 제작 과정

```mermaid
flowchart LR
    A["사진 선택"] --> B["배경 제거"]
    B --> C["스티커 분류"]
    C --> D["레이아웃 생성"]
    D --> E["사용자 편집"]
    E --> F["기록 작성"]
    F --> G["저장 및 공유"]
```

<br/>

## :gem: Skills & Tech Stack

### Interface

<p>
  <img src="https://img.shields.io/badge/Swift-FA7343?style=flat&logo=Swift&logoColor=white"/>
  <img src="https://img.shields.io/badge/SwiftUI-0D96F6?style=flat&logo=swift&logoColor=white"/>
  <img src="https://img.shields.io/badge/iOS-000000?style=flat&logo=apple&logoColor=white"/>
  <img src="https://img.shields.io/badge/Xcode-147EFB?style=flat&logo=xcode&logoColor=white"/>
</p>

### Media & Memory

<p>
  <img src="https://img.shields.io/badge/PhotosUI-5856D6?style=flat&logo=apple&logoColor=white"/>
  <img src="https://img.shields.io/badge/Core_Image-5AC8FA?style=flat&logo=apple&logoColor=white"/>
  <img src="https://img.shields.io/badge/SwiftData-111111?style=flat&logo=apple&logoColor=white"/>
</p>

### Intelligence

<p>
  <img src="https://img.shields.io/badge/CoreML-FF9F0A?style=flat&logo=apple&logoColor=white"/>
  <img src="https://img.shields.io/badge/Vision-34C759?style=flat&logo=apple&logoColor=white"/>
</p>

<br/>

## :open_file_folder: Archive Map

```text
C3_QA/
├── C3_QA/
│   ├── App/                    # 앱의 시작점
│   ├── Features/
│   │   ├── Onboarding/         # 첫 감상 경험
│   │   ├── Home/               # 오늘과 지난 기록의 입구
│   │   ├── PhotoSelection/     # 배경과 스티커 사진 선택
│   │   ├── Classification/     # Core ML 기반 스티커 분류
│   │   ├── Editor/             # 레이아웃, 기록, 편집, 완성
│   │   └── DailyCollection/    # 완성된 하루들의 컬렉션
│   ├── Resources/              # 이미지, 영상, 폰트
│   └── UICompenets/            # 공통 UI 요소
└── C3_QA.xcodeproj
```

<br/>

## :rocket: Installation

1. `C3_QA/C3_QA.xcodeproj`를 Xcode에서 엽니다.
2. iOS Simulator 또는 실제 iPhone 기기를 선택합니다.
3. `C3_QA` scheme을 실행합니다.
4. 온보딩을 지나, 오늘의 사진들로 첫 번째 작품을 만듭니다.

<br/>

## :people_hugging: Artists

| Name | GitHub |
| --- | --- |
| unsistty | @unsistty |
| Sunghyun Kim |  |
| YoonJung Kwak |  |
| yunseo |  |
| bino | @bino |
| elin | @elin |
| ellie | @ellie |
| iri | @iri |
| kou | @kou |
| mulgae | @mulgae |

<br/>

---

<br/>

<div align="center">

  <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example2.imageset/example2.jpeg" width="190" alt="하루 한 장 closing image"/>

  <h3>하루를 꺼내 보는 가장 조용한 방식</h3>

  <p>
    <sub>오늘의 기억이 흩어지기 전에, 하루 한 장.</sub>
  </p>

</div>
