import AppKit

// Значок в строке меню. Два вида:
//   с рыбкой: корпус жёлтый при энергосбережении, иначе зелёный; слева вертикальная рыбка
//   (красная при подключённой зарядке, чёрная от батареи), правее заряд цифрами;
//   классический: как у Apple. Обычно белый или чёрный, это решает macOS; жёлтый при энергосбережении,
//   красный при низком заряде. Справа от цифр молния, если подключён кабель. В отличие от Apple,
//   она зеленеет, когда заряд дошёл до лимита (просьба автора проекта).
// Все размеры измерены по снимкам штатной батареи macOS (2x): корпус 46×24 пикселя,
// контакт 3×8 через 2 пикселя, цифры на 5 пикселей выше низа корпуса.
private let iconSize = NSSize(width: 26, height: 12)
private let body = NSRect(x: 0, y: 0, width: 23, height: 12)
private let digitSize: CGFloat = 10.2

struct IconState {
    var percent: Int?
    var lowPower = false
    var pluggedIn = false
    var showPercent = true
    var classic = false
    var limitReached = false    // заряд дошёл до лимита, зарядка остановлена
    var lowBattery = false      // macOS предупреждает о низком заряде

    /// Цветной классический значок рисуется целиком, а одноцветный красит macOS.
    fileprivate var isColored: Bool { lowPower || lowBattery || (limitReached && pluggedIn) }
}

func statusIcon(_ state: IconState, description: String) -> NSImage {
    let image = NSImage(size: iconSize, flipped: false) { _ in
        guard let context = NSGraphicsContext.current?.cgContext else { return false }
        if state.classic { drawClassic(state, context) } else { drawFish(state, context) }
        return true
    }
    // Белый или чёрный цвет подставит macOS. Цветной значок она не меняет, поэтому рисуем его сами.
    image.isTemplate = state.classic && !state.isColored
    image.cacheMode = .never
    image.accessibilityDescription = description
    return image
}

// MARK: вид с рыбкой

private func drawFish(_ state: IconState, _ context: CGContext) {
    // Цвета непрозрачные, чтобы значок читался и на светлой, и на тёмной строке меню.
    let main = state.lowPower ? NSColor(srgbRed: 1.00, green: 0.80, blue: 0.00, alpha: 1)
                              : NSColor(srgbRed: 0.20, green: 0.78, blue: 0.35, alpha: 1)
    let track = state.lowPower ? NSColor(srgbRed: 0.97, green: 0.89, blue: 0.62, alpha: 1)
                               : NSColor(srgbRed: 0.69, green: 0.90, blue: 0.74, alpha: 1)
    let ink = NSColor(srgbRed: 0.05, green: 0.14, blue: 0.08, alpha: 1)
    let fishWidth: CGFloat = 4.8, gap: CGFloat = 1.2, margin: CGFloat = 1.8

    drawBody(state.percent, main: main, track: track, tip: track)

    // Рыбка и цифры вместе стоят по центру корпуса.
    let digits = Digits(state, maxWidth: body.width - 2 * margin - fishWidth - gap)
    let left = body.midX - (fishWidth + (digits.isEmpty ? 0 : gap + digits.width)) / 2
    drawFishShape(x: left + fishWidth / 2, red: state.pluggedIn)
    context.setFillColor(ink.cgColor)
    digits.draw(x: left + fishWidth + gap, context)
}

private func drawFishShape(x: CGFloat, red: Bool) {
    let fishBody = NSBezierPath(ovalIn: NSRect(x: x - 2.2, y: 3.7, width: 4.4, height: 6.8))
    let tail = NSBezierPath()
    tail.move(to: NSPoint(x: x, y: 5.2))
    tail.line(to: NSPoint(x: x - 2.4, y: 1.6))
    tail.line(to: NSPoint(x: x, y: 2.4))
    tail.line(to: NSPoint(x: x + 2.4, y: 1.6))
    tail.close()
    if red {
        // белая кромка отделяет красную рыбку от зелёного фона
        NSColor.white.setStroke()
        for part in [fishBody, tail] {
            part.lineWidth = 1.4
            part.lineJoinStyle = .round
            part.stroke()
        }
    }
    (red ? NSColor(srgbRed: 0.86, green: 0.05, blue: 0.08, alpha: 1) : NSColor.black).setFill()
    fishBody.fill()
    tail.fill()
    NSColor.white.setFill()
    NSBezierPath(ovalIn: NSRect(x: x + 0.1, y: 7.4, width: 1.2, height: 1.2)).fill()
}

// MARK: классический вид

