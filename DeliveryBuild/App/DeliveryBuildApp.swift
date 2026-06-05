import SwiftUI

@main
struct DeliveryBuildApp: App {
    @StateObject var appState = AppState()
    @StateObject var projectVM = ProjectViewModel()
    @StateObject var orderVM = OrderViewModel()
    @StateObject var supplierVM = SupplierViewModel()
    @StateObject var taskVM = TaskViewModel()
    @StateObject var roomVM = RoomViewModel()
    @StateObject var recordVM = RecordViewModel()
    @StateObject var issueVM = IssueViewModel()
    @StateObject var photoVM = PhotoViewModel()
    @StateObject var calendarVM = CalendarViewModel()
    @StateObject var historyVM = HistoryViewModel.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(projectVM)
                .environmentObject(orderVM)
                .environmentObject(supplierVM)
                .environmentObject(taskVM)
                .environmentObject(roomVM)
                .environmentObject(recordVM)
                .environmentObject(issueVM)
                .environmentObject(photoVM)
                .environmentObject(calendarVM)
                .environmentObject(historyVM)
                .preferredColorScheme(appState.colorScheme)
        }
    }
}

// MARK: - Root View
struct RootView: View {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @State private var showSplash = true
    @State private var splashVisible = true

    var body: some View {
        ZStack {
            if showSplash {
                SplashView(isVisible: $splashVisible)
                    .zIndex(10)
                    .onChange(of: splashVisible) { visible in
                        if !visible {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                showSplash = false
                            }
                        }
                    }
            } else {
                if hasCompletedOnboarding {
                    MainTabView()
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                } else {
                    OnboardingView()
                        .transition(.opacity)
                }
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showSplash)
        .animation(.spring1, value: hasCompletedOnboarding)
    }
}

// MARK: - Main Tab Bar
struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var orderVM: OrderViewModel
    @EnvironmentObject var taskVM: TaskViewModel
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tag(0)
                OrdersView()
                    .tag(1)
                TasksView()
                    .tag(2)
                CalendarViewScreen()
                    .tag(3)
                MoreView()
                    .tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab, orderVM: orderVM, taskVM: taskVM)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    var orderVM: OrderViewModel
    var taskVM: TaskViewModel

    let tabs: [(icon: String, label: String)] = [
        ("square.grid.2x2.fill", "Dashboard"),
        ("shippingbox.fill", "Orders"),
        ("checkmark.circle.fill", "Tasks"),
        ("calendar", "Calendar"),
        ("ellipsis.circle.fill", "More")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { i in
                Button {
                    withAnimation(.spring1) { selectedTab = i }
                } label: {
                    VStack(spacing: 4) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: tabs[i].icon)
                                .font(.system(size: 22, weight: selectedTab == i ? .semibold : .regular))
                                .foregroundColor(selectedTab == i ? .accentBlue : .textInactive)

                            // Badge for orders issues
                            if i == 1 && orderVM.withIssues.count > 0 {
                                Circle()
                                    .fill(Color.statusError)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 4, y: -2)
                            }
                            // Badge for overdue tasks
                            if i == 2 && taskVM.overdueCount > 0 {
                                Circle()
                                    .fill(Color.statusError)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 4, y: -2)
                            }
                        }

                        Text(tabs[i].label)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(selectedTab == i ? .accentBlue : .textInactive)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        selectedTab == i
                        ? RoundedRectangle(cornerRadius: 12)
                            .fill(Color.accentBlue.opacity(0.1))
                            .padding(.horizontal, 4)
                        : nil
                    )
                }
                .scaleEffect(selectedTab == i ? 1.05 : 1)
                .animation(.spring1, value: selectedTab)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, max((UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows.first?.safeAreaInsets.bottom ?? 0, 8))
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.cardWhite)
                .shadow(color: .shadow, radius: 16, y: -4)
        )
        .padding(.horizontal, 12)
    }
}
