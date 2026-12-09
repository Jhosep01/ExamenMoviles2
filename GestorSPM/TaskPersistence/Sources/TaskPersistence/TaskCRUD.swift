import CoreData

public enum TaskCRUD {

    @discardableResult
    public static func create(name: String, in context: NSManagedObjectContext) throws -> NSManagedObject {
        let task = NSEntityDescription.insertNewObject(forEntityName: "Task", into: context)
        task.setValue(name, forKey: "name")
        try context.save()
        return task
    }

    public static func read(in context: NSManagedObjectContext) throws -> [NSManagedObject] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "Task")
        return try context.fetch(request)
    }

    public static func update(task: NSManagedObject, newName: String, in context: NSManagedObjectContext) throws {
        task.setValue(newName, forKey: "name")
        try context.save()
    }

    public static func delete(task: NSManagedObject, in context: NSManagedObjectContext) throws {
        context.delete(task)
        try context.save()
    }
}
