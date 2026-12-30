import Carbon
import Foundation
import LangurCore

/// A keyboard layout enabled in the system.
struct InputSource {
    let id: String
    let name: String
    let badge: Badge

    @MainActor static var current: InputSource? {
        (TISCopyCurrentKeyboardInputSource()?.takeRetainedValue()).map(InputSource.init)
    }

    /// All enabled layouts, in the order of the system settings.
    @MainActor static var enabled: [InputSource] {
        let filter = [
            kTISPropertyInputSourceCategory!: kTISCategoryKeyboardInputSource!,
            kTISPropertyInputSourceIsSelectCapable!: kCFBooleanTrue!,
        ] as CFDictionary
        let list = TISCreateInputSourceList(filter, false)?.takeRetainedValue() as? [TISInputSource]
        return (list ?? []).map(InputSource.init)
    }

    init(id: String, name: String, badge: Badge) {
        self.id = id
        self.name = name
        self.badge = badge
    }

    private init(_ source: TISInputSource) {
        func property(_ key: CFString) -> AnyObject? {
            TISGetInputSourceProperty(source, key).map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
        }
        id = property(kTISPropertyInputSourceID) as? String ?? ""
        name = property(kTISPropertyLocalizedName) as? String ?? ""
        badge = Badge(languages: property(kTISPropertyInputSourceLanguages) as? [String] ?? [], fallbackName: name)
    }
}

/// Notifies about a layout change. Does not read keys.
@MainActor
final class InputSourceMonitor: NSObject {
    private let onChange: (InputSource) -> Void

    init(onChange: @escaping (InputSource) -> Void) {
        self.onChange = onChange
        super.init()
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(refresh),
            name: Notification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String),
            object: nil,
            suspensionBehavior: .deliverImmediately
        )
    }

    @objc func refresh() {
        if let source = InputSource.current { onChange(source) }
    }
}
