//
//  DatabaseManager.swift
//  MatchApp
//
//  Created by Pujitha Kadiyala on 4/10/26.
//

import CoreData
import Foundation
import Combine

class DatabaseManager: ObservableObject {

    // MARK: - Singleton
    static let shared = DatabaseManager()

    // MARK: - Core Data Stack
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "MatchApp")

        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("CoreData store failed: \(error)")
            }
        }
        return container
    }()

    var context: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    // MARK: - Published (UI updates automatically)
    @Published var savedIDs: Set<String> = []

    private init() {
        refreshSavedIDs()
    }

    // MARK: - CRUD Operations

    /// Save a venue
    func save(venue: Venue) {
        guard !isSaved(id: venue.id) else { return }

        let obj = NSEntityDescription.insertNewObject(
            forEntityName: "SavedMatchEntity",
            into: context
        )

        obj.setValue(venue.id, forKey: "id")
        obj.setValue(venue.name, forKey: "name")
        obj.setValue(venue.displayAddress, forKey: "address")
        obj.setValue(venue.primaryCategory, forKey: "category")

        saveContext()
        refreshSavedIDs()
    }

    /// Delete by ID
    func delete(id: String) {
        let request = fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)

        if let results = try? context.fetch(request),
           let obj = results.first {
            context.delete(obj)
            saveContext()
            refreshSavedIDs()
        }
    }

    /// Toggle save/remove
    func toggle(venue: Venue) {
        if isSaved(id: venue.id) {
            delete(id: venue.id)
        } else {
            save(venue: venue)
        }
    }

    /// Check saved
    func isSaved(id: String) -> Bool {
        savedIDs.contains(id)
    }

    /// Fetch all saved matches (mapped to struct)
    func fetchAll() -> [SavedMatch] {
        let request = fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "name", ascending: true)
        ]

        guard let results = try? context.fetch(request) else { return [] }

        return results.map {
            SavedMatch(
                id: $0.value(forKey: "id") as? String ?? "",
                name: $0.value(forKey: "name") as? String ?? "",
                address: $0.value(forKey: "address") as? String ?? "",
                category: $0.value(forKey: "category") as? String ?? ""
            )
        }
    }

    // MARK: - Helpers

    private func fetchRequest() -> NSFetchRequest<NSManagedObject> {
        NSFetchRequest<NSManagedObject>(entityName: "SavedMatchEntity")
    }

    private func saveContext() {
        if context.hasChanges {
            try? context.save()
        }
    }

    private func refreshSavedIDs() {
        let request = fetchRequest()
        let results = (try? context.fetch(request)) ?? []

        savedIDs = Set(results.compactMap {
            $0.value(forKey: "id") as? String
        })
    }
}
