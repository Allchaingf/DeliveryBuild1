import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @State private var currentPage = 0

    var body: some View {
        ZStack {
            TabView(selection: $currentPage) {
                OnboardingPage1().tag(0)
                OnboardingPage2().tag(1)
                OnboardingPage3().tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring1, value: currentPage)

            VStack {
                HStack {
                    Spacer()
                    Button("Skip") {
                        hasCompletedOnboarding = true
                    }
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }

                Spacer()

                // Page dots + Next button
                VStack(spacing: 24) {
                    HStack(spacing: 8) {
                        ForEach(0..<3) { i in
                            Capsule()
                                .fill(currentPage == i ? Color.white : Color.white.opacity(0.3))
                                .frame(width: currentPage == i ? 24 : 8, height: 8)
                                .animation(.spring1, value: currentPage)
                        }
                    }

                    Button {
                        if currentPage < 2 {
                            withAnimation(.spring1) { currentPage += 1 }
                        } else {
                            hasCompletedOnboarding = true
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text(currentPage < 2 ? "Next" : "Get Started")
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                            Image(systemName: currentPage < 2 ? "arrow.right" : "checkmark")
                                .font(.system(size: 15, weight: .bold))
                        }
                        .foregroundColor(Color(hex: "#1E3A5F"))
                        .frame(width: 200)
                        .padding(.vertical, 16)
                        .background(
                            Capsule().fill(Color.white)
                                .shadow(color: .black.opacity(0.2), radius: 12, y: 4)
                        )
                    }
                    .scaleEffect(1.0)
                }
                .padding(.bottom, 48)
            }
        }
    }
}

// MARK: - Page 1: Tap-to-burst particles
struct OnboardingPage1: View {
    @State private var particles: [ParticleDrop] = []
    @State private var truckShake: CGFloat = 0
    @State private var alertBurst: Bool = false
    @State private var tapHint: Double = 1

    struct ParticleDrop: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var color: Color
        var size: CGFloat
        var angle: Double
        var speed: CGFloat
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1E3A5F"), Color(hex: "#0A1628")],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Interactive element: tap to burst
                ZStack {
                    // Particle layer
                    ForEach(particles) { p in
                        Circle()
                            .fill(p.color)
                            .frame(width: p.size, height: p.size)
                            .offset(x: p.x, y: p.y)
                            .opacity(abs(p.y) > 80 ? 0 : 1)
                    }

                    // Alert circle
                    Circle()
                        .fill(Color(hex: "#EF4444").opacity(0.15))
                        .frame(width: alertBurst ? 200 : 120, height: alertBurst ? 200 : 120)
                        .animation(.spring(response: 0.4, dampingFraction: 0.5), value: alertBurst)

                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#EF4444"), Color(hex: "#F97316")],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .offset(x: truckShake, y: 0)
                        .shadow(color: Color(hex: "#EF4444").opacity(0.5), radius: 20)

                    Text("Tap me")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(tapHint))
                        .offset(y: 60)
                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: tapHint)
                }
                .frame(height: 200)
                .onTapGesture {
                    burst()
                }
                .onAppear {
                    withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                        tapHint = 0.3
                    }
                }

                VStack(spacing: 16) {
                    Text("Understand the problem")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Deliveries are late.\nWrong items arrive.\nReceipts and photos get lost.\nRenovation stops because of materials.")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)

                Spacer()
                Spacer()
            }
        }
        .onDisappear {
            particles = []
            truckShake = 0
            alertBurst = false
        }
    }

    private func burst() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
            truckShake = 8
            alertBurst = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                truckShake = -6
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation { truckShake = 0; alertBurst = false }
        }

        // Emit particles
        let colors: [Color] = [Color(hex: "#EF4444"), Color(hex: "#F97316"), Color(hex: "#FACC15"), .white]
        for _ in 0..<18 {
            let angle = Double.random(in: 0...(2 * .pi))
            let speed = CGFloat.random(in: 40...110)
            let particle = ParticleDrop(
                x: 0, y: 0,
                color: colors.randomElement()!,
                size: CGFloat.random(in: 4...10),
                angle: angle,
                speed: speed
            )
            particles.append(particle)
        }
        let lastIdx = particles.count - 18
        for i in lastIdx..<particles.count {
            let p = particles[i]
            withAnimation(.easeOut(duration: 0.7)) {
                particles[i].x = cos(p.angle) * p.speed
                particles[i].y = sin(p.angle) * p.speed
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            if particles.count > 36 { particles.removeFirst(18) }
        }
    }
}

