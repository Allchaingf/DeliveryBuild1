import SwiftUI

// MARK: - Orders View (Main Delivery Status screen)
struct OrdersView: View {
    @EnvironmentObject var orderVM: OrderViewModel
    @EnvironmentObject var projectVM: ProjectViewModel
    @EnvironmentObject var taskVM: TaskViewModel
    @EnvironmentObject var issueVM: IssueViewModel

    @State private var showAddOrder = false
    @State private var selectedOrder: Order? = nil
    @State private var showIssueSheet = false
    @State private var issueTarget: Order? = nil
    @State private var animateList = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Status filter strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(
                            title: "All",
                            isSelected: orderVM.filterStatus == nil,
                            color: .accentBlue
                        ) {
                            withAnimation(.spring1) { orderVM.filterStatus = nil }
                        }
                        ForEach(DeliveryStatus.allCases, id: \.self) { status in
                            FilterChip(
                                title: status.rawValue,
                                isSelected: orderVM.filterStatus == status,
                                color: status.color
                            ) {
                                withAnimation(.spring1) {
                                    orderVM.filterStatus = orderVM.filterStatus == status ? nil : status
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(Color.cardWhite.shadow(color: .shadow, radius: 4, y: 2))

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        let filtered = orderVM.filtered(projectId: nil)

                        if filtered.isEmpty {
                            EmptyStateView(
                                icon: "shippingbox",
                                title: "No orders",
                                subtitle: "Add your first delivery order",
                                action: { showAddOrder = true },
                                actionTitle: "Add Order"
                            )
                            .padding(.top, 60)
                        } else {
                            ForEach(Array(filtered.enumerated()), id: \.element.id) { idx, order in
                                OrderCard(
                                    order: order,
                                    onTap: { selectedOrder = order },
                                    onMarkDelivered: { orderVM.markDelivered(order) },
                                    onReportIssue: {
                                        issueTarget = order
                                        showIssueSheet = true
                                    }
                                )
                                .padding(.horizontal, 16)
                                .offset(y: animateList ? 0 : 30)
                                .opacity(animateList ? 1 : 0)
                                .animation(.spring1.delay(Double(idx) * 0.05), value: animateList)
                            }
                        }
                        Spacer(minLength: 100)
                    }
                    .padding(.top, 12)
                }
                .background(Color.bgPrimary)
            }
            .navigationTitle("Orders")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddOrder = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.accentBlue)
                    }
                }
            }
            .sheet(isPresented: $showAddOrder) {
                AddOrderView(viewModel: orderVM, projectVM: projectVM)
            }
            .sheet(item: $selectedOrder) { order in
                OrderDetailView(order: order, orderVM: orderVM, taskVM: taskVM)
            }
            .sheet(isPresented: $showIssueSheet) {
                if let target = issueTarget {
                    ReportIssueView(order: target, orderVM: orderVM, issueVM: issueVM)
                }
            }
            .onAppear {
                withAnimation(.spring1.delay(0.1)) { animateList = true }
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Order Card
struct OrderCard: View {
    let order: Order
    let onTap: () -> Void
    let onMarkDelivered: () -> Void
    let onReportIssue: () -> Void
    @State private var isExpanded = false

    var body: some View {
        CardView {
            VStack(spacing: 12) {
                // Header row
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(order.status.color.opacity(0.15))
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: order.status.icon)
                                .font(.system(size: 20))
                                .foregroundColor(order.status.color)
                        )

                    VStack(alignment: .leading, spacing: 3) {
                        Text(order.title)
                            .font(.headlineSm)
                            .foregroundColor(.textPrimary)
                            .lineLimit(1)
                        Text(order.supplierName)
                            .font(.bodySm)
                            .foregroundColor(.textSecondary)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        StatusBadge(status: order.status)
                        if order.hasIssue {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.statusError)
                        }
                    }
                }
                .onTapGesture { onTap() }

                // Dates row
                HStack {
                    Label(DateFormatter.shortDate.string(from: order.orderDate), systemImage: "shippingbox")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10))
                        .foregroundColor(.textInactive)
                    Label("Expected: " + DateFormatter.shortDate.string(from: order.expectedDate), systemImage: "calendar")
                        .font(.caption)
                        .foregroundColor(order.expectedDate < Date() && order.status != .delivered ? .statusError : .textSecondary)
                    Spacer()
                }

                if order.hasIssue {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.statusError)
                        Text(order.issueDescription)
                            .font(.bodySm)
                            .foregroundColor(.statusError)
                            .lineLimit(2)
                    }
                    .padding(8)
                    .background(Color.statusError.opacity(0.08).cornerRadius(8))
                }

                // Action buttons
                if order.status != .delivered {
                    HStack(spacing: 8) {
                        Button("Mark Delivered") {
                            withAnimation(.spring1) { onMarkDelivered() }
                        }
                        .buttonStyle(SuccessButtonStyle())
                        .frame(maxWidth: .infinity)

                        Button("Report Issue") {
                            onReportIssue()
                        }
                        .buttonStyle(OrangeButtonStyle())
                    }
                } else {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.statusDone)
                        Text("Delivered")
                            .font(.headlineSm)
                            .foregroundColor(.statusDone)
                    }
                }
            }
        }
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.bodySm)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .textSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    Capsule()
                        .fill(isSelected ? color : Color.bgSecondary)
                )
        }
        .scaleEffect(isSelected ? 1.02 : 1)
        .animation(.spring1, value: isSelected)
    }
}

