import AppKit
// Открывает программу так, как это делает macOS при входе в систему.
let event = NSAppleEventDescriptor(eventClass: AEEventClass(kCoreEventClass), eventID: AEEventID(kAEOpenApplication), targetDescriptor: nil,
                                   returnID: AEReturnID(kAutoGenerateReturnID), transactionID: AETransactionID(kAnyTransactionID))
event.setParam(NSAppleEventDescriptor(enumCode: OSType(keyAELaunchedAsLogInItem)), forKeyword: AEKeyword(keyAEPropData))
let c = NSWorkspace.OpenConfiguration(); c.appleEvent = event; c.activates = false
NSWorkspace.shared.openApplication(at: URL(fileURLWithPath: CommandLine.arguments[1]), configuration: c) { app, error in
    print("   login start:", app?.processIdentifier ?? -1, error.map { "\($0)" } ?? "ok"); exit(0)
}
RunLoop.main.run(until: Date().addingTimeInterval(10))
