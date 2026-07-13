import SwiftUI

struct SplashView: View {
    @Binding var isVisible: Bool

    // Phase flags
    @State private var bgBuilt      = false
    @State private var particlesUp  = false
    @State private var logoIn       = false
    @State private var taglineIn    = false
    @State private var exitScale    = false
    @State private var exitOpacity  = false

    // Particle loop
    @State private var particleLoop = false

    var body: some View {
        ZStack {
            // Layer 1: background gradient
            LinearGradient(
                colors: bgBuilt
                    ? [Color(hex: "FFFBEB"), Color(hex: "FEF3C7"), Color(hex: "FFF7ED")]
                    : [Color(hex: "FEF3C7"), Color(hex: "FEF3C7")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.6), value: bgBuilt)

            // Layer 2: floating particles
            if particlesUp {
                ForEach(particles) { p in
                    ParticleView(particle: p, loop: $particleLoop)
                }
            }

            // Layer 3: logo + title
            VStack(spacing: 16) {
                // Egg icon cluster
                ZStack {
                    Circle()
                        .fill(Color.nfYellow.opacity(0.25))
                        .frame(width: 120, height: 120)
                    Circle()
                        .fill(Color.nfYellow.opacity(0.15))
                        .frame(width: 150, height: 150)

                    Image(systemName: "tray.fill")
                        .font(.system(size: 56, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(colors: [Color.nfYellow, Color.nfYellowAct],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .shadow(color: Color.nfYellow.opacity(0.5), radius: 16, x: 0, y: 6)
                }
                .scaleEffect(logoIn ? 1.0 : 0.3)
                .opacity(logoIn ? 1.0 : 0.0)

                Text("NestFlow")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundColor(Color.nfBrownDark)
                    .scaleEffect(logoIn ? 1.0 : 0.5)
                    .opacity(logoIn ? 1.0 : 0.0)

                Text("Care for your birds smarter")
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(Color.nfBrownLight)
                    .offset(y: taglineIn ? 0 : 12)
                    .opacity(taglineIn ? 1.0 : 0.0)
            }
            .scaleEffect(exitScale ? 1.15 : 1.0)
            .opacity(exitOpacity ? 0.0 : 1.0)
        }
        .onAppear { runSequence() }
        .onDisappear { stopAll() }
    }

    // MARK: - Sequence
    private func runSequence() {
        // Phase 1 (0 – 0.6s): bg
        withAnimation(.easeInOut(duration: 0.6)) { bgBuilt = true }

        // Phase 2 (0.6 – 1.4s): particles
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            guard isVisible else { return }
            withAnimation(.easeOut(duration: 0.4)) { particlesUp = true }
            withAnimation(Animation.linear(duration: 3).repeatForever(autoreverses: false)) {
                particleLoop = true
            }
        }

        // Phase 3 (1.4 – 2.2s): logo spring in
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.65)) { logoIn = true }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { taglineIn = true }
        }

        // Phase 4 (2.5s+): exit
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
            guard isVisible else { return }
            withAnimation(.easeIn(duration: 0.35)) {
                exitScale = true
                exitOpacity = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isVisible = false
            }
        }
    }

    private func stopAll() {
        bgBuilt = false; particlesUp = false; logoIn = false
        taglineIn = false; exitScale = false; exitOpacity = false; particleLoop = false
    }

    // MARK: - Particle definitions
    private var particles: [SplashParticle] {
        let data: [(CGFloat, CGFloat, String, CGFloat, Double)] = [
            (0.1, 0.15, "tray.fill",      18, 0.0),
            (0.85, 0.1, "tray.fill",      14, 0.5),
            (0.2, 0.75, "leaf.fill",     16, 1.0),
            (0.75, 0.8, "leaf.fill",     12, 0.3),
            (0.5,  0.05,"drop.fill",     10, 0.7),
            (0.9,  0.5, "drop.fill",     12, 1.2),
            (0.05, 0.5, "star.fill",      8, 0.9),
            (0.6,  0.9, "sparkle",       10, 0.2),
            (0.3,  0.3, "circle.fill",    6, 1.5),
            (0.7,  0.4, "circle.fill",    7, 0.6),
        ]
        return data.map { d in
            SplashParticle(id: UUID(), x: d.0, y: d.1, icon: d.2, size: d.3, delay: d.4)
        }
    }
}

struct SplashParticle: Identifiable {
    let id: UUID
    let x: CGFloat
    let y: CGFloat
    let icon: String
    let size: CGFloat
    let delay: Double
}

struct ParticleView: View {
    let particle: SplashParticle
    @Binding var loop: Bool
    @State private var offset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            Image(systemName: particle.icon)
                .font(.system(size: particle.size))
                .foregroundColor(Color.nfYellow.opacity(0.55))
                .position(
                    x: geo.size.width  * particle.x,
                    y: geo.size.height * particle.y + offset
                )
                .onAppear {
                    withAnimation(
                        Animation.easeInOut(duration: 2.5 + particle.delay)
                            .repeatForever(autoreverses: true)
                            .delay(particle.delay * 0.5)
                    ) {
                        offset = -22
                    }
                }
        }
        .ignoresSafeArea()
    }
}

struct SplashView_Previews: PreviewProvider {
    static var previews: some View {
        SplashView(isVisible: .constant(true))
    }
}
