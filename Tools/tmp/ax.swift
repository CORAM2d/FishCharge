import AppKit
// ax <часть названия>: нажимает переключатель программы FishCharge, возле которого стоит такой текст.
let want = CommandLine.arguments[1]
guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: "local.fishcharge.app").first else { print("   no app"); exit(1) }
func get(_ e: AXUIElement, _ k: String) -> Any? { var v: CFTypeRef?; AXUIElementCopyAttributeValue(e, k as CFString, &v); return v }
var near = false, done = false, boxes: [String] = []
func walk(_ e: AXUIElement, _ depth: Int) {
    guard !done, depth < 30 else { return }
    let role = get(e, "AXRole") as? String ?? ""
    let text = ["AXTitle", "AXDescription", "AXValue"].compactMap { get(e, $0) as? String }.joined(separator: "|")
    if role == "AXCheckBox" || role == "AXSwitch" {
        boxes.append(text)
        if text.contains(want) || near { AXUIElementPerformAction(e, "AXScrollToVisible" as CFString); let r = AXUIElementPerformAction(e, kAXPressAction as CFString); print("   pressed [\(text)] \(r.rawValue) value \(get(e, "AXValue") ?? "?")"); done = true; return }
    }
    near = role == "AXStaticText" && text.contains(want)
    for c in get(e, "AXChildren") as? [AXUIElement] ?? [] { walk(c, depth + 1) }
}
let root = AXUIElementCreateApplication(app.processIdentifier)
for w in get(root, "AXWindows") as? [AXUIElement] ?? [] { walk(w, 0) }
if !done { print("   not found; trusted \(AXIsProcessTrusted()) boxes \(boxes)") }
