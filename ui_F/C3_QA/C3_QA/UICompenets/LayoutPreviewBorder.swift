import SwiftUI

struct LayoutPreviewBorder: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .stroke(Color.white, lineWidth: 5)
            .aspectRatio(3/4, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
    }
}
