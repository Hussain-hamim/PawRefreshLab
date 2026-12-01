import SwiftUI

@main
struct PawRefreshLab: App {
    var body: some Scene {
        WindowGroup { RefreshDemo().preferredColorScheme(.light) }
    }
}

struct RefreshDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @GestureState private var pull: CGFloat = 0
    @State private var started: Date?
    @State private var initialDrop: CGFloat = 0

    private let paper = Color(white: 240.0 / 255.0)
    private let ink = Color(white: 0.08)
    private let portfolio = URL(string: "https://www.hussainhamim.xyz/")!
    private let threshold: CGFloat = 78

    private enum Tab { case menu, saved, orders, profile }
    @State private var selectedTab = Tab.menu

    @State private var selectedDish: Dish?
    @State private var showingCities = false
    @AppStorage("deliveryCity") private var city = "Khost City"
    @State private var category = "All"
    private let categories = [("All", "🍽️"), ("Ramen", "🍜"), ("Sushi", "🍣"), ("Rolls", "🍱"), ("Soup", "🥣")]

    private func inCategory(_ dish: Dish) -> Bool {
        switch category {
        case "Ramen": return dish.art == "ramen"
        case "Sushi": return dish.art == "roll" || dish.name == "Salmon nigiri"
        case "Rolls": return dish.art == "roll"
        case "Soup": return dish.name == "Miso soup"
        default: return true
        }
    }




    private let dishes = [
        Dish(name: "Ichiraku ramen", art: "ramen", price: "$15.00", rating: "4.5", detail: "Springy noodles tucked into a warm bowl of savory broth."),
        Dish(name: "Philadelphia roll", art: "roll", price: "$9.50", rating: "4.8", detail: "Salmon, creamy cheese, and crisp cucumber rolled in seasoned sushi rice."),
        Dish(name: "Salmon nigiri", art: "🍣", price: "$7.00", rating: "5.0", detail: "A slice of salmon draped over a little pillow of sushi rice."),
        Dish(name: "Miso soup", art: "🍲", price: "$4.50", rating: "4.3", detail: "A comforting bowl of miso broth with soft tofu and scallions.")
    ]

    private func show(_ dish: Dish) {
        searchFocused = false
        selectedDish = dish
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            home
                .tabItem { Label("Menu", systemImage: "fork.knife") }
                .tag(Tab.menu)
            destination("Saved") {
                if favorites.isEmpty {
                    ContentUnavailableView("No saved dishes", systemImage: "heart",
                                           description: Text("Tap the heart on a dish to save it here."))
                } else {
                    ForEach(favorites.sorted(), id: \.self) { name in
                        HStack {
                            Button(name) {
                                if let dish = dishes.first(where: { $0.name == name }) { show(dish) }
                            }.font(.headline)
                            Spacer()
                            Button { favorites.remove(name) } label: {
                                Image(systemName: "heart.fill").frame(width: 44, height: 44)
                            }.accessibilityLabel("Remove " + name)
                        }.padding(.horizontal).background(.white, in: RoundedRectangle(cornerRadius: 18))
                    }
                }
            }.tabItem { Label("Saved", systemImage: "heart") }
                .tag(Tab.saved)
            destination("Orders") {
                ContentUnavailableView("No orders yet", systemImage: "bag")
            }.tabItem { Label("Orders", systemImage: "bag") }
                .tag(Tab.orders)
            destination("Profile") {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 14) {
                        Image(uiImage: UIImage(named: "avatar.png") ?? UIImage())
                            .resizable().frame(width: 58, height: 58).clipShape(Circle())
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Hussain Hamim").font(.title2.weight(.semibold))
                            Text("Full-stack developer & AI engineer")
                                .font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    Divider()
                    Text("I help founders and small teams build web apps and put AI to work in their products.")
                    Link(destination: portfolio) {
                        Label("Work with me", systemImage: "arrow.up.right")
                            .font(.headline).padding(.horizontal, 18).padding(.vertical, 12)
                            .background(ink, in: Capsule()).foregroundStyle(.white)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20).background(.white, in: RoundedRectangle(cornerRadius: 20))
                Link("Original motion concept by Anton Skvortsov ↗",
                     destination: URL(string: "https://dribbble.com/shots/23699345-UI-exploration")!)
                    .font(.footnote).foregroundStyle(.secondary)
            }.tabItem { Label("Profile", systemImage: "person.crop.circle") }
                .tag(Tab.profile)
        }
        .tint(ink)
        .accessibilityHidden(selectedDish != nil)
        .overlay {
            if let item = selectedDish {
                DishDetail(item: item, saved: favorites.contains(item.name), favorite: {
                    toggleFavorite(item.name)
                }, dismiss: { selectedDish = nil })
            }
        }
        .sheet(isPresented: $showingCities) {
            VStack(alignment: .leading, spacing: 20) {
                Text("Delivery city")
                    .font(.title.bold())
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(["Khost City", "Kabul", "Kandahar", "Herat", "Mazar-i-Sharif"], id: \.self) { place in
                            Button(place) {
                                city = place
                                showingCities = false
                            }.padding(.horizontal, 16).frame(height: 44)
                                .foregroundStyle(place == city ? .white : ink)
                                .background(place == city ? ink : paper, in: Capsule())
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(24)
            .presentationDetents([.height(190)])
            .presentationDragIndicator(.visible)
        }
    }

    private func destination<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(title).font(.largeTitle.weight(.medium))
                content()
            }.frame(maxWidth: .infinity, alignment: .leading).padding()
        }.background(paper).foregroundStyle(ink)
    }

    private var home: some View {
        GeometryReader { geometry in
            TimelineView(.animation(minimumInterval: 1.0 / 120.0, paused: started == nil)) { timeline in
                let elapsed = started.map { timeline.date.timeIntervalSince($0) }
                let t = max(0, elapsed ?? 0)
                let frame = Self.motion(at: t)
                let scale = geometry.size.width / 636
                let drop = elapsed == nil ? Self.resistance(pull) :
                    frame.z * scale + initialDrop * (1 - smooth(t / 0.6))
                let reach = frame.y * scale - 22
                let wave = frame.x * scale
                let grip = smooth((t - 2.12) / 0.23)
                let tension = smooth((t - 2.12) / 0.23) * (1 - smooth((t - 2.98) / 0.41))

                // Capture a material coordinate relative to the moving menu at closure.
                let caught = Self.motion(at: 2.35)
                let pinchY = max(-20, reach + 4)
                let sourceShift = CGSize(
                    width: caught.x * scale - wave,
                    height: (caught.y - caught.z) * scale - 18 + drop - pinchY
                )

                ZStack(alignment: .top) {
                    paper.ignoresSafeArea()

                    let sheet = menu(time: t, scale: scale)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .offset(y: drop)
                        .background(paper)
                    if tension == 0 || searching {
                        sheet
                    } else {
                        sheet
                        .layerEffect(ShaderLibrary.clothTug(
                            .float2(Float(geometry.size.width / 2 + wave), Float(pinchY)),
                            .float2(Float(sourceShift.width), Float(sourceShift.height)),
                            .float(Float(tension)), .float2(Float(geometry.size.width), Float(geometry.size.height))
                        ), maxSampleOffset: CGSize(width: 80, height: geometry.size.width * 0.48), isEnabled: tension > 0)
                    }

                    if elapsed != nil, reach > -22, !reduceMotion {
                        PawView(length: reach + 30, swing: wave, grip: grip)
                            .frame(width: 270, height: 230)
                            .offset(y: -30)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 8)
                        .updating($pull) { value, state, _ in
                            guard started == nil else { return }
                            state = max(0, value.translation.height)
                        }
                        .onEnded { value in
                            if !searching, value.translation.height >= threshold {
                                refresh(from: Self.resistance(value.translation.height))
                            }
                        }
                )
            }
        }
        .foregroundStyle(ink)
    }

    @State private var searching = false
    @State private var query = ""
    @FocusState private var searchFocused: Bool

    private func setSearch(_ open: Bool) {
        withAnimation(reduceMotion ? .easeOut(duration: 0.12) : .spring(duration: 0.42, bounce: 0.16)) {
            searching = open
            if !open { query = "" }
        }
        searchFocused = open
    }

    @State private var favorites: Set<String> = []

    private func menu(time: Double, scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ZStack(alignment: .leading) {
                GeometryReader { bounds in
                    Capsule().fill(.white)
                        .frame(width: searching ? bounds.size.width : 44)
                        .opacity(searching ? 1 : 0)
                }
                HStack(spacing: 4) {
                    Button { setSearch(true) } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: searching ? 20 : 28))
                            .foregroundStyle(.secondary)
                            .frame(width: 44, height: 44)
                    }.accessibilityLabel("Search dishes")
                    if searching {
                        TextField("Search dishes", text: $query)
                            .focused($searchFocused)
                            .submitLabel(.search)
                            .onSubmit { searchFocused = false }
                            .onAppear { searchFocused = true }
                        Button { setSearch(false) } label: {
                            Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                                .frame(width: 44, height: 44)
                        }.accessibilityLabel("Close search")
                    } else {
                Spacer()
                Button { showingCities = true } label: {
                    VStack(spacing: 2) {
                        Text("Delivering to").font(.caption).foregroundStyle(.secondary)
                        HStack(spacing: 4) {
                            Text(city).font(.headline)
                            Image(systemName: "chevron.down").font(.caption2)
                        }
                    }.frame(minHeight: 44)
                }.accessibilityLabel("Change delivery city, " + city)
                Spacer()
                Button { selectedTab = .profile } label: {
                    Image(uiImage: UIImage(named: "avatar.png") ?? UIImage())
                        .resizable().scaledToFill().frame(width: 34, height: 34)
                        .clipShape(Circle())
                        .overlay(alignment: .topTrailing) {
                            Circle().fill(.red).frame(width: 7, height: 7)
                        }
                        .frame(width: 44, height: 44)
                }.accessibilityLabel("Open profile")
                    }
                }
            }.frame(height: 44)
            HStack {
                Text("Popular dishes").font(.system(size: 32, weight: .medium))
                Spacer()
                Button(action: { refresh() }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundStyle(.secondary).frame(width: 44, height: 44)
                }.accessibilityLabel("Refresh menu")
            }.padding(.top, 8)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories, id: \.0) { item in
                        Button {
                            category = item.0
                        } label: {
                            Text(item.1 + "  " + item.0)
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 16).frame(height: 44)
                                .foregroundStyle(category == item.0 ? .white : ink)
                                .background(category == item.0 ? ink : .white, in: Capsule())
                        }.accessibilityAddTraits(category == item.0 ? .isSelected : [])
                    }
                }
            }
            Color.black
                .aspectRatio(3.03, contentMode: .fit)
                .overlay {
                    GeometryReader { banner in
                        let width = banner.size.width
                        Image(uiImage: UIImage(named: "sushiTray.png") ?? UIImage())
                            .resizable().scaledToFill()
                            .frame(width: width * 0.48, height: banner.size.height)
                            .clipped()
                        VStack(alignment: .leading, spacing: width * 0.009) {
                            Text("Discount 50%")
                                .font(.system(size: width * 0.064, weight: .light))
                                .foregroundStyle(.white)
                            Text("learn more...")
                                .font(.system(size: width * 0.036))
                                .foregroundStyle(Color(white: 0.48))
                        }
                        .frame(height: banner.size.height, alignment: .center)
                        .offset(x: width * 0.528)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 26))
                .modifier(ReleaseBounce(time: time, scale: scale, delay: 0.085, height: 126))
            if searching && !dishes.contains(where: { matches($0.name) && inCategory($0) }) {
                Text("No matching dishes").foregroundStyle(.secondary)
            }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(Array(dishes.filter { matches($0.name) && inCategory($0) }.enumerated()), id: \.element.name) { index, item in
                    dish(item)
                        .modifier(ReleaseBounce(time: time, scale: scale, delay: index < 2 ? 0.16 : 0.22, height: 200))
                }
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func matches(_ name: String) -> Bool {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return term.isEmpty || name.localizedCaseInsensitiveContains(term)
    }

    private func toggleFavorite(_ name: String) {
        if favorites.contains(name) { favorites.remove(name) } else { favorites.insert(name) }
    }

    private func dish(_ item: Dish) -> some View {
        Button { show(item) } label: {
            VStack(alignment: .leading, spacing: 8) {
                Color.clear.frame(height: 32)
                item.artwork.frame(maxWidth: .infinity).frame(height: 92)
                Text(item.name).font(.headline).lineLimit(1).minimumScaleFactor(0.8)
                HStack {
                    Text(item.price).font(.subheadline.weight(.medium))
                    Spacer()
                    Image(systemName: "star.fill").foregroundStyle(.orange)
                    Text(item.rating)
                }.font(.caption)
            }
            .padding(13)
            .background(Color(white: 0.99), in: RoundedRectangle(cornerRadius: 23))
        }
        .overlay(alignment: .topLeading) {
            Button { toggleFavorite(item.name) } label: {
                Image(systemName: favorites.contains(item.name) ? "heart.fill" : "heart")
                    .frame(width: 44, height: 44)
            }.padding(6).accessibilityLabel("Favorite " + item.name)
        }
    }

    private func refresh(from drop: CGFloat = 0) {
        guard started == nil else { return }
        if searching { setSearch(false) }
        if reduceMotion {
            return
        }
        initialDrop = drop
        started = .now
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(3900))
            started = nil
        }
    }

    // Fingertip x/y from the island lip and menu travel, sampled every third
    // reference frame. Cubic interpolation evaluates at the display cadence.
    private static let poses: [SIMD3<Double>] = [
        .init(0,-28,0), .init(0,-22,22), .init(6,41,55), .init(22,123,99),
        .init(27,199,152), .init(25,243,208), .init(20,247,244), .init(-3,239,252),
        .init(-33,219,244), .init(-64,229,238), .init(-90,229,236), .init(-78,233,236),
        .init(-25,231,236), .init(24,225,238), .init(73,227,238), .init(102,217,238),
        .init(101,217,238), .init(81,217,238), .init(50,221,238), .init(31,245,238),
        .init(18,249,238), .init(15,249,238), .init(8,247,238), .init(4,241,238),
        .init(-1,239,238), .init(-7,235,238), .init(-6,205,238), .init(-6,145,236),
        .init(-5,67,218), .init(0,-22,178), .init(0,-30,118), .init(0,-30,44),
        .init(0,-30,-14), .init(0,-30,-22), .init(0,-30,-14), .init(0,-30,-4),
        .init(0,-30,0)
    ]

    fileprivate static func motion(at time: Double) -> SIMD3<Double> {
        let sample = min(time * 10, Double(poses.count))
        let i = Int(sample)
        let u = sample - Double(i)
        // Cubic B-spline keeps both velocity and acceleration continuous at
        // the sampled poses, including the change of direction on rebound.
        let last = poses.count - 1
        let before = i == 0 ? 2 * poses[0] - poses[1] : poses[i - 1]
        let current = poses[min(i, last)]
        let next = poses[min(last, i + 1)]
        let after = poses[min(last, i + 2)]
        let v = 1 - u
        let leading = before * (v*v*v) + current * (4 - 6*u*u + 3*u*u*u)
        let trailing = next * (1 + 3*u + 3*u*u - 3*u*u*u) + after * (u*u*u)
        return (leading + trailing) / 6

    }

    private func smooth(_ value: Double) -> CGFloat {
        let x = min(1, max(0, value))
        return x * x * x * (10 + x * (6 * x - 15))
    }

    private static func resistance(_ pull: CGFloat) -> CGFloat {
        137 * (1 - exp(-pull / 126))
    }
}

/// Each edge follows the same recorded release curve a little later than the
/// content above it. Their difference stretches the card and then settles it.
private struct ReleaseBounce: ViewModifier {
    let time: Double
    let scale: CGFloat
    let delay: Double
    let height: CGFloat

    func body(content: Content) -> some View {
        let releaseStart = 2.6
        let top = RefreshDemo.motion(at: max(releaseStart, time - delay)).z
        let bottom = RefreshDemo.motion(at: max(releaseStart, time - delay - 0.055)).z
        let baseline = RefreshDemo.motion(at: max(releaseStart, time)).z
        content
            .scaleEffect(x: 1, y: 1 + (bottom - top) * scale / height, anchor: .top)
            .offset(y: (top - baseline) * scale)
    }
}
