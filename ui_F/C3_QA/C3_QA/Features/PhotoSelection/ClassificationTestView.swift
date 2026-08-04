import SwiftUI

struct ClassificationTestView: View {
    @Binding var stickers: [Sticker]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Classification Test")
                    .font(.title)
                    .foregroundStyle(.white)
                    .padding(.top, 16)

                ForEach(stickers.indices, id: \.self) { index in
                    let sticker = stickers[index]
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sticker #\(index)")
                            .font(.headline)
                            .foregroundStyle(.white)

                        Image(uiImage: sticker.imageWithoutStroke)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 200)

                        Text(String(format: "Score: %.2f", sticker.score))
                            .foregroundStyle(.white)

                        Text("Category: \(categoryName(for: sticker.category))")
                            .foregroundStyle(.white)

                        Text(labelsText(for: sticker.labels))
                            .foregroundStyle(.white)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
                    .padding(.horizontal, 16)
                }
            }
        }
        .background(Color.appBackground)
    }

    private func categoryName(for category: Sticker.StickerCategory) -> String {
        switch category {
        case .main: return "main"
        case .sub: return "sub"
        case .decoration: return "decoration"
        }
    }

    private func name(for label: Sticker.StickerLabel) -> String {
        switch label {
        case .people: return "people"
        case .animal: return "animal"
        case .food: return "food"
        case .drink: return "drink"
        case .other: return "other"
        }
    }

    private func labelsText(for labels: Set<Sticker.StickerLabel>) -> String {
        if labels.isEmpty {
            return "Labels: (none)"
        }
        let names = labels.map { name(for: $0) }.sorted().joined(separator: ", ")
        return "Labels: \(names)"
    }
}

#Preview {
    ClassificationTestView(stickers: .constant([]))
}
