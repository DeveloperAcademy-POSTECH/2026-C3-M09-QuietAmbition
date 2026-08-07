//
//  ToastView.swift
//  C3_QA
//
//  Created by yunseo on 7/25/26.
//

import SwiftUI

struct ToastView: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.footnote)
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.75))
            .clipShape(Capsule())
            .padding(.top, 12)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
    }
}