// MARK: - Page 2: Drag gesture animation
struct OnboardingPage2: View {
    @State private var dragOffset: CGSize = .zero
    @State private var isDragging: Bool = false
    @State private var packageSnapped: Bool = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#0F2040"), Color(hex: "#1A3560")],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Drag interactive element
                ZStack {
                    // Target zone
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(hex: "#22C55E").opacity(packageSnapped ? 0.3 : 0.1))
                        .frame(width: 100, height: 100)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(hex: "#22C55E").opacity(packageSnapped ? 0.8 : 0.3), lineWidth: 2)
                        )
                        .overlay(
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 32))
                                .foregroundColor(Color(hex: "#22C55E").opacity(packageSnapped ? 0.9 : 0.4))
                        )
                        .offset(x: 80, y: 20)

                    // Draggable package
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#3B82F6").opacity(0.2))
                            .frame(width: isDragging ? 90 : 70, height: isDragging ? 90 : 70)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDragging)

                        Image(systemName: "shippingbox.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "#60A5FA"), Color(hex: "#2563EB")],
                                    startPoint: .top, endPoint: .bottom
                                )
                            )
                            .shadow(color: Color(hex: "#3B82F6").opacity(0.5), radius: 15)
                    }
                    .offset(packageSnapped ? CGSize(width: 80, height: 20) : dragOffset)
                    .gesture(
                        DragGesture()
                            .onChanged { val in
                                isDragging = true
                                dragOffset = val.translation
                            }
                            .onEnded { val in
                                isDragging = false
                                let dist = sqrt(pow(val.translation.width - 80, 2) + pow(val.translation.height - 20, 2))
                                if dist < 60 {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        packageSnapped = true
                                        dragOffset = .zero
                                    }
                                } else {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        dragOffset = .zero
                                        packageSnapped = false
                                    }
                                }
                            }
                    )

                    Text("Drag to deliver")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                        .offset(y: 80)
                }
                .frame(height: 200)

                VStack(spacing: 16) {
                    Text("Track everything")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Keep important details in one place.\nPhotos, dates, suppliers — all connected\nto your deliveries and tasks.")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)

                Spacer()
                Spacer()
            }
        }
        .onDisappear {
            dragOffset = .zero
            isDragging = false
            packageSnapped = false
        }
    }
}

// MARK: - Page 3: Scroll-driven progress animation
struct OnboardingPage3: View {
    @State private var progress: Double = 0
    @State private var isAnimating: Bool = false
    @State private var checkmarks: [Bool] = [false, false, false]
    @State private var glowPulse: Bool = false

    let checks = ["Track delivery status", "Fix issues fast", "Export clear reports"]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#0A1628"), Color(hex: "#1B3A2A")],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Interactive progress ring
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 12)
                        .frame(width: 150, height: 150)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            AngularGradient(
                                colors: [Color(hex: "#22C55E"), Color(hex: "#3B82F6"), Color(hex: "#22C55E")],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 150, height: 150)
                        .rotationEffect(.degrees(-90))
                        .shadow(color: Color(hex: "#22C55E").opacity(glowPulse ? 0.7 : 0.2), radius: 10)
                        .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: glowPulse)

                    VStack(spacing: 2) {
                        Text("\(Int(progress * 100))%")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("complete")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                .onTapGesture { cycleProgress() }
                .onAppear { startProgress() }

                // Checklist items
                VStack(spacing: 12) {
                    ForEach(0..<3) { i in
                        HStack(spacing: 12) {
                            Image(systemName: checkmarks[i] ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 22))
                                .foregroundColor(checkmarks[i] ? Color(hex: "#22C55E") : .white.opacity(0.4))
                                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: checkmarks[i])

                            Text(checks[i])
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(checkmarks[i] ? .white : .white.opacity(0.6))
                                .animation(.easeInOut(duration: 0.3), value: checkmarks[i])
                            Spacer()
                        }
                        .padding(.horizontal, 40)
                    }
                }

                VStack(spacing: 16) {
                    Text("Get better results")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Use clear checks, reports and reminders.\nStay in control of every delivery.")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)

                Spacer()
                Spacer()
            }
        }
        .onDisappear {
            isAnimating = false
            progress = 0
            checkmarks = [false, false, false]
            glowPulse = false
        }
    }

    private func startProgress() {
        isAnimating = true
        withAnimation(.easeInOut(duration: 1).delay(0.4)) {
            glowPulse = true
        }
        animateProgress(to: 0.33, delay: 0.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            guard isAnimating else { return }
            withAnimation(.spring(response: 0.3)) { checkmarks[0] = true }
        }
        animateProgress(to: 0.66, delay: 1.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            guard isAnimating else { return }
            withAnimation(.spring(response: 0.3)) { checkmarks[1] = true }
        }
        animateProgress(to: 1.0, delay: 2.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            guard isAnimating else { return }
            withAnimation(.spring(response: 0.3)) { checkmarks[2] = true }
        }
    }

    private func animateProgress(to value: Double, delay: Double) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard isAnimating else { return }
            withAnimation(.easeInOut(duration: 0.6)) { progress = value }
        }
    }

    private func cycleProgress() {
        checkmarks = [false, false, false]
        progress = 0
        startProgress()
    }
}
