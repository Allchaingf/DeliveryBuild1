import SwiftUI
import Combine

// MARK: - AppState (EnvironmentObject)
class AppState: ObservableObject {
    @AppStorage("appTheme") var appTheme: String = "system"
    @AppStorage("currency") var currency: String = "USD"
    @AppStorage("areaUnit") var areaUnit: String = "m²"
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("activeProjectId") var activeProjectIdString: String = ""

    var colorScheme: ColorScheme? {
        switch appTheme {
        case "light": return .light
        case "dark":  return .dark
        default:      return nil
        }
    }

    var activeProjectId: UUID? {
        get { UUID(uuidString: activeProjectIdString) }
        set { activeProjectIdString = newValue?.uuidString ?? "" }
    }
}

// MARK: - ProjectViewModel
class ProjectViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var showAddProject = false
    @Published var selectedProject: Project?

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.projects),
           let decoded = try? JSONDecoder().decode([Project].self, from: data) {
            projects = decoded
        } else {
            projects = Project.sampleData
            save()
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.projects)
        }
    }

    func add(_ project: Project) {
        projects.insert(project, at: 0)
        save()
        logHistory(HistoryEntry(entityType: "Project", entityTitle: project.name, action: .created))
    }

    func update(_ project: Project) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            var p = project
            p.updatedAt = Date()
            projects[idx] = p
            save()
            logHistory(HistoryEntry(projectId: project.id, entityType: "Project", entityTitle: project.name, action: .updated))
        }
    }

    func archive(_ project: Project) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            projects[idx].isArchived = true
            save()
        }
    }

    func delete(_ project: Project) {
        projects.removeAll { $0.id == project.id }
        save()
    }

    var activeProjects: [Project] { projects.filter { !$0.isArchived } }
    var archivedProjects: [Project] { projects.filter { $0.isArchived } }

    private func logHistory(_ entry: HistoryEntry) {
        HistoryViewModel.shared.add(entry)
    }
}

// MARK: - OrderViewModel
class OrderViewModel: ObservableObject {
    @Published var orders: [Order] = []
    @Published var showAddOrder = false
    @Published var selectedOrder: Order?
    @Published var filterStatus: DeliveryStatus? = nil

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.orders),
           let decoded = try? JSONDecoder().decode([Order].self, from: data) {
            orders = decoded
        } else {
            orders = Order.sampleData
            save()
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(orders) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.orders)
        }
    }

    func add(_ order: Order) {
        orders.insert(order, at: 0)
        save()
        HistoryViewModel.shared.add(HistoryEntry(projectId: order.projectId, entityType: "Order", entityTitle: order.title, action: .created))
    }

    func update(_ order: Order) {
        if let idx = orders.firstIndex(where: { $0.id == order.id }) {
            orders[idx] = order
            save()
            HistoryViewModel.shared.add(HistoryEntry(projectId: order.projectId, entityType: "Order", entityTitle: order.title, action: .updated))
        }
    }

    func markDelivered(_ order: Order) {
        if let idx = orders.firstIndex(where: { $0.id == order.id }) {
            orders[idx].status = .delivered
            save()
            HistoryViewModel.shared.add(HistoryEntry(projectId: order.projectId, entityType: "Order", entityTitle: order.title, action: .completed))
        }
    }

    func reportIssue(for order: Order, description: String) {
        if let idx = orders.firstIndex(where: { $0.id == order.id }) {
            orders[idx].hasIssue = true
            orders[idx].issueDescription = description
            orders[idx].status = .delayed
            save()
        }
    }

    func delete(_ order: Order) {
        orders.removeAll { $0.id == order.id }
        save()
    }

    func filtered(projectId: UUID?) -> [Order] {
        var result = orders
        if let pid = projectId { result = result.filter { $0.projectId == pid } }
        if let status = filterStatus { result = result.filter { $0.status == status } }
        return result
    }

    var delayed: [Order] { orders.filter { $0.status == .delayed } }
    var withIssues: [Order] { orders.filter { $0.hasIssue } }
    var todayExpected: [Order] {
        orders.filter { Calendar.current.isDateInToday($0.expectedDate) }
    }

    func statusCounts() -> [DeliveryStatus: Int] {
        var counts: [DeliveryStatus: Int] = [:]
        DeliveryStatus.allCases.forEach { counts[$0] = 0 }
        orders.forEach { counts[$0.status, default: 0] += 1 }
        return counts
    }
}

