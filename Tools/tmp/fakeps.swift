import Foundation
import IOKit
// Условная батарея для всей системы (нужен root): закрытые функции IOKit, которыми пользуются драйверы ИБП.
typealias Create = @convention(c) (UnsafeMutablePointer<OpaquePointer?>) -> IOReturn
typealias SetD = @convention(c) (OpaquePointer?, CFDictionary) -> IOReturn
let lib = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_NOW)
guard let c = dlsym(lib, "IOPSCreatePowerSource"), let s = dlsym(lib, "IOPSSetPowerSourceDetails") else { print("no symbols"); exit(1) }
var id: OpaquePointer?
let r = unsafeBitCast(c, to: Create.self)(&id)
print("create", String(r, radix: 16), id as Any)
let type = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "InternalBattery"
let d: [String: Any] = ["Type": type, "Name": "InternalBattery-0", "Transport Type": type == "UPS" ? "USB" : "Internal", "Power Source State": "Battery Power",
  "Current Capacity": 55, "Max Capacity": 100, "Is Present": true, "Is Charging": false, "Time to Empty": 200, "Time to Full Charge": 0,
  "BatteryHealth": "Good", "DesignCycleCount": 1000, "Hardware Serial Number": "FAKE0001", "Power Source ID": 7654321, "Current": -800, "LPM Active": false, "Optimized Battery Charging Engaged": false]
let q = unsafeBitCast(s, to: SetD.self)(id, d as CFDictionary)
print("set", String(q, radix: 16)); fflush(stdout)
RunLoop.main.run(until: Date().addingTimeInterval(800))