// MARK: - Add Order View
struct AddOrderView: View {
    @ObservedObject var viewModel: OrderViewModel
    @ObservedObject var projectVM: ProjectViewModel
    @Environment(\.presentationMode) var dismiss

    @State private var title = ""
    @State private var supplierName = ""
    @State private var notes = ""
    @State private var orderDate = Date()
    @State private var expectedDate = Date().addingTimeInterval(86400 * 7)
    @State private var selectedStatus: DeliveryStatus = .ordered
    @State private var selectedProjectId: UUID? = nil
    @State private var showSuccess = false

    var isValid: Bool { !title.isEmpty && !supplierName.isEmpty }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    DBTextField(title: "Order Title", text: $title)
                    DBTextField(title: "Supplier Name", text: $supplierName)

                    // Project picker
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Project")
                            .font(.bodySm)
                            .foregroundColor(.textSecondary)
                        Picker("Project", selection: $selectedProjectId) {
                            Text("No project").tag(UUID?.none)
                            ForEach(projectVM.activeProjects) { p in
                                Text(p.name).tag(UUID?.some(p.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.bgSecondary)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.sep1, lineWidth: 1))
                        )
                    }

                    // Status picker
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Status")
                            .font(.bodySm)
                            .foregroundColor(.textSecondary)
                        Picker("Status", selection: $selectedStatus) {
                            ForEach(DeliveryStatus.allCases, id: \.self) { s in
                                Text(s.rawValue).tag(s)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    DatePicker("Order Date", selection: $orderDate, displayedComponents: .date)
                        .font(.bodyMd)
                    DatePicker("Expected Delivery", selection: $expectedDate, displayedComponents: .date)
                        .font(.bodyMd)

                    DBTextEditor(title: "Notes", text: $notes)

                    if showSuccess {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.statusDone)
                            Text("Order saved!")
                                .font(.headlineSm)
                                .foregroundColor(.statusDone)
                        }
                        .transition(.scale.combined(with: .opacity))
                    }

                    Button("Save Order") {
                        guard isValid else { return }
                        let order = Order(
                            projectId: selectedProjectId ?? projectVM.activeProjects.first?.id ?? UUID(),
                            title: title,
                            supplierName: supplierName,
                            orderDate: orderDate,
                            expectedDate: expectedDate,
                            status: selectedStatus,
                            notes: notes
                        )
                        viewModel.add(order)
                        withAnimation(.spring1) { showSuccess = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            dismiss.wrappedValue.dismiss()
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!isValid)
                    .opacity(isValid ? 1 : 0.5)
                }
                .padding(16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Add Order")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss.wrappedValue.dismiss() }
                }
            }
        }
    }
}

