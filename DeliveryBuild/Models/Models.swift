import SwiftUI
import Foundation

// MARK: - Delivery Status
enum DeliveryStatus: String, Codable, CaseIterable {
    case ordered   = "Ordered"
    case shipped   = "Shipped"
    case inTransit = "In Transit"
    case delivered = "Delivered"
    case delayed   = "Delayed"

    var color: Color {
        switch self {
        case .ordered:   return .accentBlueSoft
        case .shipped:   return .accentBlue
        case .inTransit: return .accentOrange
        case .delivered: return .statusDone
        case .delayed:   return .statusError
        }
    }

    var icon: String {
        switch self {
        case .ordered:   return "cart.fill"
        case .shipped:   return "shippingbox.fill"
        case .inTransit: return "truck.box.fill"
        case .delivered: return "checkmark.circle.fill"
        case .delayed:   return "exclamationmark.triangle.fill"
        }
    }
}

// MARK: - Task Status
enum TaskStatus: String, Codable, CaseIterable {
    case pending   = "Pending"
    case inProgress = "In Progress"
    case done      = "Done"
    case overdue   = "Overdue"

    var color: Color {
        switch self {
        case .pending:    return .accentBlueSoft
        case .inProgress: return .accentOrange
        case .done:       return .statusDone
        case .overdue:    return .statusError
        }
    }
}

// MARK: - Project
struct Project: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var objectType: String
    var address: String
    var startDate: Date
    var notes: String
    var isArchived: Bool = false
    var updatedAt: Date = Date()

    static var sampleData: [Project] {
        [
            Project(name: "Apartment Renovation", objectType: "Residential", address: "ul. Lenina 12, apt 45", startDate: Date().addingTimeInterval(-86400 * 30), notes: "Full renovation, 3 rooms"),
            Project(name: "Office Fit-out", objectType: "Commercial", address: "pr. Mira 88, floor 3", startDate: Date().addingTimeInterval(-86400 * 15), notes: "Open space office renovation")
        ]
    }
}

// MARK: - Room/Zone
struct Room: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID
    var name: String
    var floor: String
    var area: String
    var notes: String
    var status: String = "In Progress"
    var recordsCount: Int = 0
    var coverPhotoData: Data?
}

// MARK: - Order
struct Order: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID
    var title: String
    var supplierName: String
    var orderDate: Date
    var expectedDate: Date
    var status: DeliveryStatus
    var notes: String
    var photoData: [Data] = []
    var linkedTaskId: UUID?
    var hasIssue: Bool = false
    var issueDescription: String = ""

    static var sampleData: [Order] {
        let projectId = Project.sampleData[0].id
        return [
            Order(id: UUID(), projectId: projectId, title: "Floor Tiles 60x60", supplierName: "CeramicPro", orderDate: Date().addingTimeInterval(-86400*5), expectedDate: Date().addingTimeInterval(86400*2), status: .inTransit, notes: "600 pcs, matte finish"),
            Order(id: UUID(), projectId: projectId, title: "Paint Interior White", supplierName: "ColorMix", orderDate: Date().addingTimeInterval(-86400*3), expectedDate: Date().addingTimeInterval(86400*5), status: .shipped, notes: "20L x 4 cans"),
            Order(id: UUID(), projectId: projectId, title: "Laminate Flooring", supplierName: "WoodPlus", orderDate: Date().addingTimeInterval(-86400*10), expectedDate: Date().addingTimeInterval(-86400*2), status: .delayed, notes: "Oak pattern, 45 sqm", hasIssue: true, issueDescription: "Supplier delayed shipment by 5 days")
        ]
    }
}

// MARK: - Supplier
struct Supplier: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var contactPerson: String
    var phone: String
    var email: String
    var category: String
    var rating: Int = 3
    var notes: String
    var ordersCount: Int = 0

    static var sampleData: [Supplier] {
        [
            Supplier(id: UUID(), name: "CeramicPro", contactPerson: "Ivan Petrov", phone: "+7 900 123 4567", email: "ivan@ceramicpro.ru", category: "Tiles", rating: 4, notes: "Reliable, usually on time", ordersCount: 3),
            Supplier(id: UUID(), name: "ColorMix", contactPerson: "Anna Sidorova", phone: "+7 900 234 5678", email: "anna@colormix.ru", category: "Paints", rating: 5, notes: "Best quality paints", ordersCount: 5),
            Supplier(id: UUID(), name: "WoodPlus", contactPerson: "Sergei Kozlov", phone: "+7 900 345 6789", email: "sk@woodplus.ru", category: "Flooring", rating: 2, notes: "Has had delays in past", ordersCount: 2)
        ]
    }
}

