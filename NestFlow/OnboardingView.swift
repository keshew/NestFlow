import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appVM: AppViewModel
    @State private var page: Int = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $page) {
                OnboardPage1()
                    .tag(0)
                OnboardPage2()
                    .tag(1)
                OnboardPage3()
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            // Bottom controls
            VStack(spacing: 20) {
                // Dots
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? Color.nfYellow : Color.nfDividerStr)
                            .frame(width: i == page ? 22 : 8, height: 8)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: page)
                    }
                }

                HStack(spacing: 14) {
                    Button(action: {
                        appVM.onboardingDone = true
                    }) {
                        Text("Skip")
                            .font(.nfBody())
                            .foregroundColor(Color.nfTextDim)
                    }

                    NFPrimaryButton(page < 2 ? "Next" : "Get Started", icon: page < 2 ? "arrow.right" : "checkmark") {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                            if page < 2 { page += 1 }
                            else { appVM.onboardingDone = true }
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 44)
        }
        .background(Color.nfBg.ignoresSafeArea())
    }
}

// MARK: - Screen 1: Manage Bird Groups
struct OnboardPage1: View {
    @State private var burst   = false
    @State private var rotAng: Double = 0
    @State private var particles: [BurstParticle] = []
    @State private var looping = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Illustration
            ZStack {
                // Ambient ring
                Circle()
                    .fill(Color.nfYellow.opacity(0.1))
                    .frame(width: 220, height: 220)
                    .scaleEffect(looping ? 1.08 : 1.0)
                    .animation(Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: looping)

                // Rotating wheat ring
                ForEach(0..<8, id: \.self) { i in
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color.nfGreen.opacity(0.6))
                        .offset(y: -85)
                        .rotationEffect(.degrees(Double(i) * 45 + rotAng))
                }

                // Central bird
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(
                        LinearGradient(colors: [Color.nfYellow, Color.nfYellowAct],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .scaleEffect(burst ? 1.15 : 1.0)

                // Burst particles
                ForEach(particles) { p in
                    Image(systemName: "sparkle")
                        .font(.system(size: 12))
                        .foregroundColor(Color.nfYellow)
                        .offset(x: p.offsetX, y: p.offsetY)
                        .opacity(p.opacity)
                }
            }
            .frame(height: 260)
            .onTapGesture {
                triggerBurst()
            }
            .onAppear {
                looping = true
                withAnimation(Animation.linear(duration: 12).repeatForever(autoreverses: false)) {
                    rotAng = 360
                }
            }
            .onDisappear { looping = false; rotAng = 0 }

            Text("Tap the bird!")
                .font(.nfCaption())
                .foregroundColor(Color.nfTextDim)
                .padding(.top, 4)

            Spacer(minLength: 32)

            VStack(spacing: 12) {
                Text("Manage Bird Groups")
                    .font(.nfLargeTitle())
                    .foregroundColor(Color.nfText)
                    .multilineTextAlignment(.center)
                Text("Keep every group organized.\nTrack type, count, age, and health.")
                    .font(.nfBody())
                    .foregroundColor(Color.nfTextDim)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)

            Spacer(minLength: 120)
        }
    }

    private func triggerBurst() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { burst = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring()) { burst = false }
        }
        particles = (0..<10).map { _ in
            BurstParticle(id: UUID(),
                          offsetX: CGFloat.random(in: -60...60),
                          offsetY: CGFloat.random(in: -60...60),
                          opacity: 1.0)
        }
        withAnimation(.easeOut(duration: 0.8)) {
            particles = particles.map {
                BurstParticle(id: $0.id, offsetX: $0.offsetX * 1.8, offsetY: $0.offsetY * 1.8, opacity: 0)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) { particles = [] }
    }
}

struct BurstParticle: Identifiable {
    let id: UUID; var offsetX: CGFloat; var offsetY: CGFloat; var opacity: Double
}