// MARK: - Order Detail View
struct OrderDetailView: View {
    let order: Order
    @ObservedObject var orderVM: OrderViewModel
    @ObservedObject var taskVM: TaskViewModel
    @Environment(\.presentationMode) var dismiss

    @State private var showEdit = false
    @State private var showCreateTask = false
    @State private var taskTitle = ""
    @State private var taskDue = Date()
    @State private var taskCreated = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Status hero
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(order.title)
                                .font(.displaySmall)
                                .foregroundColor(.textPrimary)
                            Text(order.supplierName)
                                .font(.bodyMd)
                                .foregroundColor(.textSecondary)
                            StatusBadge(status: order.status)
                        }
                        Spacer()
                        Image(systemName: order.status.icon)
                            .font(.system(size: 48))
                            .foregroundColor(order.status.color)
                            .shadow(color: order.status.color.opacity(0.3), radius: 12)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(order.status.color.opacity(0.08))
                    )
                    .padding(.horizontal, 16)

                    // Details card
                    CardView {
                        VStack(spacing: 14) {
                            DetailRow(icon: "calendar", label: "Order Date", value: DateFormatter.shortDate.string(from: order.orderDate))
                            Divider()
                            DetailRow(icon: "clock", label: "Expected", value: DateFormatter.shortDate.string(from: order.expectedDate))
                            if !order.notes.isEmpty {
                                Divider()
                                DetailRow(icon: "note.text", label: "Notes", value: order.notes)
                            }
                            if order.hasIssue {
                                Divider()
                                DetailRow(icon: "exclamationmark.triangle.fill", label: "Issue", value: order.issueDescription, valueColor: .statusError)
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    // Delivery progress timeline
                    DeliveryTimeline(currentStatus: order.status)
                        .padding(.horizontal, 16)

                    // Create task
                    if showCreateTask {
                        CardView {
                            VStack(spacing: 12) {
                                Text("Create Task")
                                    .font(.headlineMd)
                                    .foregroundColor(.textPrimary)
                                DBTextField(title: "Task Title", text: $taskTitle)
                                DatePicker("Due Date", selection: $taskDue, displayedComponents: .date)
                                    .font(.bodyMd)

                                if taskCreated {
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.statusDone)
                                        Text("Task created!")
                                            .foregroundColor(.statusDone)
                                            .font(.headlineSm)
                                    }
                                    .transition(.scale.combined(with: .opacity))
                                } else {
                                    Button("Save Task") {
                                        guard !taskTitle.isEmpty else { return }
                                        let task = AppTask(
                                            orderId: order.id,
                                            title: taskTitle,
                                            notes: "From order: \(order.title)",
                                            dueDate: taskDue,
                                            status: .pending,
                                            priority: 2
                                        )
                                        taskVM.add(task)
                                        withAnimation(.spring1) { taskCreated = true }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                            showCreateTask = false
                                            taskCreated = false
                                            taskTitle = ""
                                        }
                                    }
                                    .buttonStyle(PrimaryButtonStyle())
                                    .disabled(taskTitle.isEmpty)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    // Action buttons
                    HStack(spacing: 10) {
                        if order.status != .delivered {
                            Button("Mark Delivered") {
                                orderVM.markDelivered(order)
                                dismiss.wrappedValue.dismiss()
                            }
                            .buttonStyle(SuccessButtonStyle())
                        }

                        Button("Create Task") {
                            withAnimation(.spring1) { showCreateTask.toggle() }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                    .padding(.horizontal, 16)

                    Spacer(minLength: 40)
                }
                .padding(.top, 16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Order Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss.wrappedValue.dismiss() }
                }
            }
        }
    }
}

struct DetailRow: View {
    let icon: String
    let label: String
    let value: String
    var valueColor: Color = .textPrimary

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.textSecondary)
                .frame(width: 20)
            Text(label)
                .font(.bodySm)
                .foregroundColor(.textSecondary)
            Spacer()
            Text(value)
                .font(.bodyMd)
                .foregroundColor(valueColor)
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Delivery Timeline
struct DeliveryTimeline: View {
    let currentStatus: DeliveryStatus

