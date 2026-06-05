import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var projectVM: ProjectViewModel
    @EnvironmentObject var orderVM: OrderViewModel
    @EnvironmentObject var taskVM: TaskViewModel
    @EnvironmentObject var issueVM: IssueViewModel
    @EnvironmentObject var appState: AppState

    @State private var showAddProject = false
    @State private var showQuickCheck = false
    @State private var showReport = false
    @State private var animateCards = false

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {

                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Delivery Build")
                                .font(.displayMedium)
                                .foregroundColor(.textPrimary)
                            Text("Today, \(Date(), formatter: DateFormatter.short)")
                                .font(.bodySm)
                                .foregroundColor(.textSecondary)
                        }
                        Spacer()
                        Circle()
                            .fill(Color.accentBlue.opacity(0.15))
                            .frame(width: 44, height: 44)
                            .overlay(
                                Image(systemName: "truck.box.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.accentBlue)
                            )
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                    // Warnings banner
                    if !orderVM.delayed.isEmpty || !issueVM.open.isEmpty {
                        WarningsBanner(
                            delayedCount: orderVM.delayed.count,
                            openIssues: issueVM.open.count
                        )
                        .padding(.horizontal, 16)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    // Active Project card
                    ActiveProjectCard(
                        projects: projectVM.activeProjects,
                        onAdd: { showAddProject = true }
                    )
                    .padding(.horizontal, 16)
                    .scaleEffect(animateCards ? 1 : 0.95)
                    .opacity(animateCards ? 1 : 0)

                    // Status overview
                    DeliveryStatusOverview(statusCounts: orderVM.statusCounts())
                        .padding(.horizontal, 16)
                        .scaleEffect(animateCards ? 1 : 0.95)
                        .opacity(animateCards ? 1 : 0)
                        .animation(.spring1.delay(0.05), value: animateCards)

                    // Today actions
                    TodayActionsCard(taskVM: taskVM, orderVM: orderVM)
                        .padding(.horizontal, 16)
                        .scaleEffect(animateCards ? 1 : 0.95)
                        .opacity(animateCards ? 1 : 0)
                        .animation(.spring1.delay(0.1), value: animateCards)

                    // Quick action buttons
                    HStack(spacing: 12) {
                        Button {
                            showAddProject = true
                        } label: {
                            QuickActionButton(
                                icon: "plus.circle.fill",
                                title: "Add Project",
                                color: .accentBlue
                            )
                        }
                        Button {
                            showQuickCheck = true
                        } label: {
                            QuickActionButton(
                                icon: "magnifyingglass.circle.fill",
                                title: "Quick Check",
                                color: .accentOrange
                            )
                        }
                        Button {
                            showReport = true
                        } label: {
                            QuickActionButton(
                                icon: "chart.bar.fill",
                                title: "Open Report",
                                color: .statusDone
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .scaleEffect(animateCards ? 1 : 0.95)
                    .opacity(animateCards ? 1 : 0)
                    .animation(.spring1.delay(0.15), value: animateCards)

                    // Progress section
                    ProgressSection(orderVM: orderVM, taskVM: taskVM)
                        .padding(.horizontal, 16)

                    Spacer(minLength: 100)
                }
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddProject) {
                AddProjectView(viewModel: projectVM)
            }
            .sheet(isPresented: $showQuickCheck) {
                QuickCheckView(orderVM: orderVM, issueVM: issueVM)
            }
            .sheet(isPresented: $showReport) {
                ReportsView()
            }
            .onAppear {
                withAnimation(.spring1.delay(0.1)) { animateCards = true }
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Warnings Banner
struct WarningsBanner: View {
    let delayedCount: Int
    let openIssues: Int

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.statusError)
                .font(.system(size: 20))

            VStack(alignment: .leading, spacing: 2) {
                Text("Attention Required")
                    .font(.headlineSm)
                    .foregroundColor(.textPrimary)
                Text([
                    delayedCount > 0 ? "\(delayedCount) delayed deliveries" : nil,
                    openIssues > 0 ? "\(openIssues) open issues" : nil
                ].compactMap { $0 }.joined(separator: " · "))
                    .font(.bodySm)
                    .foregroundColor(.textSecondary)
            }
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.statusError.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.statusError.opacity(0.25), lineWidth: 1)
                )
        )
    }
}

// MARK: - Active Project Card
struct ActiveProjectCard: View {
    let projects: [Project]
    let onAdd: () -> Void

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Active Projects")

                if projects.isEmpty {
                    HStack {
                        Text("No active projects")
                            .font(.bodySm)
                            .foregroundColor(.textSecondary)
                        Spacer()
                        Button("Add Project", action: onAdd)
                            .buttonStyle(OrangeButtonStyle())
                    }
                } else {
                    ForEach(projects.prefix(2)) { project in
                        ProjectRowMini(project: project)
                    }
                    if projects.count > 2 {
                        Text("+ \(projects.count - 2) more")
                            .font(.bodySm)
                            .foregroundColor(.accentBlue)
                    }
                }
            }
        }
    }
}

struct ProjectRowMini: View {
    let project: Project

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.accentBlue.opacity(0.15))
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: "building.2.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.accentBlue)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(project.name)
                    .font(.headlineSm)
                    .foregroundColor(.textPrimary)
                Text(project.objectType + " · " + project.address)
                    .font(.bodySm)
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(.textInactive)
        }
        .padding(10)
        .background(Color.bgSecondary.cornerRadius(10))
    }
}

