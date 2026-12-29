import CoreGraphics
import Foundation
let a = CommandLine.arguments.dropFirst(2).compactMap { Double($0) }
let p = CGPoint(x: a[0], y: a[1])
func post(_ t: CGEventType) { CGEvent(mouseEventSource: nil, mouseType: t, mouseCursorPosition: p, mouseButton: .left)?.post(tap: .cghidEventTap); usleep(80000) }
post(.mouseMoved)
if CommandLine.arguments[1] == "click" { post(.leftMouseDown); post(.leftMouseUp) }
else { for _ in 0..<10 { CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1, wheel1: Int32(a[2]), wheel2: 0, wheel3: 0)?.post(tap: .cghidEventTap); usleep(30000) } }