    let steps: [DeliveryStatus] = [.ordered, .shipped, .inTransit, .delivered]

    var currentStep: Int {
        steps.firstIndex(of: currentStatus) ?? 0
    }

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Delivery Timeline")
                    .font(.headlineMd)
                    .foregroundColor(.textPrimary)

                HStack(spacing: 0) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { idx, step in
                        VStack(spacing: 6) {
                            ZStack {
                                Circle()
                                    .fill(idx <= currentStep ? step.color : Color.sep1)
                                    .frame(width: 32, height: 32)
                                Image(systemName: step.icon)
                                    .font(.system(size: 14))
                                    .foregroundColor(idx <= currentStep ? .white : .textInactive)
                            }
                            Text(step.rawValue)
                                .font(.caption)
                                .foregroundColor(idx <= currentStep ? .textPrimary : .textInactive)
                                .multilineTextAlignment(.center)
                                .frame(width: 60)
                        }
                        if idx < steps.count - 1 {
                            Rectangle()
                                .fill(idx < currentStep ? Color.accentBlue : Color.sep1)
                                .frame(height: 2)
                                .offset(y: -12)
                        }
                    }
                }

                if currentStatus == .delayed {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.statusError)
                        Text("Delivery is delayed")
                            .font(.bodySm)
                            .foregroundColor(.statusError)
                    }
                }
            }
        }
    }
}

// MARK: - Report Issue View
struct ReportIssueView: View {
    let order: Order
    @ObservedObject var orderVM: OrderViewModel
    @ObservedObject var issueVM: IssueViewModel
    @Environment(\.presentationMode) var dismiss

    @State private var description = ""
    @State private var issueType: IssueType = .delayed
    @State private var severity: IssueSeverity = .medium
    @State private var saved = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Order info
                    HStack {
                        VStack(alignment: .leading) {
                            Text(order.title)
                                .font(.headlineMd)
                                .foregroundColor(.textPrimary)
                            Text(order.supplierName)
                                .font(.bodySm)
                                .foregroundColor(.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.statusError)
                    }
                    .padding(16)
                    .background(Color.statusError.opacity(0.08).cornerRadius(14))
                    .padding(.horizontal, 16)

                    VStack(spacing: 16) {
                        // Issue type
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Issue Type")
                                .font(.bodySm)
                                .foregroundColor(.textSecondary)
                            Picker("Issue Type", selection: $issueType) {
                                ForEach(IssueType.allCases, id: \.self) { type in
                                    Text(type.rawValue).tag(type)
                                }
                            }
                            .pickerStyle(.menu)
                            .padding(12)
                            .background(Color.bgSecondary.cornerRadius(10))
                        }

                        // Severity
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Severity")
                                .font(.bodySm)
                                .foregroundColor(.textSecondary)
                            Picker("Severity", selection: $severity) {
                                ForEach(IssueSeverity.allCases, id: \.self) { s in
                                    Text(s.rawValue).tag(s)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        DBTextEditor(title: "Description", text: $description)

                        if saved {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.statusDone)
                                Text("Issue reported!")
                                    .font(.headlineSm)
                                    .foregroundColor(.statusDone)
                            }
                            .transition(.scale.combined(with: .opacity))
                        }

                        Button("Report Issue") {
                            let issue = Issue(
                                orderId: order.id,
                                title: "\(issueType.rawValue) — \(order.title)",
                                description: description,
                                type: issueType,
                                severity: severity
                            )
                            issueVM.add(issue)
                            orderVM.reportIssue(for: order, description: description.isEmpty ? issueType.rawValue : description)
                            withAnimation(.spring1) { saved = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                dismiss.wrappedValue.dismiss()
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Report Issue")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss.wrappedValue.dismiss() }
                }
            }
        }
    }
}

extension DateFormatter {
    static let shortDate: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd MMM yyyy"
        return f
    }()
}

extension Label where Title == Text, Icon == Image {
    init(_ text: String, formatter: DateFormatter) {
        self.init(DateFormatter.shortDate.string(from: Date()), systemImage: "calendar")
    }
}