// MARK: - Task
struct AppTask: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID?
    var orderId: UUID?
    var title: String
    var notes: String
    var dueDate: Date
    var status: TaskStatus
    var priority: Int = 1 // 1=Low, 2=Med, 3=High
    var createdAt: Date = Date()

    var isToday: Bool {
        Calendar.current.isDateInToday(dueDate)
    }

    var isOverdue: Bool {
        dueDate < Date() && status != .done
    }

    static var sampleData: [AppTask] {
        let projectId = Project.sampleData[0].id
        return [
            AppTask(id: UUID(), projectId: projectId, title: "Confirm tile delivery date", notes: "Call CeramicPro to confirm", dueDate: Date(), status: .pending, priority: 3),
            AppTask(id: UUID(), projectId: projectId, title: "Check paint quantities", notes: "Verify 80L total is enough", dueDate: Date().addingTimeInterval(86400), status: .inProgress, priority: 2),
            AppTask(id: UUID(), projectId: projectId, title: "Order door handles", notes: "Brushed nickel finish x8", dueDate: Date().addingTimeInterval(-86400), status: .overdue, priority: 3)
        ]
    }
}

// MARK: - Record
struct Record: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID
    var roomId: UUID?
    var title: String
    var roomName: String
    var date: Date
    var category: String
    var value: String
    var comment: String
    var status: String = "Active"
    var photoData: Data?
}

// MARK: - Issue
struct Issue: Identifiable, Codable {
    var id: UUID = UUID()
    var orderId: UUID?
    var projectId: UUID?
    var title: String
    var description: String
    var type: IssueType
    var severity: IssueSeverity
    var resolvedAt: Date?
    var createdAt: Date = Date()
    var isResolved: Bool = false
}

enum IssueType: String, Codable, CaseIterable {
    case wrongItem    = "Wrong Item"
    case damaged      = "Damaged"
    case delayed      = "Delayed"
    case missing      = "Missing"
    case other        = "Other"
}

enum IssueSeverity: String, Codable, CaseIterable {
    case low    = "Low"
    case medium = "Medium"
    case high   = "High"

    var color: Color {
        switch self {
        case .low:    return .statusDone
        case .medium: return .statusWarn
        case .high:   return .statusError
        }
    }
}

// MARK: - Photo Item
struct PhotoItem: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID?
    var orderId: UUID?
    var category: PhotoCategory
    var imageData: Data
    var caption: String
    var date: Date = Date()
}

enum PhotoCategory: String, Codable, CaseIterable {
    case before   = "Before"
    case problem  = "Problem"
    case progress = "Progress"
    case after    = "After"

    var color: Color {
        switch self {
        case .before:   return .accentBlueSoft
        case .problem:  return .statusError
        case .progress: return .accentOrange
        case .after:    return .statusDone
        }
    }

    var icon: String {
        switch self {
        case .before:   return "clock.fill"
        case .problem:  return "exclamationmark.triangle.fill"
        case .progress: return "arrow.triangle.2.circlepath"
        case .after:    return "checkmark.seal.fill"
        }
    }
}

// MARK: - Calendar Event
struct CalEvent: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var date: Date
    var type: CalEventType
    var notes: String
    var projectId: UUID?
}

enum CalEventType: String, Codable, CaseIterable {
    case delivery  = "Delivery"
    case task      = "Task"
    case deadline  = "Deadline"
    case check     = "Check"

    var color: Color {
        switch self {
        case .delivery: return .accentBlue
        case .task:     return .accentOrange
        case .deadline: return .statusError
        case .check:    return .statusDone
        }
    }

    var icon: String {
        switch self {
        case .delivery: return "shippingbox.fill"
        case .task:     return "checkmark.circle.fill"
        case .deadline: return "exclamationmark.triangle.fill"
        case .check:    return "magnifyingglass"
        }
    }
}

// MARK: - History Entry
struct HistoryEntry: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID?
    var entityType: String
    var entityTitle: String
    var action: HistoryAction
    var date: Date = Date()
}

enum HistoryAction: String, Codable {
    case created   = "Created"
    case updated   = "Updated"
    case completed = "Completed"
    case deleted   = "Deleted"
}

// MARK: - Persistence Keys
struct PersistenceKeys {
    static let projects      = "db_projects"
    static let rooms         = "db_rooms"
    static let orders        = "db_orders"
    static let suppliers     = "db_suppliers"
    static let tasks         = "db_tasks"
    static let records       = "db_records"
    static let issues        = "db_issues"
    static let photos        = "db_photos"
    static let calEvents     = "db_cal_events"
    static let history       = "db_history"
}
