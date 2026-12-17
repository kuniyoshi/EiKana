import Carbon
import Foundation
enum ModifierKey: String {
    case control, command
    static let preferenceKey = "modifierKeyType"
    var flag: CGEventFlags {
        self == .control ? .maskControl : .maskCommand
    }
    func output(for code: Int64) -> CGKeyCode? {
        switch (self, Int(code)) {
        case (.control, kVK_Control), (.command, kVK_Command): CGKeyCode(kVK_JIS_Eisu)
        case (.control, kVK_RightControl), (.command, kVK_RightCommand): CGKeyCode(kVK_JIS_Kana)
        default: nil
        }
    }
}
struct ModifierTap {
    private var previousFlags: CGEventFlags = []
    private var pending: (code: Int64, start: CGEventTimestamp)?
    private static let maximumDuration: CGEventTimestamp = 200_000_000 // 0.2 秒（ナノ秒）
    mutating func cancel() {
        pending = nil
    }
    mutating func flagsChanged(key: ModifierKey, code: Int64, flags: CGEventFlags,
                               timestamp: CGEventTimestamp) -> CGKeyCode? {
        let previous = pending
        defer { previousFlags = flags }
        pending = nil
        guard let output = key.output(for: code),
              flags.intersection([.maskControl, .maskCommand, .maskShift, .maskAlternate, .maskSecondaryFn])
                .subtracting(key.flag).isEmpty else { return nil }
        if flags.contains(key.flag) {
            if !previousFlags.contains(key.flag) {
                pending = (code, timestamp)
            }
            return nil
        }
        guard let previous, previous.code == code, timestamp >= previous.start,
              timestamp - previous.start <= Self.maximumDuration else { return nil }
        return output
    }
}
final class IMEManager {
    private var tap: CFMachPort?
    private var gesture = ModifierTap()
    init() {
        let mask: CGEventMask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.flagsChanged.rawValue)
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { _, type, event, context in
                if let context {
                    let manager = Unmanaged<IMEManager>.fromOpaque(context).takeUnretainedValue()
                    manager.handle(type, event)
                }
                return .passUnretained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ), let source = CFMachPortCreateRunLoopSource(nil, tap, 0) else { return }
        self.tap = tap
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }
    deinit {
        if let tap {
            CFMachPortInvalidate(tap)
        }
    }
    private func handle(_ type: CGEventType, _ event: CGEvent) {
        guard type == .flagsChanged else {
            gesture.cancel()
            if type == .tapDisabledByTimeout, let tap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return
        }
        let preference = UserDefaults.standard.string(forKey: ModifierKey.preferenceKey)
        let key = preference.flatMap(ModifierKey.init(rawValue:)) ?? .control
        guard let output = gesture.flagsChanged(
            key: key, code: event.getIntegerValueField(.keyboardEventKeycode),
            flags: event.flags, timestamp: event.timestamp
        ), let source = CGEventSource(stateID: .hidSystemState) else { return }
        for down in [true, false] {
            CGEvent(keyboardEventSource: source, virtualKey: output, keyDown: down)?
                .post(tap: .cghidEventTap)
        }
    }
}
