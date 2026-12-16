//
//  ClipboardAdapters.swift
//  Moji
//
//  AppKit and CGEvent adapters for the protocols in Core.
//

import AppKit

struct SystemPasteboard: PasteboardAccess {
    let pasteboard = NSPasteboard.general

    var changeCount: Int { pasteboard.changeCount }

    var items: [PasteboardItemData] {
        (pasteboard.pasteboardItems ?? []).map { item in
            var data: PasteboardItemData = [:]
            for type in item.types {
                data[type.rawValue] = item.data(forType: type)
            }
            return data
        }
    }

    var string: String? { pasteboard.string(forType: .string) }

    func clear() {
        pasteboard.clearContents()
    }

    func write(_ items: [PasteboardItemData]) {
        pasteboard.writeObjects(items.map { data in
            let item = NSPasteboardItem()
            for (type, value) in data {
                item.setData(value, forType: NSPasteboard.PasteboardType(type))
            }
            return item
        })
    }
}

struct SystemModifierState: ModifierState {
    var isOptionHeld: Bool {
        CGEventSource.flagsState(.hidSystemState).contains(.maskAlternate)
    }
}

struct SystemKeyPoster: KeyPoster {
    func postCommandKey(_ key: SyntheticKey) {
        let keyCode: CGKeyCode
        switch key {
        case .copy: keyCode = 8 // 'C'
        case .paste: keyCode = 9 // 'V'
        }

        let source = CGEventSource(stateID: .hidSystemState)
        for keyDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: keyDown)
            // Command only, whatever else is physically held.
            event?.flags = .maskCommand
            event?.post(tap: .cghidEventTap)
        }
    }
}
