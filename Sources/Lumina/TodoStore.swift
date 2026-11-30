import Foundation
import Observation

struct TodoItem: Codable, Identifiable, Hashable {
  var id = UUID()
  var title: String
  var category: String
  var isCompleted = false
  var createdAt = Date()

  private enum CodingKeys: String, CodingKey {
    case id
    case title
    case category
    case isCompleted
    case createdAt
  }

  init(title: String, category: String = "未分类") {
    self.title = title
    self.category = category
  }

  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
    title = try container.decode(String.self, forKey: .title)
    category = try container.decodeIfPresent(String.self, forKey: .category) ?? "未分类"
    isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
    createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
  }
}

@MainActor
@Observable
final class TodoStore {
  private enum StorageKey {
    static let items = "todo.items"
    static let categories = "todo.categories"
  }

  var items: [TodoItem] = []
  var categories: [String] = []

  init() {
    load()
  }

  var pendingItems: [TodoItem] {
    items.filter { !$0.isCompleted }
  }

  var allCategories: [String] {
    ["未分类"] + categories
  }

  var usedCategories: [String] {
    let itemCategories = Set(items.map(\.category))
    return allCategories.filter { itemCategories.contains($0) }
  }

  func add(title: String, category: String) {
    let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmedTitle.isEmpty else { return }
    items.insert(TodoItem(title: trimmedTitle, category: category), at: 0)
    persistItems()
  }

  @discardableResult
  func addCategory(name: String) -> String? {
    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmedName.isEmpty else { return nil }
    guard trimmedName != "未分类" else { return trimmedName }

    if let existing = categories.first(where: {
      $0.localizedCaseInsensitiveCompare(trimmedName) == .orderedSame
    }) {
      return existing
    }
    categories.append(trimmedName)
    persistCategories()
    return trimmedName
  }

  func toggle(_ item: TodoItem) {
    guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
    items[index].isCompleted.toggle()
    persistItems()
  }

  func delete(_ item: TodoItem) {
    items.removeAll { $0.id == item.id }
    persistItems()
  }

  private func load() {
    if let data = UserDefaults.standard.data(forKey: StorageKey.items),
      let decoded = try? JSONDecoder().decode([TodoItem].self, from: data)
    {
      items = decoded
    }
    categories = UserDefaults.standard.stringArray(forKey: StorageKey.categories) ?? []
  }

  private func persistItems() {
    guard let data = try? JSONEncoder().encode(items) else { return }
    UserDefaults.standard.set(data, forKey: StorageKey.items)
  }

  private func persistCategories() {
    UserDefaults.standard.set(categories, forKey: StorageKey.categories)
  }
}