// MARK: - Delivery Status Overview
struct DeliveryStatusOverview: View {
    let statusCounts: [DeliveryStatus: Int]

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Delivery Status")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(DeliveryStatus.allCases, id: \.self) { status in
                            StatusMiniCard(
                                status: status,
                                count: statusCounts[status] ?? 0
                            )
                        }
                    }
                }
            }
        }
    }
}

struct StatusMiniCard: View {
    let status: DeliveryStatus
    let count: Int

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: status.icon)
                .font(.system(size: 20))
                .foregroundColor(status.color)
            Text("\(count)")
                .font(.displaySmall)
                .foregroundColor(.textPrimary)
            Text(status.rawValue)
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(status.color.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(status.color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

// MARK: - Today Actions
struct TodayActionsCard: View {
    let taskVM: TaskViewModel
    let orderVM: OrderViewModel

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Today Actions")

                HStack(spacing: 12) {
                    ActionPill(
                        icon: "checkmark.circle",
                        value: "\(taskVM.todayCount)",
                        label: "Tasks",
                        color: .accentBlue
                    )
                    ActionPill(
                        icon: "truck.box",
                        value: "\(orderVM.todayExpected.count)",
                        label: "Expected",
                        color: .accentOrange
                    )
                    ActionPill(
                        icon: "exclamationmark.triangle",
                        value: "\(taskVM.overdueCount)",
                        label: "Overdue",
                        color: .statusError
                    )
                }

                if taskVM.todayCount == 0 && orderVM.todayExpected.count == 0 {
                    Text("Nothing due today — great job!")
                        .font(.bodySm)
                        .foregroundColor(.statusDone)
                }
            }
        }
    }
}

struct ActionPill: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 13))
                Text(value)
                    .font(.headlineMd)
            }
            .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.08).cornerRadius(10))
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
            Text(title)
                .font(.caption)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.cardWhite)
                .shadow(color: .shadow, radius: 6, y: 2)
        )
    }
}

// MARK: - Progress Section
struct ProgressSection: View {
    let orderVM: OrderViewModel
    let taskVM: TaskViewModel

    var deliveryProgress: Double {
        let total = orderVM.orders.count
        guard total > 0 else { return 0 }
        return Double(orderVM.orders.filter { $0.status == .delivered }.count) / Double(total)
    }

    var taskProgress: Double {
        let total = taskVM.tasks.count
        guard total > 0 else { return 0 }
        return Double(taskVM.tasks.filter { $0.status == .done }.count) / Double(total)
    }

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Progress")

                ProgressRow(label: "Deliveries Complete", value: deliveryProgress, color: .accentBlue)
                ProgressRow(label: "Tasks Done", value: taskProgress, color: .statusDone)
            }
        }
    }
}

struct ProgressRow: View {
    let label: String
    let value: Double
    let color: Color
    @State private var animated = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.bodySm)
                    .foregroundColor(.textSecondary)
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(.headlineSm)
                    .foregroundColor(.textPrimary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.15))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * (animated ? value : 0), height: 8)
                        .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2), value: animated)
                }
            }
            .frame(height: 8)
        }
        .onAppear { animated = true }
    }
}

// MARK: - Quick Check View
struct QuickCheckView: View {
    let orderVM: OrderViewModel
    let issueVM: IssueViewModel
    @Environment(\.presentationMode) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Summary cards
                    HStack(spacing: 12) {
                        SummaryQuickCard(
                            value: "\(orderVM.orders.filter { $0.status == .delayed }.count)",
                            label: "Delayed",
                            color: .statusError,
                            icon: "clock.badge.exclamationmark"
                        )
                        SummaryQuickCard(
                            value: "\(orderVM.orders.filter { $0.status == .inTransit }.count)",
                            label: "In Transit",
                            color: .accentOrange,
                            icon: "truck.box.fill"
                        )
                        SummaryQuickCard(
                            value: "\(issueVM.open.count)",
                            label: "Issues",
                            color: .statusWarn,
                            icon: "exclamationmark.triangle.fill"
                        )
                    }
                    .padding(.horizontal, 16)

                    // Delayed orders list
                    if !orderVM.delayed.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "Delayed Deliveries")
                                .padding(.horizontal, 16)

                            ForEach(orderVM.delayed) { order in
                                HStack(spacing: 12) {
                                    Image(systemName: "clock.badge.exclamationmark.fill")
                                        .foregroundColor(.statusError)
                                    VStack(alignment: .leading) {
                                        Text(order.title)
                                            .font(.headlineSm)
                                            .foregroundColor(.textPrimary)
                                        Text(order.supplierName)
                                            .font(.bodySm)
                                            .foregroundColor(.textSecondary)
                                    }
                                    Spacer()
                                }
                                .padding(12)
                                .background(Color.cardWhite.cornerRadius(12))
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                }
                .padding(.vertical, 16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Quick Check")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss.wrappedValue.dismiss() }
                }
            }
        }
    }
}

struct SummaryQuickCard: View {
    let value: String
    let label: String
    let color: Color
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            Text(value)
                .font(.displayMedium)
                .foregroundColor(.textPrimary)
            Text(label)
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(color.opacity(0.08))
        )
    }
}

extension DateFormatter {
    static let short: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()
}
