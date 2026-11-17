import AppKit

@MainActor
final class IslandDisplayTarget {
  static let shared = IslandDisplayTarget()

  private let selectedScreenKey = "island.selectedScreenNumber"

  private init() {}

  var selectedScreenNumber: NSNumber? {
    UserDefaults.standard.object(forKey: selectedScreenKey) as? NSNumber
  }

  var selectedScreen: NSScreen? {
    if let selectedScreenNumber,
      let selected = NSScreen.screens.first(where: { $0.displayNumber == selectedScreenNumber })
    {
      return selected
    }
    return automaticScreen
  }

  var automaticScreen: NSScreen? {
    NSScreen.screens.first(where: \.hasNotch) ?? NSScreen.main ?? NSScreen.screens.first
  }

  func selectAutomatically() {
    UserDefaults.standard.removeObject(forKey: selectedScreenKey)
  }

  func select(_ screen: NSScreen) {
    UserDefaults.standard.set(screen.displayNumber, forKey: selectedScreenKey)
  }
}

extension NSScreen {
  var displayNumber: NSNumber? {
    deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
  }

  var hasNotch: Bool {
    auxiliaryTopLeftArea != nil && auxiliaryTopRightArea != nil
  }

  var luminaDisplayName: String {
    hasNotch ? "\(localizedName)（内置显示器）" : localizedName
  }
}
