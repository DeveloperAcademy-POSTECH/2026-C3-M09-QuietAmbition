//
//  View+KeyboardDoneToolbar.swift
//  C3_QA
//
//  키보드 위에 '완료' 버튼을 추가해 키보드를 쉽게 내릴 수 있도록 하는 공통 모디파이어입니다.
//

import SwiftUI
import UIKit

extension View {
    /// 키보드 오른쪽 위에 '완료' 버튼을 추가합니다. 탭하면 현재 포커스를 해제해 키보드를 내립니다.
    func keyboardDoneButton() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("완료") {
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil,
                        from: nil,
                        for: nil
                    )
                }
            }
        }
    }
}
