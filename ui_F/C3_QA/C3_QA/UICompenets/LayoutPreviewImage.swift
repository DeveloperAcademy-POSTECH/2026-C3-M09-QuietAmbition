import SwiftUI

struct LayoutPreviewImage: View {
    let imageName: String

    var body: some View {
        Image(imageName)
            .resizable()
            .aspectRatio(3/4, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
