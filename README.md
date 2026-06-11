<br/>

<table>
  <tr>
    <td width="52%" align="center">
      <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example1.imageset/example1.jpeg" width="360" alt="하루 한 장 cover image"/>
    </td>
    <td width="48%">
      <br/>
      <p align="right"><sub>one day, one frame</sub></p>
      <h1 align="right">하루 한 장</h1>
      <p align="right">
        오늘의 사진들이 흩어지기 전에,<br/>
        가장 선명한 감정만 남겨<br/>
        한 장의 이미지로 완성합니다.
      </p>
      <p align="right">
        <b>사진 다이어리</b><br/>
        <b>자동 스티커 생성</b><br/>
        <b>감성 레이아웃 편집</b>
      </p>
      <p align="right">
        <img src="https://img.shields.io/badge/Swift-FA7343?style=flat-square&logo=Swift&logoColor=white"/>
        <img src="https://img.shields.io/badge/SwiftUI-0D96F6?style=flat-square&logo=swift&logoColor=white"/>
        <br/>
        <img src="https://img.shields.io/badge/iOS-000000?style=flat-square&logo=apple&logoColor=white"/>
        <img src="https://img.shields.io/badge/CoreML-FF9F0A?style=flat-square&logo=apple&logoColor=white"/>
        <img src="https://img.shields.io/badge/Vision-34C759?style=flat-square&logo=apple&logoColor=white"/>
      </p>
    </td>
  </tr>
</table>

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
      <td width="35%" align="left" valign="top">
        <br/><br/>
        <sub>Frame 01</sub><br/>
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example1.imageset/example1.jpeg" width="185"/>
      </td>
      <td width="30%" align="center" valign="top">
        <sub>Frame 02</sub><br/>
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example2.imageset/example2.jpeg" width="280"/>
      </td>
      <td width="35%" align="right" valign="bottom">
        <br/><br/><br/><br/>
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example3.imageset/example3.jpeg" width="205"/><br/>
        <sub>Frame 03</sub>
      </td>
    </tr>
  </table>

</div>

<br/>

<div align="center">
  <sub>
    ───────────────────────  오늘의 조각들이 하나의 장면으로 놓이는 벽  ───────────────────────
  </sub>
</div>

<br/>

## :art: Visual Moodboard

<div align="center">

  <table>
    <tr>
      <td width="45%" align="right" valign="middle">
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/reference1.imageset/reference1%203.png" width="300"/><br/>
        <sub>Composition</sub>
      </td>
      <td width="10%" align="center">
        <sub>+</sub>
      </td>
      <td width="45%" align="left" valign="middle">
        <br/><br/>
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/reference2.imageset/reference2%204.png" width="190"/><br/>
        <sub>Texture</sub>
      </td>
    </tr>
    <tr>
      <td colspan="3" align="center">
        <br/>
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/reference3.imageset/reference3%201.png" width="245"/><br/>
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

<table>
  <tr>
    <td width="25%" valign="top">
      <h3>01</h3>
      <b>:camera: Collect</b><br/>
      <sub>배경 사진과 스티커 사진을 고릅니다.</sub>
    </td>
    <td width="25%" valign="top">
      <br/><br/>
      <h3>02</h3>
      <b>:scissors: Cut out</b><br/>
      <sub>Vision으로 배경을 제거합니다.</sub>
    </td>
    <td width="25%" valign="top">
      <h3>03</h3>
      <b>:brain: Curate</b><br/>
      <sub>Core ML이 이미지의 역할을 분류합니다.</sub>
    </td>
    <td width="25%" valign="top">
      <br/>
      <h3>04</h3>
      <b>:triangular_ruler: Compose</b><br/>
      <sub>3가지 레이아웃을 제안합니다.</sub>
    </td>
  </tr>
  <tr>
    <td width="25%" valign="top">
      <br/>
      <h3>05</h3>
      <b>:pencil2: Touch</b><br/>
      <sub>스티커 위치, 크기, 회전을 조정합니다.</sub>
    </td>
    <td width="25%" valign="top">
      <h3>06</h3>
      <b>:memo: Write</b><br/>
      <sub>오늘의 짧은 기록을 더합니다.</sub>
    </td>
    <td width="25%" valign="top">
      <br/><br/>
      <h3>07</h3>
      <b>:floppy_disk: Archive</b><br/>
      <sub>완성한 하루를 저장합니다.</sub>
    </td>
    <td width="25%" valign="top">
      <h3>08</h3>
      <b>:paperclip: Share</b><br/>
      <sub>한 장의 기억을 공유합니다.</sub>
    </td>
  </tr>
</table>

<br/>

## :hammer_and_wrench: 제작 과정

```mermaid
flowchart TB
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

  <table>
    <tr>
      <td align="right" width="45%">
        <h3>하루를 꺼내 보는</h3>
        <p><sub>오늘의 기억이 흩어지기 전에</sub></p>
      </td>
      <td align="center" width="10%">
        <img src="./C3_QA/C3_QA/Resources/Assets.xcassets/example2.imageset/example2.jpeg" width="160" alt="하루 한 장 closing image"/>
      </td>
      <td align="left" width="45%">
        <h3>가장 조용한 방식</h3>
        <p><sub>하루 한 장</sub></p>
      </td>
    </tr>
  </table>

</div>
