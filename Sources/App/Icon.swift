import AppKit

// Значок в строке меню: батарея, внутри слева вертикальная рыбка, правее заряд цифрами.
// Батарея жёлтая при включённом энергосбережении, зелёная при выключенном.
// Рыбка красная, когда подключена зарядка, чёрная при работе от батареи.
// Размер, скругление и цифры измерены по снимку штатной батареи macOS (2x):
// корпус 23×12, радиус около 4.1, контакт 1.5×4 через 1 pt, цифры 10.2 pt.
private let iconSize = NSSize(width: 26, height: 12)
private let bodyWidth: CGFloat = 23
private let digitSize: CGFloat = 10.2

func statusIcon(percent: Int?, lowPower: Bool, pluggedIn: Bool, showPercent: Bool, description: String) -> NSImage {
    // Цвета непрозрачные, чтобы значок читался и на светлой, и на тёмной строке меню.
    let main = lowPower ? NSColor(srgbRed: 1.00, green: 0.80, blue: 0.00, alpha: 1)
                        : NSColor(srgbRed: 0.20, green: 0.78, blue: 0.35, alpha: 1)
    // Остаток приглушён, как у Apple, поэтому корпус виден без обводки.
    let track = lowPower ? NSColor(srgbRed: 0.80, green: 0.71, blue: 0.43, alpha: 1)
                         : NSColor(srgbRed: 0.49, green: 0.70, blue: 0.54, alpha: 1)
    let ink = NSColor(srgbRed: 0.05, green: 0.14, blue: 0.08, alpha: 1)
    let fishColor = pluggedIn ? NSColor(srgbRed: 0.86, green: 0.05, blue: 0.08, alpha: 1)
                              : NSColor.black

    // Цифры строятся крупно и уменьшаются: так macOS берёт узкое начертание, как на батарее Apple.
    let label = showPercent ? percent.map { "\($0)" } ?? "" : ""
    let font = NSFont.systemFont(ofSize: 40, weight: .semibold)
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: label, attributes: [
        .font: font,
        NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String): true
    ]))
    let glyphs = label.isEmpty ? .zero : CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)

    // Рыбка и цифры вместе стоят по центру корпуса. «100» уменьшается, чтобы поместиться.
    let fishWidth: CGFloat = 4.8, gap: CGFloat = 1.2, margin: CGFloat = 1.8
    let maxTextWidth = bodyWidth - 2 * margin - fishWidth - gap
    let scale = min(digitSize / 40, maxTextWidth / max(1, glyphs.width))
    let groupWidth = label.isEmpty ? fishWidth : fishWidth + gap + glyphs.width * scale
    let groupX = (bodyWidth - groupWidth) / 2

    let image = NSImage(size: iconSize, flipped: false) { _ in
        let body = NSRect(x: 0, y: 0, width: bodyWidth, height: iconSize.height)
        let shape = NSBezierPath(roundedRect: body, xRadius: 4.1, yRadius: 4.1)
        track.setFill()
        shape.fill()

        // уровень заряда
        let level = CGFloat(min(100, max(0, percent ?? 0))) / 100
        NSGraphicsContext.saveGraphicsState()
        shape.addClip()
        main.setFill()
        NSRect(x: 0, y: 0, width: body.width * level, height: body.height).fill()
        NSGraphicsContext.restoreGraphicsState()

        // контакт: правая половина овала
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(rect: NSRect(x: body.maxX + 1, y: 0, width: 2, height: body.height)).addClip()
        track.setFill()
        NSBezierPath(ovalIn: NSRect(x: body.maxX - 0.5, y: 4, width: 3, height: 4)).fill()
        NSGraphicsContext.restoreGraphicsState()

        // рыбка головой вверх
        let x = groupX + fishWidth / 2
        let fishBody = NSBezierPath(ovalIn: NSRect(x: x - 2.2, y: 3.7, width: 4.4, height: 6.8))
        let tail = NSBezierPath()
        tail.move(to: NSPoint(x: x, y: 5.2))
        tail.line(to: NSPoint(x: x - 2.4, y: 1.6))
        tail.line(to: NSPoint(x: x, y: 2.4))
        tail.line(to: NSPoint(x: x + 2.4, y: 1.6))
        tail.close()
        if pluggedIn {
            // белая кромка отделяет красную рыбку от зелёного фона
            NSColor.white.setStroke()
            for part in [fishBody, tail] {
                part.lineWidth = 1.4
                part.lineJoinStyle = .round
                part.stroke()
            }
        }
        fishColor.setFill()
        fishBody.fill()
        tail.fill()
        NSColor.white.setFill()
        NSBezierPath(ovalIn: NSRect(x: x + 0.1, y: 7.4, width: 1.2, height: 1.2)).fill()

        // цифры: середина их высоты совпадает с серединой корпуса
        if !label.isEmpty, let context = NSGraphicsContext.current?.cgContext {
            context.saveGState()
            context.translateBy(x: groupX + fishWidth + gap - glyphs.minX * scale,
                                y: body.midY - font.capHeight * scale / 2)
            context.scaleBy(x: scale, y: scale)
            context.textMatrix = .identity
            context.textPosition = .zero
            context.setFillColor(ink.cgColor)
            CTLineDraw(line, context)
            context.restoreGState()
        }
        return true
    }
    image.isTemplate = false
    image.accessibilityDescription = description
    return image
}
