import SwiftUI

// MARK: - Tasks View
struct TasksView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @EnvironmentObject var projectVM: ProjectViewModel
    @State private var showAddTask = false
    @State private var selectedTask: AppTask? = nil
    @State private var animateList = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Tasks")
                    .font(.displayMedium)
                    .foregroundColor(.textPrimary)
                Spacer()
                Button { showAddTask = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.accentBlue)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 8)
            .background(Color.bgPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(TaskViewModel.TaskFilter.allCases, id: \.self) { filter in
                        FilterChip(
                            title: filter.rawValue,
                            isSelected: taskVM.filter == filter,
                            color: .accentBlue
                        ) {
                            withAnimation(.spring1) { taskVM.filter = filter }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .background(Color.cardWhite.shadow(color: .shadow, radius: 4, y: 2))

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 10) {
                    if taskVM.filtered.isEmpty {
                        EmptyStateView(
                            icon: "checkmark.circle",
                            title: "No tasks",
                            subtitle: taskVM.filter == .done ? "No completed tasks yet" : "Add a task to get started",
                            action: taskVM.filter != .done ? { showAddTask = true } : nil,
                            actionTitle: "Add Task"
                        )
                        .padding(.top, 60)
                    } else {
                        ForEach(Array(taskVM.filtered.enumerated()), id: \.element.id) { idx, task in
                            TaskCard(
                                task: task,
                                onMarkDone: { taskVM.markDone(task) },
                                onDelete: { taskVM.delete(task) },
                                onTap: { selectedTask = task }
                            )
                            .padding(.horizontal, 16)
                            .offset(y: animateList ? 0 : 20)
                            .opacity(animateList ? 1 : 0)
                            .animation(.spring1.delay(Double(idx) * 0.04), value: animateList)
                        }
                    }
                    Spacer(minLength: 100)
                }
                .padding(.top, 12)
            }
            .background(Color.bgPrimary)
        }
        .background(Color.bgPrimary.ignoresSafeArea())
        .sheet(isPresented: $showAddTask) {
            AddTaskView(viewModel: taskVM, projectVM: projectVM)
        }
        .sheet(item: $selectedTask) { task in
            TaskDetailView(task: task, taskVM: taskVM)
        }
        .onAppear {
            withAnimation(.spring1.delay(0.1)) { animateList = true }
        }
    }
}

struct TaskCard: View {
    let task: AppTask
    let onMarkDone: () -> Void
    let onDelete: () -> Void
    let onTap: () -> Void
    @State private var checkScale: CGFloat = 1

    var priorityColor: Color {
        switch task.priority {
        case 3: return .statusError
        case 2: return .statusWarn
        default: return .accentBlueSoft
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            // Priority stripe
            RoundedRectangle(cornerRadius: 2)
                .fill(priorityColor)
                .frame(width: 4, height: 50)

            // Checkbox
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    checkScale = 1.3
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        checkScale = 1
                        onMarkDone()
                    }
                }
            } label: {
                Image(systemName: task.status == .done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(task.status == .done ? .statusDone : .textInactive)
                    .scaleEffect(checkScale)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.headlineSm)
                    .foregroundColor(.textPrimary)
                    .strikethrough(task.status == .done)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.system(size: 11))
                        .foregroundColor(task.isOverdue ? .statusError : .textInactive)
                    Text(DateFormatter.shortDate.string(from: task.dueDate))
                        .font(.caption)
                        .foregroundColor(task.isOverdue ? .statusError : .textSecondary)
                    if task.isOverdue {
                        Text("Overdue")
                            .font(.caption)
                            .foregroundColor(.statusError)
                            .padding(.horizontal, 6)
                            .background(Color.statusError.opacity(0.1).cornerRadius(4))
                    }
                }
            }

            Spacer()

            TaskStatusBadge(status: task.status)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.cardWhite)
                .shadow(color: .shadow, radius: 5, y: 2)
        )
        .onTapGesture { onTap() }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) { onDelete() } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

struct AddTaskView: View {
    @ObservedObject var viewModel: TaskViewModel
    @ObservedObject var projectVM: ProjectViewModel
    @Environment(\.presentationMode) var dismiss

