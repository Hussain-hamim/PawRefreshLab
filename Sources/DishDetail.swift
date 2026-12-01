import SwiftUI

struct Dish {
    let name: String
    let art: String
    let price: String
    let rating: String
    let detail: String

    @ViewBuilder var artwork: some View {
        if let image = UIImage(named: art) {
            Image(uiImage: image).resizable().scaledToFit().blendMode(.multiply)
        } else {
            GeometryReader { geometry in
                Text(art).font(.system(size: geometry.size.height * 0.67))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

struct DishDetail: View {
    let item: Dish
    let saved: Bool
    let favorite: () -> Void
    let dismiss: () -> Void
    @State private var open = false
    @State private var closing = false
    @Environment(\.accessibilityReduceMotion) private var reduced

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(open ? 0.28 : 0)
                .ignoresSafeArea().onTapGesture { close() }
                .animation(.easeOut(duration: 0.24), value: open)
            VStack(alignment: .leading, spacing: 18) {
                ZStack(alignment: .topTrailing) {
                    item.artwork.padding(22)
                        .frame(maxWidth: .infinity).frame(height: 190)
                        .background(Color(white: 0.97), in: RoundedRectangle(cornerRadius: 24))
                        .modifier(stage(1))
                    Button(action: close) {
                        Image(systemName: "xmark").frame(width: 44, height: 44)
                            .background(.white, in: Circle())
                    }.padding(8).accessibilityLabel("Close dish details")
                }
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text(item.name).font(.title.bold())
                        Spacer()
                        Label(item.rating, systemImage: "star.fill")
                            .foregroundStyle(.orange).font(.subheadline.bold())
                    }
                    Text(item.detail).font(.body).foregroundStyle(.secondary)
                }.modifier(stage(2))
                HStack {
                    Text(item.price).font(.title2.bold())
                    Spacer()
                    Button(action: favorite) {
                        Label(saved ? "Saved" : "Save dish", systemImage: saved ? "heart.fill" : "heart")
                            .padding(.horizontal, 18).frame(height: 46)
                            .foregroundStyle(.white).background(.black, in: Capsule())
                    }
                }.modifier(stage(3))
            }
            .buttonStyle(.plain).padding(18)
            .background(.white, in: RoundedRectangle(cornerRadius: 32))
            .padding(12)
            .modifier(stage(0))
        }
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { close() }
        .onAppear { open = true }
    }

    private func stage(_ index: Int) -> DetailStage {
        DetailStage(open: open, index: index, reduced: reduced)
    }

    private func close() {
        guard !closing else { return }
        closing = true
        open = false
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(reduced ? 150 : 480))
            dismiss()
        }
    }
}

private struct DetailStage: ViewModifier {
    let open: Bool
    let index: Int
    let reduced: Bool

    func body(content: Content) -> some View {
        content
            .offset(y: open || reduced ? 0 : (index == 0 ? 95 : 22))
            .opacity(open ? 1 : 0)
            .animation(reduced ? .easeOut(duration: 0.14) :
                .spring(duration: open ? 0.50 : 0.32, bounce: open ? 0.24 : 0.08)
                    .delay(Double(open ? index : 3 - index) * 0.045), value: open)
    }
}