private func drawClassic(_ state: IconState, _ context: CGContext) {
    let boltWidth: CGFloat = 4.9, gap: CGFloat = 1.8, margin: CGFloat = 2
    let bolt = state.pluggedIn
    let darkBar = NSAppearance.currentDrawing().bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
    // Одноцветные значки macOS рисует белым с непрозрачностью 0,9 или чёрным с 0,85 (измерено по снимкам).
    // Цветной повторяет эту яркость, чтобы корпус не менялся вместе с молнией.
    func base(_ alpha: CGFloat) -> NSColor {
        guard state.isColored else { return NSColor(white: 0, alpha: alpha) }
        return darkBar ? NSColor(white: 1, alpha: alpha * 0.9) : NSColor(white: 0, alpha: alpha * 0.85)
    }
    // Отдельный слой: цифры и молния вырезаются только из батареи, а не из строки меню.
    context.beginTransparencyLayer(auxiliaryInfo: nil)
    // Жёлтый важнее красного, как у macOS.
    let main = state.lowPower ? NSColor.systemYellow : state.lowBattery ? NSColor.systemRed : base(1)
    drawBody(state.percent, main: main, track: base(0.48), tip: base(0.57))

    let digits = Digits(state, maxWidth: body.width - 2 * margin - (bolt ? boltWidth + gap : 0))
    let width = digits.width + (bolt ? boltWidth : 0) + (bolt && !digits.isEmpty ? gap : 0)
    let left = body.midX - width / 2 + (bolt ? 0.5 : 0)     // с молнией у Apple всё на пиксель правее
    // На жёлтом цифры чёрные, иначе на светлой строке меню их не видно. В остальных случаях они вырезаны.
    context.setBlendMode(state.lowPower ? .normal : .destinationOut)
    context.setFillColor(CGColor(gray: 0, alpha: 0.9))
    digits.draw(x: left, context)
    if bolt {
        let x = left + width - boltWidth
        let points: [(CGFloat, CGFloat)] = [(3.55, 7.6), (3.9, 7.35), (2.9, 4.4), (4.55, 4.4), (4.9, 4.0),
                                            (1.5, 0), (1.1, 0.2), (2.05, 3.05), (0.4, 3.05), (0, 3.45)]
        let shape = CGMutablePath()
        shape.addLines(between: points.map { CGPoint(x: x + $0.0, y: 2.3 + $0.1) })
        shape.closeSubpath()
        if state.limitReached {
            // Под зелёной молнией тёмная кромка в полпункта, иначе цвет теряется на белом, жёлтом и сером.
            // На жёлтом она чёрная, как цифры, на тёмной строке меню вырезана, как цифры, на светлой цвета корпуса.
            if !state.lowPower && !darkBar {
                context.setBlendMode(.copy)
                context.setFillColor(base(1).cgColor)
                context.setStrokeColor(base(1).cgColor)
            } else {
                context.setStrokeColor(CGColor(gray: 0, alpha: 0.9))
            }
            context.setLineWidth(1)
            context.setLineJoin(.round)
            context.addPath(shape)
            context.drawPath(using: .fillStroke)
            context.setBlendMode(.normal)
            context.setFillColor(CGColor(srgbRed: 0.19, green: 0.82, blue: 0.35, alpha: 1))
        }
        context.addPath(shape)
        context.fillPath()
    }
    context.endTransparencyLayer()
}

// MARK: общее

private func drawBody(_ percent: Int?, main: NSColor, track: NSColor, tip: NSColor) {
    // Граница заряда ложится на целый пиксель, как у Apple.
    let level = CGFloat(min(100, max(0, percent ?? 0))) / 100
    let filled = (body.width * level * 2).rounded() / 2
    let parts = [(main, NSRect(x: 0, y: 0, width: filled, height: body.height)),
                 (track, NSRect(x: filled, y: 0, width: body.width - filled, height: body.height))]
    for (color, rect) in parts where rect.width > 0 {
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(rect: rect).addClip()
        color.setFill()
        NSBezierPath(roundedRect: body, xRadius: 4.1, yRadius: 4.1).fill()
        NSGraphicsContext.restoreGraphicsState()
    }
    // контакт: правая половина овала
    NSGraphicsContext.saveGraphicsState()
    NSBezierPath(rect: NSRect(x: body.maxX + 1, y: 0, width: 2, height: body.height)).addClip()
    tip.setFill()
    NSBezierPath(ovalIn: NSRect(x: body.maxX - 0.5, y: 4, width: 3, height: 4)).fill()
    NSGraphicsContext.restoreGraphicsState()
}

/// Заряд цифрами. Строится крупно и уменьшается: так macOS берёт узкое начертание, как на батарее Apple.
private struct Digits {
    private let line: CTLine
    private let bounds: CGRect
    private let scale: CGFloat
    private let baseline: CGFloat
    let isEmpty: Bool
    var width: CGFloat { bounds.width * scale }

    init(_ state: IconState, maxWidth: CGFloat) {
        let label = state.showPercent ? state.percent.map { "\($0)" } ?? "" : ""
        let font = NSFont.systemFont(ofSize: 40, weight: .medium)
        isEmpty = label.isEmpty
        line = CTLineCreateWithAttributedString(NSAttributedString(string: label, attributes: [
            .font: font,
            .kern: -1.3,
            NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String): true
        ]))
        bounds = label.isEmpty ? .zero : CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        // «100» уменьшается, чтобы поместиться.
        scale = min(digitSize / 40, maxWidth / max(1, bounds.width))
        // Низ цифр на границе пикселя, иначе macOS сдвигает их вниз.
        baseline = ((body.height - font.capHeight * scale) / 2 * 2).rounded() / 2
    }

    func draw(x: CGFloat, _ context: CGContext) {
        guard !isEmpty else { return }
        context.saveGState()
        context.translateBy(x: x - bounds.minX * scale, y: baseline)
        context.scaleBy(x: scale, y: scale)
        context.textMatrix = .identity
        context.textPosition = .zero
        CTLineDraw(line, context)
        context.restoreGState()
    }
}