// MARK: - Screen 2: Track Daily Production
struct OnboardPage2: View {
    @State private var dragOffset: CGSize = .zero
    @State private var basketFull = false
    @State private var collected  = 0

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                // Basket
                VStack(spacing: 0) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.nfBrown.opacity(0.2))
                            .frame(width: 100, height: 70)
                        if basketFull {
                            HStack(spacing: 4) {
                                ForEach(0..<3, id: \.self) { _ in
                                    Image(systemName: "tray.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(Color.nfYellow)
                                }
                            }
                            .transition(.scale.combined(with: .opacity))
                        }
                        Text(basketFull ? "🧺 Full!" : "🧺")
                            .font(.system(size: basketFull ? 32 : 40))
                            .offset(y: basketFull ? -8 : 0)
                    }
                }
                .offset(y: 60)

                // Draggable egg
                Image(systemName: "tray.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(LinearGradient(colors: [Color.nfYellowHint, Color.nfYellow],
                                                   startPoint: .top, endPoint: .bottom))
                    .offset(x: dragOffset.width, y: dragOffset.height)
                    .gesture(
                        DragGesture()
                            .onChanged { v in dragOffset = v.translation }
                            .onEnded { _ in
                                let dist = sqrt(dragOffset.width*dragOffset.width + (dragOffset.height-60)*(dragOffset.height-60))
                                if dist < 60 {
                                    withAnimation(.spring()) {
                                        basketFull = true
                                        collected += 1
                                        dragOffset = .zero
                                    }
                                } else {
                                    withAnimation(.spring()) { dragOffset = .zero }
                                }
                            }
                    )
            }
            .frame(height: 260)

            Text("Drag the egg to the basket")
                .font(.nfCaption())
                .foregroundColor(Color.nfTextDim)
                .padding(.top, 8)

            if collected > 0 {
                Text("Collected: \(collected) 🥚")
                    .font(.nfCaption())
                    .foregroundColor(Color.nfGreen)
                    .transition(.scale.combined(with: .opacity))
            }

            Spacer(minLength: 32)

            VStack(spacing: 12) {
                Text("Track Daily Care")
                    .font(.nfLargeTitle())
                    .foregroundColor(Color.nfText)
                    .multilineTextAlignment(.center)
                Text("Log every egg collected,\nsorted, and stored — all in one place.")
                    .font(.nfBody())
                    .foregroundColor(Color.nfTextDim)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)

            Spacer(minLength: 120)
        }
    }
}

// MARK: - Screen 3: Insights
struct OnboardPage3: View {
    @State private var pressing = false
    @State private var tiltX: CGFloat = 0
    @State private var tiltY: CGFloat = 0

    let bars: [(String, Double, Color)] = [
        ("Mon", 82, .nfGreenSoft), ("Tue", 95, .nfGreen), ("Wed", 70, .nfWarning),
        ("Thu", 110, .nfGreenAct), ("Fri", 98, .nfGreen), ("Sat", 88, .nfGreenSoft),
        ("Sun", 105, .nfYellow)
    ]

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Chart card with parallax
            VStack(alignment: .leading, spacing: 12) {
                Text("Weekly Eggs")
                    .font(.nfHeadline())
                    .foregroundColor(Color.nfText)
                Text("Press & hold to explore")
                    .font(.nfSmall())
                    .foregroundColor(Color.nfTextDim)
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(bars, id: \.0) { bar in
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(bar.2)
                                .frame(width: 28, height: CGFloat(bar.1) / 110.0 * 80)
                            Text(bar.0)
                                .font(.nfSmall())
                                .foregroundColor(Color.nfTextDim)
                        }
                    }
                }
                .frame(height: 100)
            }
            .padding(20)
            .nfCard()
            .rotation3DEffect(.degrees(Double(tiltY) * 8), axis: (x: 1, y: 0, z: 0))
            .rotation3DEffect(.degrees(Double(tiltX) * 8), axis: (x: 0, y: 1, z: 0))
            .scaleEffect(pressing ? 1.03 : 1.0)
            .padding(.horizontal, 32)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { v in
                        pressing = true
                        tiltX = v.location.x / 160 - 0.5
                        tiltY = -(v.location.y / 160 - 0.5)
                    }
                    .onEnded { _ in
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                            pressing = false; tiltX = 0; tiltY = 0
                        }
                    }
            )

            Spacer(minLength: 32)

            VStack(spacing: 12) {
                Text("See Useful Insights")
                    .font(.nfLargeTitle())
                    .foregroundColor(Color.nfText)
                    .multilineTextAlignment(.center)
                Text("Make better decisions every day.\nRevenue, production and trends at a glance.")
                    .font(.nfBody())
                    .foregroundColor(Color.nfTextDim)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)

            Spacer(minLength: 120)
        }
    }
}
