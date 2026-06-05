import SwiftUI

struct SplashView: View {
    @Binding var isVisible: Bool

    // Animation states
    @State private var bgShift: Bool = false
    @State private var truckOffset: CGFloat = -200
    @State private var truckScale: CGFloat = 0.6
    @State private var particle1: Bool = false
    @State private var particle2: Bool = false
    @State private var particle3: Bool = false
    @State private var logoOpacity: Double = 0
    @State private var logoScale: CGFloat = 0.5
    @State private var titleOffset: CGFloat = 30
    @State private var subtitleOpacity: Double = 0
    @State private var exitScale: CGFloat = 1.0
    @State private var exitOpacity: Double = 1.0
    @State private var roadDash: CGFloat = 0
    @State private var packageBounce: CGFloat = 0
    @State private var statusDots: [Bool] = [false, false, false, false]

    var body: some View {
        ZStack {
            // LAYER 1 — Background gradient shift
            LinearGradient(
                colors: bgShift
                    ? [Color(hex: "#1E3A5F"), Color(hex: "#0F2040"), Color(hex: "#162D4A")]
                    : [Color(hex: "#162D4A"), Color(hex: "#0A1628"), Color(hex: "#1E3A5F")],
                startPoint: bgShift ? .topLeading : .bottomTrailing,
                endPoint: bgShift ? .bottomTrailing : .topLeading
            )
            .ignoresSafeArea()
            .animation(.linear(duration: 3).repeatForever(autoreverses: true), value: bgShift)

            // Grid lines (delivery route feel)
            Canvas { ctx, size in
                let spacing: CGFloat = 40
                ctx.opacity = 0.06
                var x: CGFloat = 0
                while x < size.width {
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                    ctx.stroke(path, with: .color(.white), lineWidth: 0.5)
                    x += spacing
                }
                var y: CGFloat = 0
                while y < size.height {
                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                    ctx.stroke(path, with: .color(.white), lineWidth: 0.5)
                    y += spacing
                }
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // LAYER 2 — Delivery route animation
                ZStack {
                    // Road
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 300, height: 6)

                    // Dashed line on road
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 3))
                        path.addLine(to: CGPoint(x: 300, y: 3))
                    }
                    .stroke(Color.white.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [12, 8], dashPhase: roadDash))
                    .frame(width: 300, height: 6)
                    .animation(.linear(duration: 1.5).repeatForever(autoreverses: false), value: roadDash)

                    // Status dots along route
                    HStack(spacing: 60) {
                        ForEach(0..<4) { i in
                            Circle()
                                .fill(statusDots[i] ? Color(hex: "#3B82F6") : Color.white.opacity(0.3))
                                .frame(width: statusDots[i] ? 12 : 8, height: statusDots[i] ? 12 : 8)
                                .shadow(color: statusDots[i] ? Color(hex: "#3B82F6").opacity(0.6) : .clear, radius: 6)
                                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: statusDots[i])
                        }
                    }
                }
                .offset(y: 50)

                // Delivery truck (main animated element)
                ZStack {
                    // Glow behind truck
                    Ellipse()
                        .fill(Color(hex: "#3B82F6").opacity(0.25))
                        .frame(width: 120, height: 30)
                        .blur(radius: 12)
                        .offset(y: 40)

                    // Floating packages
                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: 22))
                        .foregroundColor(Color(hex: "#F97316"))
                        .offset(x: -70, y: packageBounce - 10)
                        .opacity(particle1 ? 1 : 0)
                        .animation(
                            .easeInOut(duration: 0.8).repeatForever(autoreverses: true).delay(0.2),
                            value: packageBounce
                        )

                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "#60A5FA"))
                        .offset(x: 75, y: packageBounce + 5)
                        .opacity(particle2 ? 1 : 0)
                        .animation(
                            .easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: packageBounce
                        )

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(Color(hex: "#22C55E"))
                        .offset(x: 20, y: packageBounce - 40)
                        .opacity(particle3 ? 1 : 0)
                        .animation(
                            .easeInOut(duration: 0.9).repeatForever(autoreverses: true).delay(0.5),
                            value: packageBounce
                        )

                    // Truck icon
                    Image(systemName: "truck.box.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#60A5FA"), Color(hex: "#3B82F6")],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: Color(hex: "#3B82F6").opacity(0.5), radius: 20, x: 0, y: 8)
                        .offset(x: truckOffset, y: 0)
                        .scaleEffect(truckScale)
                }
                .frame(height: 140)

                // LAYER 3 — Logo + App name
                VStack(spacing: 8) {
                    Text("Delivery Build")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color(hex: "#93C5FD")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .offset(y: titleOffset)

                    Text("Smart repair assistant")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                        .tracking(1.5)
                        .opacity(subtitleOpacity)
                }
                .opacity(logoOpacity)
                .padding(.top, 32)

                Spacer()
                Spacer()
            }
        }
        .scaleEffect(exitScale)
        .opacity(exitOpacity)
        .onAppear {
            startAnimations()
        }
        .onDisappear {
            stopAnimations()
        }
    }

    private func startAnimations() {
        // Phase 1: Background (0–0.6s)
        withAnimation(.linear(duration: 3).repeatForever(autoreverses: true)) {
            bgShift = true
        }
        withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
            roadDash = -200
        }

        // Phase 2: Truck drives in (0.6–1.4s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7)) {
                truckOffset = 0
                truckScale = 1.0
            }
            // Activate particles
            withAnimation(.easeIn(duration: 0.4).delay(0.3)) {
                particle1 = true
                particle2 = true
                particle3 = true
            }
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                packageBounce = -15
            }
            // Light up status dots sequentially
            for i in 0..<4 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15 + 0.3) {
                    guard isVisible else { return }
                    statusDots[i] = true
                }
            }
        }

        // Phase 3: Logo appears (1.4–2.2s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                logoOpacity = 1
                logoScale = 1.0
                titleOffset = 0
            }
            withAnimation(.easeIn(duration: 0.4).delay(0.2)) {
                subtitleOpacity = 1
            }
        }

        // Phase 4: Exit transition (2.5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                exitScale = 1.15
                exitOpacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isVisible = false
            }
        }
    }

    private func stopAnimations() {
        bgShift = false
        truckOffset = -200
        truckScale = 0.6
        particle1 = false
        particle2 = false
        particle3 = false
        logoOpacity = 0
        titleOffset = 30
        subtitleOpacity = 0
        roadDash = 0
        packageBounce = 0
        statusDots = [false, false, false, false]
        exitScale = 1.0
        exitOpacity = 1.0
    }
}
