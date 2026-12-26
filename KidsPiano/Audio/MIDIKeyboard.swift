import CoreMIDI
import Observation

/// Listens to a real keyboard plugged in over USB. Any keyboard that speaks standard MIDI works.
@MainActor
@Observable
final class MIDIKeyboard {
    enum KeyEvent: Equatable {
        case down(Int)
        case up(Int)
    }

    /// The name of the connected keyboard, or nil when there is none.
    private(set) var name: String?
    /// The last key pressed, so a grown-up can check that the cable works.
    private(set) var lastKey: Int?

    /// Set by the screen that is showing.
    @ObservationIgnored var onDown: ((Int) -> Void)?
    @ObservationIgnored var onUp: ((Int) -> Void)?

    @ObservationIgnored private var client = MIDIClientRef()
    @ObservationIgnored private var port = MIDIPortRef()
    @ObservationIgnored private var sources: [MIDIEndpointRef] = []
    @ObservationIgnored private var held: Set<Int> = []

    init() { refresh() }

    /// Finds the keyboards that are plugged in now. Runs again whenever one is plugged in or unplugged.
    func refresh() {
        openPort()
        guard port != 0 else { return }
        // A key held while the cable comes out never sends its "up".
        for key in held { handle(.up(key)) }
        for source in sources { MIDIPortDisconnectSource(port, source) }
        sources = (0..<MIDIGetNumberOfSources()).map(MIDIGetSource).filter { source in
            var offline: Int32 = 0
            MIDIObjectGetIntegerProperty(source, kMIDIPropertyOffline, &offline)
            return source != 0 && offline == 0 && !Self.isBuiltIn(source)
        }
        for source in sources { MIDIPortConnectSource(port, source, nil) }
        name = sources.first.map { Self.text($0, kMIDIPropertyDisplayName) ?? "Keyboard" }
        if name == nil { lastKey = nil }
    }

    func handle(_ event: KeyEvent) {
        switch event {
        case .down(let key):
            // Layered sounds can send the same key twice, which must not count as two presses.
            guard held.insert(key).inserted else { return }
            lastKey = key
            onDown?(key)
        case .up(let key):
            guard held.remove(key) != nil else { return }
            onUp?(key)
        }
    }

    private func openPort() {
        if client == 0 {
            MIDIClientCreateWithBlock("Kids Piano" as CFString, &client) { [weak self] message in
                guard message.pointee.messageID == .msgSetupChanged else { return }
                DispatchQueue.main.async { self?.refresh() }
            }
        }
        if client != 0, port == 0 {
            MIDIInputPortCreateWithProtocol(client, "Keys" as CFString, ._1_0, &port) { [weak self] list, _ in
                // This runs on the MIDI thread. The main queue keeps the keys in order.
                let events = Self.events(in: list)
                guard !events.isEmpty else { return }
                DispatchQueue.main.async { events.forEach { self?.handle($0) } }
            }
        }
    }

    /// iOS lists its own network and Mac-cable connections as MIDI sources even when no keyboard is there.
    private static func isBuiltIn(_ source: MIDIEndpointRef) -> Bool {
        let driver = text(source, kMIDIPropertyDriverOwner) ?? ""
        return driver.contains("RTP") || driver.contains("IDAM")
    }

    private static func text(_ object: MIDIObjectRef, _ property: CFString) -> String? {
        var value: Unmanaged<CFString>?
        guard MIDIObjectGetStringProperty(object, property, &value) == noErr else { return nil }
        return value?.takeRetainedValue() as String?
    }

    nonisolated static func events(in list: UnsafePointer<MIDIEventList>) -> [KeyEvent] {
        list.unsafeSequence().flatMap { events(in: Array($0.words())) }
    }

    /// Reads key presses out of MIDI words and skips everything else, such as pedals, clocks and drums.
    nonisolated static func events(in words: [UInt32]) -> [KeyEvent] {
        var events: [KeyEvent] = []
        var position = 0
        while position < words.count {
            let word = words[position]
            let type = word >> 28
            // How many words each kind of message takes, from the Universal MIDI Packet format.
            position += [1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4][Int(type)]
            let channel = (word >> 16) & 0xF
            guard type == 2, channel != 9 else { continue } // Channel 10, counted from 0, is drums.
            let key = Int((word >> 8) & 0x7F)
            let velocity = word & 0x7F
            switch (word >> 20) & 0xF {
            case 9: events.append(velocity > 0 ? .down(key) : .up(key)) // Many keyboards send "up" as a silent "down".
            case 8: events.append(.up(key))
            default: break
            }
        }
        return events
    }
}
