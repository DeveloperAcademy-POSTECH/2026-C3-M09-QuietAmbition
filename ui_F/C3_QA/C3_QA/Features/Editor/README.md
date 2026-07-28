Editor 폴더에 있는 부분

<View>
- 로딩화면 : LoadingView
- 로딩 화면 이후 사진 레이아웃 선택하는 view : LayoutSelect 
- 스티커 편집 할 수 있는 화면 : EditView
- 오늘의 한마디 입력할 수 있는 화면 : LayoutText
- 공유하기, 저장할 수 있는 뷰 : DetailView

LayoutEngine 폴더 <실제 어떤 연산으로 레이아웃에 배치가 되는지>
MediumLayoutPlacement : 4-6장 스티커에 따라 배치하는 로직 
그 외에는 신경 안 써도 됩니다 하지만 참고하고 싶다면 
LayoutOptionPreview : 배치한 사진 프리뷰 보여주는 뷰 
LayoutPreviewResult, LayoutStickerPlacement : MediumLayoutPlacement 정의가 어떻게 되는지 분리해놓은 ID카드라고 생각하면 될 거 같아요 

StickerLayouts <실제 레이아웃 배치하는 장소>
small -> 1-3장 배치
Medium -> 4-6장 배치 (이때 이리가 담당했어서 medium은 layoutEngine에 따로 빠져 있음, 그 외의 폴더는 코우가 생성하고 같이 수정함)
Large -> 7-9장 배치

