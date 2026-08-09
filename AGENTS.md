# Repository Instructions

## Active app

- The App Store app is `ui_F/C3_QA/C3_QA.xcodeproj`.
- Its production bundle identifier is `com.haruhanjang`.
- Its production Apple Developer Team ID is `QF62GD89Z2`.

## Code-signing rules

Apply these rules before building or changing the Xcode project:

1. Never replace the Release `DEVELOPMENT_TEAM` or `PRODUCT_BUNDLE_IDENTIFIER` with a personal value.
2. Never commit a developer-specific Team ID or bundle identifier to `project.pbxproj`.
3. Debug signing overrides belong only in `ui_F/C3_QA/Config/LocalSigning.xcconfig`.
4. `LocalSigning.xcconfig` is intentionally ignored by Git. Do not force-add it.
5. If a developer needs personal-device signing and the local file is missing, follow `SIGNING.md`; do not guess their Team ID.
6. App Store archives must use Team ID `QF62GD89Z2` and bundle identifier `com.haruhanjang`.
7. After signing-related edits, verify both Debug and Release settings with `xcodebuild -showBuildSettings`.

## Repository hygiene

- Do not ignore or mark `project.pbxproj` as `skip-worktree`; legitimate project structure changes must remain shareable.
- Do not commit `xcuserdata` or local provisioning profiles.
