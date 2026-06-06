import CoreData

// MARK: - Persistence Controller
// Manages the Core Data stack for Planer

final class PersistenceController: ObservableObject {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    // MARK: - Init

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "PolarisDataModel")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { [weak self] _, error in
            if let error = error as NSError? {
                fatalError("Core Data failed to load: \(error), \(error.userInfo)")
            }
            // Merge policies and context config
            self?.container.viewContext.automaticallyMergesChangesFromParent = true
            self?.container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        }
    }

    // MARK: - Preview Helper

    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.viewContext

        // Create sample plans for previews
        let samplePlan = PlanEntity(context: context)
        samplePlan.id = UUID()
        samplePlan.name = "iOS Development Roadmap"
        samplePlan.rawInput = "Week 1: Swift Basics\nWeek 2: SwiftUI\nWeek 3: Networking\nWeek 4: Project"
        samplePlan.startDate = Date()
        samplePlan.createdAt = Date()

        let phases: [(String, String, Int32, Int32, Int32)] = [
            ("Phase 1: Swift Fundamentals", "Learn Swift syntax, optionals, closures, protocols", 1, 7, 0),
            ("Phase 2: SwiftUI Basics", "Views, modifiers, state management, navigation", 8, 14, 1),
            ("Phase 3: Networking & Data", "URLSession, Codable, async/await, API integration", 15, 21, 2),
            ("Phase 4: Final Project", "Build a complete iOS app from scratch", 22, 30, 3),
        ]

        for (title, desc, dayStart, dayEnd, order) in phases {
            let phase = PlanPhase(context: context)
            phase.id = UUID()
            phase.title = title
            phase.desc = desc
            phase.dayStart = dayStart
            phase.dayEnd = dayEnd
            phase.sortOrder = order
            phase.isCompleted = order < 1
            phase.plan = samplePlan
        }

        // Sample daily logs
        for dayOffset in 0..<5 {
            let log = DailyLog(context: context)
            log.id = UUID()
            log.date = Calendar.current.date(byAdding: .day, value: -dayOffset, to: Date()) ?? Date()
            log.summary = "Studied closures and enums for 2.5 hours. Completed exercises 1-10."
            log.isComplete = true
            log.plan = samplePlan
        }

        try? context.save()
        return controller
    }()

    // MARK: - Save

    func save() {
        let context = container.viewContext
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            print("Core Data save error: \(error.localizedDescription)")
        }
    }

    // MARK: - Background Context

    func newBackgroundContext() -> NSManagedObjectContext {
        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }
}