    @State private var title = ""
    @State private var notes = ""
    @State private var dueDate = Date()
    @State private var priority = 2
    @State private var selectedProjectId: UUID? = nil
    @State private var saved = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    DBTextField(title: "Task Title", text: $title)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Priority")
                            .font(.bodySm)
                            .foregroundColor(.textSecondary)
                        Picker("Priority", selection: $priority) {
                            Text("Low").tag(1)
                            Text("Medium").tag(2)
                            Text("High").tag(3)
                        }
                        .pickerStyle(.segmented)
                    }

                    DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
                        .font(.bodyMd)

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
                        .background(Color.bgSecondary.cornerRadius(10))
                    }

                    DBTextEditor(title: "Notes", text: $notes)

                    if saved {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                            Text("Task saved!").font(.headlineSm).foregroundColor(.statusDone)
                        }
                        .transition(.scale.combined(with: .opacity))
                    }

                    Button("Add Task") {
                        guard !title.isEmpty else { return }
                        let task = AppTask(
                            projectId: selectedProjectId,
                            title: title,
                            notes: notes,
                            dueDate: dueDate,
                            status: .pending,
                            priority: priority
                        )
                        viewModel.add(task)
                        withAnimation(.spring1) { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            dismiss.wrappedValue.dismiss()
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(title.isEmpty)
                    .opacity(title.isEmpty ? 0.5 : 1)
                }
                .padding(16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Add Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss.wrappedValue.dismiss() }
                }
            }
        }
    }
}

struct TaskDetailView: View {
    let task: AppTask
    @ObservedObject var taskVM: TaskViewModel
    @Environment(\.presentationMode) var dismiss
    @State private var editedTitle: String
    @State private var editedNotes: String
    @State private var editedDue: Date
    @State private var isEditing = false
    @State private var saved = false

    init(task: AppTask, taskVM: TaskViewModel) {
        self.task = task
        self.taskVM = taskVM
        _editedTitle = State(initialValue: task.title)
        _editedNotes = State(initialValue: task.notes)
        _editedDue = State(initialValue: task.dueDate)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    if isEditing {
                        VStack(spacing: 16) {
                            DBTextField(title: "Title", text: $editedTitle)
                            DatePicker("Due Date", selection: $editedDue, displayedComponents: .date)
                            DBTextEditor(title: "Notes", text: $editedNotes)

                            if saved {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                                    Text("Saved!").foregroundColor(.statusDone).font(.headlineSm)
                                }
                            }

                            Button("Save Changes") {
                                var updated = task
                                updated.title = editedTitle
                                updated.notes = editedNotes
                                updated.dueDate = editedDue
                                taskVM.update(updated)
                                withAnimation(.spring1) { saved = true }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                                    isEditing = false
                                    saved = false
                                }
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        }
                        .padding(.horizontal, 16)
                    } else {
                        CardView {
                            VStack(spacing: 14) {
                                DetailRow(icon: "checkmark.circle", label: "Status", value: task.status.rawValue)
                                Divider()
                                DetailRow(icon: "calendar", label: "Due Date", value: DateFormatter.shortDate.string(from: task.dueDate))
                                if !task.notes.isEmpty {
                                    Divider()
                                    DetailRow(icon: "note.text", label: "Notes", value: task.notes)
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        HStack(spacing: 10) {
                            Button("Mark Done") {
                                taskVM.markDone(task)
                                dismiss.wrappedValue.dismiss()
                            }
                            .buttonStyle(SuccessButtonStyle())

                            Button("Edit") {
                                withAnimation(.spring1) { isEditing = true }
                            }
                            .buttonStyle(SecondaryButtonStyle())
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.top, 16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle(task.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss.wrappedValue.dismiss() }
                }
            }
        }
    }
}

// MARK: - Calendar View
struct CalendarViewScreen: View {
    @EnvironmentObject var calendarVM: CalendarViewModel
    @State private var showAddEvent = false
    @State private var selectedDate = Date()

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Calendar")
                    .font(.displayMedium)
                    .foregroundColor(.textPrimary)
                Spacer()
                Button { showAddEvent = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.accentBlue)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 4)
            .background(Color.bgPrimary)

