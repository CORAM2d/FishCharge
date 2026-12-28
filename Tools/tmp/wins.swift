import AppKit
// Окна сверху вниз: владелец, слой, рамка, видно ли. И какая программа активна.
let front = NSWorkspace.shared.frontmostApplication
print("   front:", front?.localizedName ?? "nil")
let list = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as? [[String: Any]] ?? []
let on = (CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []).compactMap { $0["kCGWindowNumber"] as? Int }
let only = CommandLine.arguments.dropFirst().first
for w in list {
    let owner = w["kCGWindowOwnerName"] as? String ?? "?", n = w["kCGWindowNumber"] as? Int ?? 0, layer = w["kCGWindowLayer"] as? Int ?? 0
    let b = w["kCGWindowBounds"] as? [String: Any] ?? [:]
    func v(_ k: String) -> Int { Int((b[k] as? NSNumber)?.doubleValue ?? -1) }
    let auth = owner.contains("Security") || owner.lowercased().contains("auth")
    guard on.contains(n) || owner.contains("Fish"), auth || (layer >= 0 && layer < 1000), v("Height") > 3 else { continue }
    if let only, !owner.contains(only), !["Control Center", "FishCharge"].contains(owner), layer != 0 { continue }
    print("   \(on.contains(n) ? "on " : "off") z\(on.firstIndex(of: n) ?? -1) layer \(layer) \(owner) [\(v("X")),\(v("Y")) \(v("Width"))x\(v("Height"))] \(w["kCGWindowName"] as? String ?? "")")
}