// MARK: - SupplierViewModel
class SupplierViewModel: ObservableObject {
    @Published var suppliers: [Supplier] = []
    @Published var showAddSupplier = false
    @Published var selectedSupplier: Supplier?

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.suppliers),
           let decoded = try? JSONDecoder().decode([Supplier].self, from: data) {
            suppliers = decoded
        } else {
            suppliers = Supplier.sampleData
            save()
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(suppliers) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.suppliers)
        }
    }

    func add(_ supplier: Supplier) {
        suppliers.insert(supplier, at: 0)
        save()
    }

    func update(_ supplier: Supplier) {
        if let idx = suppliers.firstIndex(where: { $0.id == supplier.id }) {
            suppliers[idx] = supplier
            save()
        }
    }

    func delete(_ supplier: Supplier) {
        suppliers.removeAll { $0.id == supplier.id }
        save()
    }
}

// MARK: - TaskViewModel
class TaskViewModel: ObservableObject {
    @Published var tasks: [AppTask] = []
    @Published var showAddTask = false
    @Published var filter: TaskFilter = .all

    enum TaskFilter: String, CaseIterable {
        case all = "All"
        case today = "Today"
        case overdue = "Overdue"
        case done = "Done"
    }

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.tasks),
           let decoded = try? JSONDecoder().decode([AppTask].self, from: data) {
            tasks = decoded
        } else {
            tasks = AppTask.sampleData
            save()
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.tasks)
        }
    }

    func add(_ task: AppTask) {
        tasks.insert(task, at: 0)
        save()
        HistoryViewModel.shared.add(HistoryEntry(projectId: task.projectId, entityType: "Task", entityTitle: task.title, action: .created))
    }

    func update(_ task: AppTask) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx] = task
            save()
        }
    }

    func markDone(_ task: AppTask) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx].status = .done
            save()
            HistoryViewModel.shared.add(HistoryEntry(projectId: task.projectId, entityType: "Task", entityTitle: task.title, action: .completed))
        }
    }

    func delete(_ task: AppTask) {
        tasks.removeAll { $0.id == task.id }
        save()
    }

    var filtered: [AppTask] {
        switch filter {
        case .all:     return tasks.filter { $0.status != .done }
        case .today:   return tasks.filter { $0.isToday && $0.status != .done }
        case .overdue: return tasks.filter { $0.isOverdue }
        case .done:    return tasks.filter { $0.status == .done }
        }
    }

    var todayCount: Int { tasks.filter { $0.isToday && $0.status != .done }.count }
    var overdueCount: Int { tasks.filter { $0.isOverdue }.count }
}

// MARK: - RoomViewModel
class RoomViewModel: ObservableObject {
    @Published var rooms: [Room] = []

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.rooms),
           let decoded = try? JSONDecoder().decode([Room].self, from: data) {
            rooms = decoded
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(rooms) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.rooms)
        }
    }

    func add(_ room: Room) {
        rooms.insert(room, at: 0)
        save()
    }

    func update(_ room: Room) {
        if let idx = rooms.firstIndex(where: { $0.id == room.id }) {
            rooms[idx] = room
            save()
        }
    }

    func delete(_ room: Room) {
        rooms.removeAll { $0.id == room.id }
        save()
    }

    func rooms(for projectId: UUID) -> [Room] {
        rooms.filter { $0.projectId == projectId }
    }
}

// MARK: - RecordViewModel
class RecordViewModel: ObservableObject {
    @Published var records: [Record] = []

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.records),
           let decoded = try? JSONDecoder().decode([Record].self, from: data) {
            records = decoded
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.records)
        }
    }

    func add(_ record: Record) {
        records.insert(record, at: 0)
        save()
    }

    func update(_ record: Record) {
        if let idx = records.firstIndex(where: { $0.id == record.id }) {
            records[idx] = record
            save()
        }
    }

    func delete(_ record: Record) {
        records.removeAll { $0.id == record.id }
        save()
    }
}

// MARK: - IssueViewModel
class IssueViewModel: ObservableObject {
    @Published var issues: [Issue] = []

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.issues),
           let decoded = try? JSONDecoder().decode([Issue].self, from: data) {
            issues = decoded
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(issues) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.issues)
        }
    }

    func add(_ issue: Issue) {
        issues.insert(issue, at: 0)
        save()
    }

    func resolve(_ issue: Issue) {
        if let idx = issues.firstIndex(where: { $0.id == issue.id }) {
            issues[idx].isResolved = true
            issues[idx].resolvedAt = Date()
            save()
        }
    }

    func delete(_ issue: Issue) {
        issues.removeAll { $0.id == issue.id }
        save()
    }

    var open: [Issue] { issues.filter { !$0.isResolved } }
}

