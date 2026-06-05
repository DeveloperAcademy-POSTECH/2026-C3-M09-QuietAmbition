import SwiftUI

struct PrimaryNavigationButton<Destination: View>: View {
    let title: String
    let destination: () -> Destination

    var body: some View {
        NavigationLink {
            destination()
        } label: {
            Text(title)
                .font(.title3)
                .bold()
                .foregroundStyle(.black)
                .frame(width: 346, height: 53)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 30))
        }
        .buttonStyle(.plain)
    }
}
