# 하루한장 Xcode 서명 설정

이 프로젝트는 Git 머지나 pull 때 개발자별 Team ID가 충돌하지 않도록 Debug 서명을 로컬 설정으로 분리합니다.

## 공식 개발자 팀을 사용할 수 있는 경우

별도 설정이 필요하지 않습니다. 프로젝트의 기본값을 사용합니다.

- Team ID: `QF62GD89Z2`
- Bundle ID: `com.haruhanjang`

Xcode의 `Settings > Accounts`에 공식 팀으로 초대받은 Apple 계정이 로그인되어 있어야 합니다.

## 개인 팀으로 실제 기기에서 테스트하는 경우

clone한 저장소에서 최초 한 번만 다음 파일을 복사합니다.

```sh
cp ui_F/C3_QA/Config/LocalSigning.xcconfig.example ui_F/C3_QA/Config/LocalSigning.xcconfig
```

`LocalSigning.xcconfig`를 열어 다음 두 값을 본인의 값으로 변경합니다.

```text
DEVELOPMENT_TEAM = 본인의_10자리_TEAM_ID
PRODUCT_BUNDLE_IDENTIFIER = com.본인식별자.haruhanjang.dev
```

개인 Bundle ID는 다른 개발자가 사용하지 않는 고유한 값이어야 합니다. 이 파일은 Git에서 제외되므로 이후 pull과 merge로 변경되거나 다른 팀원에게 공유되지 않습니다.

## 시뮬레이터만 사용하는 경우

별도 개인 서명 설정이 필요하지 않습니다. 기본 Debug 설정으로 실행할 수 있습니다.

## App Store 업로드

Archive는 반드시 Release 구성으로 만들고 다음 값을 확인합니다.

```text
DEVELOPMENT_TEAM = QF62GD89Z2
PRODUCT_BUNDLE_IDENTIFIER = com.haruhanjang
```

개인 팀으로 Archive하거나 App Store에 업로드하지 마세요. `Potential Loss of Keychain Access`처럼 기존 출시 앱과 서명 접두사가 다르다는 경고가 발생할 수 있습니다.

## 금지 사항

- Xcode의 Team 선택 결과로 `project.pbxproj`에 개인 Team ID를 커밋하지 않습니다.
- `project.pbxproj` 전체를 `.gitignore`에 추가하지 않습니다.
- `git update-index --skip-worktree`로 `project.pbxproj`를 숨기지 않습니다.