            VStack(spacing: 0) {
                // Month navigation
                HStack {
                    Button {
                        if let newDate = Calendar.current.date(byAdding: .month, value: -1, to: selectedDate) {
                            withAnimation(.spring1) { selectedDate = newDate }
                        }
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.accentBlue)
                    }

                    Spacer()

                    Text(selectedDate, formatter: DateFormatter.monthYear)
                        .font(.displaySmall)
                        .foregroundColor(.textPrimary)

                    Spacer()

                    Button {
                        if let newDate = Calendar.current.date(byAdding: .month, value: 1, to: selectedDate) {
                            withAnimation(.spring1) { selectedDate = newDate }
                        }
                    } label: {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.accentBlue)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                // Weekday headers
                HStack(spacing: 0) {
                    ForEach(["S","M","T","W","T","F","S"], id: \.self) { d in
                        Text(d)
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 8)

                // Calendar grid
                CalendarGrid(
                    month: selectedDate,
                    selectedDate: $selectedDate,
                    eventDates: calendarVM.datesWithEvents()
                )
                .padding(.horizontal, 8)

                Divider().padding(.top, 8)

                // Events for selected date
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(selectedDate, formatter: DateFormatter.fullDate)
                                .font(.headlineMd)
                                .foregroundColor(.textPrimary)
                            Spacer()
                            Button("Today") {
                                withAnimation(.spring1) { selectedDate = Date() }
                            }
                            .font(.bodySm)
                            .foregroundColor(.accentBlue)
                        }

                        let events = calendarVM.events(for: selectedDate)
                        if events.isEmpty {
                            Text("No events this day")
                                .font(.bodySm)
                                .foregroundColor(.textSecondary)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(events) { event in
                                EventRow(event: event, onDelete: { calendarVM.delete(event) })
                            }
                        }
                    }
                    .padding(16)
                    Spacer(minLength: 100)
                }
                .background(Color.bgPrimary)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
        }
        .background(Color.bgPrimary.ignoresSafeArea())
        .sheet(isPresented: $showAddEvent) {
            AddEventView(viewModel: calendarVM, initialDate: selectedDate)
        }
    }
}

struct CalendarGrid: View {
    let month: Date
    @Binding var selectedDate: Date
    let eventDates: Set<String>

    var days: [Date?] {
        let calendar = Calendar.current
        guard let range = calendar.range(of: .day, in: .month, for: month),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: month)) else {
            return []
        }
        let firstWeekday = calendar.component(.weekday, from: firstDay) - 1
        var result: [Date?] = Array(repeating: nil, count: firstWeekday)
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                result.append(date)
            }
        }
        return result
    }

    let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible()), count: 7)
        LazyVGrid(columns: columns, spacing: 4) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                if let date = date {
                    let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                    let isToday = Calendar.current.isDateInToday(date)
                    let hasEvent = eventDates.contains(formatter.string(from: date))

                    Button {
                        withAnimation(.spring1) { selectedDate = date }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isSelected ? Color.accentBlue : isToday ? Color.accentBlue.opacity(0.1) : Color.clear)
                                .frame(width: 36, height: 36)

                            Text("\(Calendar.current.component(.day, from: date))")
                                .font(.system(size: 14, weight: isSelected || isToday ? .semibold : .regular, design: .rounded))
                                .foregroundColor(isSelected ? .white : isToday ? .accentBlue : .textPrimary)

                            if hasEvent && !isSelected {
                                Circle()
                                    .fill(Color.accentOrange)
                                    .frame(width: 5, height: 5)
                                    .offset(y: 14)
                            }
                        }
                    }
                } else {
                    Color.clear.frame(height: 36)
                }
            }
        }
    }
}

struct EventRow: View {
    let event: CalEvent
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 4)
                .fill(event.type.color)
                .frame(width: 4, height: 44)

            Image(systemName: event.type.icon)
                .font(.system(size: 16))
                .foregroundColor(event.type.color)

            VStack(alignment: .leading, spacing: 2) {
                Text(event.title)
                    .font(.headlineSm)
                    .foregroundColor(.textPrimary)
                Text(event.type.rawValue)
                    .font(.bodySm)
                    .foregroundColor(.textSecondary)
            }
            Spacer()
        }
        .padding(12)
        .background(Color.cardWhite.cornerRadius(12))
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) { onDelete() } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

