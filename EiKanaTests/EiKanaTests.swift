import Carbon
import Testing
@testable import EiKana
struct EiKanaTests {
    @Test(arguments: [ModifierKey.control, .command])
    func standaloneTap(key: ModifierKey) {
        let left = key == .control ? kVK_Control : kVK_Command
        let right = key == .control ? kVK_RightControl : kVK_RightCommand
        var tap = ModifierTap()
        for (code, output) in [(left, kVK_JIS_Eisu), (right, kVK_JIS_Kana)] {
            let down = tap.flagsChanged(key: key, code: Int64(code), flags: key.flag, timestamp: 0)
            let up = tap.flagsChanged(key: key, code: Int64(code), flags: [], timestamp: 200_000_000)
            #expect(down == nil)
            #expect(up == CGKeyCode(output))
        }
    }
    @Test func ignoresLongPressAndShortcuts() {
        var tap = ModifierTap()
        let left = Int64(kVK_Control)
        let right = Int64(kVK_RightControl)
        func change(_ code: Int64, _ flags: CGEventFlags, _ time: UInt64) {
            let output = tap.flagsChanged(key: .control, code: code, flags: flags, timestamp: time)
            #expect(output == nil)
        }
        change(left, [], 0)
        change(left, .maskControl, 1)
        change(left, [], 200_000_002)
        change(left, .maskControl, 300_000_000)
        tap.cancel()
        change(left, [], 300_000_001)
        change(left, [.maskControl, .maskShift], 400_000_000)
        change(left, [], 400_000_001)
        change(left, .maskControl, 500_000_000)
        change(right, .maskControl, 500_000_001)
        change(right, .maskControl, 500_000_002)
        change(left, [], 500_000_003)
    }
}
