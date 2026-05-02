import Carbon
import Foundation

final class HotKeyCenter: @unchecked Sendable {
    private let signature = fourCharCode("WARG")
    private let hotKeyID = UInt32(1)
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?

    var onPressed: (() -> Void)?

    init() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let pointer = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, userData in
                guard let event, let userData else {
                    return noErr
                }

                var hotKeyID = EventHotKeyID()
                let status = GetEventParameter(
                    event,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                )

                guard status == noErr else {
                    return status
                }

                let center = Unmanaged<HotKeyCenter>.fromOpaque(userData).takeUnretainedValue()
                if hotKeyID.signature == center.signature && hotKeyID.id == center.hotKeyID {
                    DispatchQueue.main.async {
                        center.onPressed?()
                    }
                }

                return noErr
            },
            1,
            &eventType,
            pointer,
            &eventHandlerRef
        )
    }

    deinit {
        unregister()
        if let eventHandlerRef {
            RemoveEventHandler(eventHandlerRef)
        }
    }

    func register(keyCode: UInt32, modifiers: UInt32) throws {
        unregister()
        var newRef: EventHotKeyRef?
        let eventID = EventHotKeyID(signature: signature, id: hotKeyID)
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            eventID,
            GetApplicationEventTarget(),
            0,
            &newRef
        )

        if status != noErr {
            throw HotKeyError.registrationFailed(status)
        }

        hotKeyRef = newRef
    }

    func unregister() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
    }
}

enum HotKeyError: Error, LocalizedError {
    case registrationFailed(OSStatus)

    var errorDescription: String? {
        switch self {
        case .registrationFailed(let status):
            "Could not register hotkey. OSStatus \(status)."
        }
    }
}

func fourCharCode(_ value: String) -> FourCharCode {
    var result: FourCharCode = 0
    for scalar in value.unicodeScalars.prefix(4) {
        result = (result << 8) + FourCharCode(scalar.value)
    }
    return result
}