struct AddEventView: View {
    @ObservedObject var viewModel: CalendarViewModel
    let initialDate: Date
    @Environment(\.presentationMode) var dismiss

    @State private var title = ""
    @State private var date: Date
    @State private var type: CalEventType = .delivery
    @State private var notes = ""
    @State private var saved = false

    init(viewModel: CalendarViewModel, initialDate: Date) {
        self.viewModel = viewModel
        self.initialDate = initialDate
        _date = State(initialValue: initialDate)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    DBTextField(title: "Event Title", text: $title)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Type")
                            .font(.bodySm)
                            .foregroundColor(.textSecondary)
                        Picker("Type", selection: $type) {
                            ForEach(CalEventType.allCases, id: \.self) { t in
                                Text(t.rawValue).tag(t)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    DBTextEditor(title: "Notes", text: $notes)

                    if saved {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                            Text("Event added!").font(.headlineSm).foregroundColor(.statusDone)
                        }
                        .transition(.scale.combined(with: .opacity))
                    }

                    Button("Add Event") {
                        guard !title.isEmpty else { return }
                        let event = CalEvent(title: title, date: date, type: type, notes: notes)
                        viewModel.add(event)
                        withAnimation(.spring1) { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            dismiss.wrappedValue.dismiss()
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(title.isEmpty)
                    .opacity(title.isEmpty ? 0.5 : 1)
                }
                .padding(16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Add Event")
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
    static let monthYear: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f
    }()
    static let fullDate: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .full
        return f
    }()
}

// MARK: - More Tab
struct MoreView: View {
    @EnvironmentObject var projectVM: ProjectViewModel
    @EnvironmentObject var supplierVM: SupplierViewModel
    @EnvironmentObject var issueVM: IssueViewModel
    @EnvironmentObject var photoVM: PhotoViewModel

    @State private var activeSection: MoreSection? = nil

    enum MoreSection: String, Identifiable {
        case projects, suppliers, photos, reports, history, notifications, settings
        var id: String { rawValue }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("More")
                    .font(.displayMedium)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 8)
            .background(Color.bgPrimary)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(moreItems, id: \.title) { item in
                        Button {
                            activeSection = item.section
                        } label: {
                            MoreRow(icon: item.icon, title: item.title, subtitle: item.subtitle, color: item.color)
                        }
                        .padding(.horizontal, 16)
                    }
                    Spacer(minLength: 100)
                }
                .padding(.top, 8)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
        }
        .background(Color.bgPrimary.ignoresSafeArea())
        .sheet(item: $activeSection) { section in
            sheetForSection(section)
        }
    }

    var moreItems: [(icon: String, title: String, subtitle: String, color: Color, section: MoreSection)] {
        [
            ("building.2.fill", "Projects", "\(projectVM.activeProjects.count) active", .accentBlue, .projects),
            ("person.2.fill", "Suppliers", "\(supplierVM.suppliers.count) contacts", .accentOrange, .suppliers),
            ("photo.fill.on.rectangle.fill", "Photos", "\(photoVM.photos.count) items", .statusDone, .photos),
            ("chart.bar.fill", "Reports", "Analytics & export", Color(hex: "#8B5CF6"), .reports),
            ("clock.fill", "History", "Activity log", .textSecondary, .history),
            ("bell.fill", "Notifications", "Reminders setup", .statusWarn, .notifications),
            ("gearshape.fill", "Settings", "Theme, units, backup", Color(hex: "#64748B"), .settings)
        ]
    }

    @ViewBuilder
    func sheetForSection(_ section: MoreSection) -> some View {
        switch section {
        case .projects:      ProjectsView()
        case .suppliers:     SuppliersView()
        case .photos:        PhotosView()
        case .reports:       ReportsView()
        case .history:       HistoryView()
        case .notifications: NotificationsView()
        case .settings:      SettingsView()
        }
    }
}

struct MoreRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 10)
                .fill(color.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(color)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headlineSm)
                    .foregroundColor(.textPrimary)
                Text(subtitle)
                    .font(.bodySm)
                    .foregroundColor(.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13))
                .foregroundColor(.textInactive)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.cardWhite)
                .shadow(color: .shadow, radius: 5, y: 2)
        )
    }
}
