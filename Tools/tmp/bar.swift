import AppKit
// Значки строки меню слева направо.
let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
var rows: [(Double, String)] = []
for w in list {
    let layer = w["kCGWindowLayer"] as? Int ?? 0
    guard layer == 25 || layer == 24 else { continue }
    let b = w["kCGWindowBounds"] as? [String: Any] ?? [:]
    func v(_ k: String) -> Double { (b[k] as? NSNumber)?.doubleValue ?? -1 }
    rows.append((v("X"), "\(Int(v("X")))+\(Int(v("Width"))) \(w["kCGWindowOwnerName"] as? String ?? "?")/\(w["kCGWindowName"] as? String ?? "")"))
}
print("   bar[\(Int(NSScreen.main?.frame.width ?? 0))]:", rows.sorted { $0.0 < $1.0 }.map { $0.1 }.joined(separator: " | "))