// MARK: - PhotoViewModel
class PhotoViewModel: ObservableObject {
    @Published var photos: [PhotoItem] = []
    @Published var selectedCategory: PhotoCategory? = nil

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.photos),
           let decoded = try? JSONDecoder().decode([PhotoItem].self, from: data) {
            photos = decoded
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(photos) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.photos)
        }
    }

    func add(_ photo: PhotoItem) {
        photos.insert(photo, at: 0)
        save()
    }

    func delete(_ photo: PhotoItem) {
        photos.removeAll { $0.id == photo.id }
        save()
    }

    var filtered: [PhotoItem] {
        guard let cat = selectedCategory else { return photos }
        return photos.filter { $0.category == cat }
    }
}

// MARK: - CalendarViewModel
class CalendarViewModel: ObservableObject {
    @Published var events: [CalEvent] = []
    @Published var selectedDate: Date = Date()

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.calEvents),
           let decoded = try? JSONDecoder().decode([CalEvent].self, from: data) {
            events = decoded
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(events) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.calEvents)
        }
    }

    func add(_ event: CalEvent) {
        events.insert(event, at: 0)
        save()
    }

    func delete(_ event: CalEvent) {
        events.removeAll { $0.id == event.id }
        save()
    }

    func events(for date: Date) -> [CalEvent] {
        events.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    func datesWithEvents() -> Set<String> {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return Set(events.map { formatter.string(from: $0.date) })
    }
}

// MARK: - HistoryViewModel (Singleton for cross-VM logging)
class HistoryViewModel: ObservableObject {
    static let shared = HistoryViewModel()
    @Published var entries: [HistoryEntry] = []

    private init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: PersistenceKeys.history),
           let decoded = try? JSONDecoder().decode([HistoryEntry].self, from: data) {
            entries = decoded
        }
    }

    func save() {
        let recent = Array(entries.prefix(200))
        if let encoded = try? JSONEncoder().encode(recent) {
            UserDefaults.standard.set(encoded, forKey: PersistenceKeys.history)
        }
    }

    func add(_ entry: HistoryEntry) {
        entries.insert(entry, at: 0)
        save()
        objectWillChange.send()
    }

    func filtered(projectId: UUID?) -> [HistoryEntry] {
        guard let pid = projectId else { return entries }
        return entries.filter { $0.projectId == pid }
    }
}

// MARK: - ReportsViewModel
class ReportsViewModel: ObservableObject {
    @Published var orderVM: OrderViewModel
    @Published var taskVM: TaskViewModel
    @Published var issueVM: IssueViewModel

    init(orderVM: OrderViewModel, taskVM: TaskViewModel, issueVM: IssueViewModel) {
        self.orderVM = orderVM
        self.taskVM = taskVM
        self.issueVM = issueVM
    }

    func deliveryRate() -> Double {
        let total = orderVM.orders.count
        guard total > 0 else { return 0 }
        let delivered = orderVM.orders.filter { $0.status == .delivered }.count
        return Double(delivered) / Double(total)
    }

    func issuesByType() -> [(IssueType, Int)] {
        IssueType.allCases.compactMap { type in
            let count = issueVM.issues.filter { $0.type == type }.count
            return count > 0 ? (type, count) : nil
        }
    }

    func taskCompletionRate() -> Double {
        let total = taskVM.tasks.count
        guard total > 0 else { return 0 }
        let done = taskVM.tasks.filter { $0.status == .done }.count
        return Double(done) / Double(total)
    }

    func generateReportText() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        let dateStr = formatter.string(from: Date())

        let totalOrders = orderVM.orders.count
        let deliveredOrders = orderVM.orders.filter { $0.status == .delivered }.count
        let delayedOrders = orderVM.orders.filter { $0.status == .delayed }.count
        let openIssues = issueVM.open.count
        let doneTasks = taskVM.tasks.filter { $0.status == .done }.count

        return """
        DELIVERY BUILD — REPORT
        Generated: \(dateStr)
        ────────────────────────
        ORDERS
        Total: \(totalOrders)
        Delivered: \(deliveredOrders)
        Delayed: \(delayedOrders)
        Delivery Rate: \(Int(deliveryRate() * 100))%

        ISSUES
        Open Issues: \(openIssues)

        TASKS
        Completed Tasks: \(doneTasks) / \(taskVM.tasks.count)
        Completion Rate: \(Int(taskCompletionRate() * 100))%
        ────────────────────────
        Delivery Build App
        """
    }
}
