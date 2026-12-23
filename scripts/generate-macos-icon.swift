#!/usr/bin/env swift
// Generates the macOS Sequoia/Tahoe squircle master icon (1024x1024 PNG)
// and full Retina AppIcon.iconset -> assets/AppIcon.icns using native CoreGraphics.

import AppKit
import CoreGraphics
import Foundation

let canvasSize: CGFloat = 1024.0

/// Smooth C-infinity Apple macOS n=5.0 superellipse (`824x824` centered in `1024x1024`).
/// Corner diagonal inset at 45 deg is `412 * (1 - 2^(-1/5)) = 53.3px`, matching Apple's 185.4pt continuous corner radius with zero piecewise curvature seams.
func createAppleContinuousRoundedRect(rect: CGRect, radius r: CGFloat) -> CGPath {
    _ = r
    let path = CGMutablePath()
    let cx = rect.midX
    let cy = rect.midY
    let a = rect.width * 0.5
    let b = rect.height * 0.5
    let expN: CGFloat = 5.0
    let steps = 720

    for i in 0...steps {
        let theta = (CGFloat(i) / CGFloat(steps)) * 2.0 * .pi
        let cosT = cos(theta)
        let sinT = sin(theta)
        let x = cx + a * (cosT >= 0 ? 1.0 : -1.0) * pow(abs(cosT), 2.0 / expN)
        let y = cy + b * (sinT >= 0 ? 1.0 : -1.0) * pow(abs(sinT), 2.0 / expN)
        if i == 0 {
            path.move(to: CGPoint(x: x, y: y))
        } else {
            path.addLine(to: CGPoint(x: x, y: y))
        }
    }
    path.closeSubpath()
    return path
}

/// Rounded regular polygon centered at `center` (used for both the outer hexagonal vault and central diamond core).
func createRoundedPolygonPath(
    center: CGPoint,
    radius: CGFloat,
    sides: Int,
    cornerRadius: CGFloat,
    rotationOffset: CGFloat = .pi / 2.0
) -> CGPath {
    var vertices: [CGPoint] = []
    for i in 0..<sides {
        let angle = rotationOffset + CGFloat(i) * (2.0 * .pi / CGFloat(sides))
        vertices.append(CGPoint(
            x: center.x + radius * cos(angle),
            y: center.y + radius * sin(angle)
        ))
    }

    let path = CGMutablePath()
    for i in 0..<sides {
        let prev = vertices[(i - 1 + sides) % sides]
        let curr = vertices[i]
        let next = vertices[(i + 1) % sides]

        if i == 0 {
            let midStart = CGPoint(x: (prev.x + curr.x) * 0.5, y: (prev.y + curr.y) * 0.5)
            path.move(to: midStart)
        }
        path.addArc(tangent1End: curr, tangent2End: next, radius: cornerRadius)
    }
    path.closeSubpath()
    return path
}

func cgColor(_ hex: UInt32, alpha: CGFloat = 1.0) -> CGColor {
    let r = CGFloat((hex >> 16) & 0xFF) / 255.0
    let g = CGFloat((hex >> 8) & 0xFF) / 255.0
    let b = CGFloat(hex & 0xFF) / 255.0
    return CGColor(srgbRed: r, green: g, blue: b, alpha: alpha)
}

func renderMasterIcon() -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: Int(canvasSize),
        pixelsHigh: Int(canvasSize),
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: canvasSize, height: canvasSize)

    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high

    // CoreGraphics origin is bottom-left: y = 1024 is TOP, y = 0 is BOTTOM.
    let tileRect = CGRect(x: 100, y: 100, width: 824, height: 824)
    let squircle = createAppleContinuousRoundedRect(rect: tileRect, radius: 185.4)
    let center = CGPoint(x: 512, y: 512)

    // 1. Multi-layer macOS ambient + key drop shadow outside squircle
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -20),
        blur: 40,
        color: cgColor(0x020611, alpha: 0.48)
    )
    ctx.addPath(squircle)
    ctx.setFillColor(cgColor(0x0B1220, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -5),
        blur: 12,
        color: cgColor(0x020611, alpha: 0.28)
    )
    ctx.addPath(squircle)
    ctx.setFillColor(cgColor(0x0B1220, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    // 2. Clip everything inside the macOS Squircle
    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()

    // 2a. Rich Deep Obsidian-Sapphire Base Gradient
    let bgGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            cgColor(0x192B49, alpha: 1.0),
            cgColor(0x0E182C, alpha: 1.0),
            cgColor(0x070C17, alpha: 1.0),
        ] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )!
    ctx.drawLinearGradient(
        bgGrad,
        start: CGPoint(x: 180, y: 910),
        end: CGPoint(x: 844, y: 114),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )

    // 2b. Atmospheric radial sapphire/teal backlight (startRadius: 0 prevents any center pinhole!)
    let auraGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            cgColor(0x0284C7, alpha: 0.34),
            cgColor(0x2DD4BF, alpha: 0.12),
            cgColor(0x070C17, alpha: 0.0),
        ] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )!
    ctx.drawRadialGradient(
        auraGrad,
        startCenter: CGPoint(x: 512, y: 528),
        startRadius: 0,
        endCenter: center,
        endRadius: 420,
        options: [.drawsBeforeStartLocation]
    )

    // 2c. Ultra-subtle outer precision radar meridian & cardinal ticks
    ctx.saveGState()
    ctx.setStrokeColor(cgColor(0x7DD3FC, alpha: 0.075))
    ctx.setLineWidth(2.0)
    let outerMeridianR: CGFloat = 358.0
    ctx.strokeEllipse(in: CGRect(
        x: center.x - outerMeridianR,
        y: center.y - outerMeridianR,
        width: outerMeridianR * 2,
        height: outerMeridianR * 2
    ))
    for i in 0..<12 {
        let ang = CGFloat(i) * (.pi / 6.0)
        let r1: CGFloat = (i % 3 == 0) ? 344.0 : 350.0
        let r2: CGFloat = 366.0
        ctx.move(to: CGPoint(x: center.x + r1 * cos(ang), y: center.y + r1 * sin(ang)))
        ctx.addLine(to: CGPoint(x: center.x + r2 * cos(ang), y: center.y + r2 * sin(ang)))
    }
    ctx.strokePath()
    ctx.restoreGState()

    // 3. Sculpted Anodized-Glass Hexagonal Vault Shield
    let hexOuter = createRoundedPolygonPath(
        center: center,
        radius: 304.0,
        sides: 6,
        cornerRadius: 62.0,
        rotationOffset: .pi / 2.0
    )
    let hexInnerHairline = createRoundedPolygonPath(
        center: center,
        radius: 282.0,
        sides: 6,
        cornerRadius: 54.0,
        rotationOffset: .pi / 2.0
    )

    // Elevated drop shadow beneath the hexagonal shield
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -20),
        blur: 38,
        color: cgColor(0x01040A, alpha: 0.72)
    )
    ctx.addPath(hexOuter)
    ctx.setFillColor(cgColor(0x0F1C30, alpha: 0.96))
    ctx.fillPath()
    ctx.restoreGState()

    // Frosted inner glass surface gradient on the hexagon
    ctx.saveGState()
    ctx.addPath(hexOuter)
    ctx.clip()
    let hexFillGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            cgColor(0x1E3658, alpha: 0.94),
            cgColor(0x112038, alpha: 0.96),
            cgColor(0x091222, alpha: 0.98),
        ] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )!
    ctx.drawLinearGradient(
        hexFillGrad,
        start: CGPoint(x: 320, y: 790),
        end: CGPoint(x: 704, y: 230),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )

    // Smooth top-left glass specular sheen (startRadius: 0!)
    let sheenGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            cgColor(0xE0F2FE, alpha: 0.13),
            cgColor(0x38BDF8, alpha: 0.04),
            cgColor(0x38BDF8, alpha: 0.0),
        ] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )!
    ctx.drawRadialGradient(
        sheenGrad,
        startCenter: CGPoint(x: 390, y: 710),
        startRadius: 0,
        endCenter: CGPoint(x: 420, y: 670),
        endRadius: 340,
        options: [.drawsBeforeStartLocation]
    )
    ctx.restoreGState()

    // Crisp Metallic Cyan-to-Teal Outer Bezel on the Hexagon Shield
    ctx.saveGState()
    ctx.addPath(hexOuter)
    ctx.setLineWidth(5.0)
    ctx.replacePathWithStrokedPath()
    ctx.clip()
    let hexStrokeGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            cgColor(0xBAE6FD, alpha: 0.90),
            cgColor(0x0284C7, alpha: 0.60),
            cgColor(0x4EC9B0, alpha: 0.80),
        ] as CFArray,
        locations: [0.0, 0.55, 1.0]
    )!
    ctx.drawLinearGradient(
        hexStrokeGrad,
        start: CGPoint(x: 290, y: 800),
        end: CGPoint(x: 734, y: 224),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )
    ctx.restoreGState()

    // Precision inner machined hairline inset inside the hexagon
    ctx.saveGState()
    ctx.addPath(hexInnerHairline)
    ctx.setStrokeColor(cgColor(0x7DD3FC, alpha: 0.11))
    ctx.setLineWidth(1.8)
    ctx.strokePath()
    ctx.restoreGState()

    // 4. Architectural 6-Vertex Backbone Mesh + Central Sculpted Diamond Core Hub
    // 6 vertices aligned with the hexagonal vault:
    //   Even indices (0: 90° Top, 2: 210° Bottom-Left, 4: 330° Bottom-Right) -> Primary Domain Nodes
    //   Odd indices  (1: 150° Top-Left, 3: 270° Bottom, 5: 30° Top-Right)    -> Secondary Relay Nodes
    let meshRadius: CGFloat = 172.0
    var ringNodes: [CGPoint] = []
    for i in 0..<6 {
        let ang = (.pi / 2.0) + CGFloat(i) * (.pi / 3.0)
        ringNodes.append(CGPoint(
            x: center.x + meshRadius * cos(ang),
            y: center.y + meshRadius * sin(ang)
        ))
    }

    // 4a. Subtle circular orbital guide ring inside the hexagonal mesh
    ctx.saveGState()
    ctx.setStrokeColor(cgColor(0x38BDF8, alpha: 0.16))
    ctx.setLineWidth(3.0)
    ctx.strokeEllipse(in: CGRect(
        x: center.x - meshRadius,
        y: center.y - meshRadius,
        width: meshRadius * 2,
        height: meshRadius * 2
    ))
    ctx.restoreGState()

    // 4b. Hexagonal perimeter backbone links connecting all 6 perimeter nodes
    ctx.saveGState()
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.setLineWidth(6.0)
    ctx.setStrokeColor(cgColor(0x0284C7, alpha: 0.48))
    for i in 0..<6 {
        let a = ringNodes[i]
        let b = ringNodes[(i + 1) % 6]
        ctx.move(to: a)
        ctx.addLine(to: b)
    }
    ctx.strokePath()
    ctx.restoreGState()

    // 4c. Secondary telemetry spokes from the 3 odd relay nodes into the Core Hub
    ctx.saveGState()
    ctx.setLineCap(.round)
    ctx.setLineWidth(5.5)
    ctx.setStrokeColor(cgColor(0x4EC9B0, alpha: 0.34))
    for idx in [1, 3, 5] {
        ctx.move(to: center)
        ctx.addLine(to: ringNodes[idx])
    }
    ctx.strokePath()
    ctx.restoreGState()

    // 4d. Primary illuminated data-plane trunks from the 3 primary nodes (0, 2, 4) into the Core Hub
    for idx in [0, 2, 4] {
        let node = ringNodes[idx]

        // Soft cyan-teal bloom behind trunk
        ctx.saveGState()
        ctx.setShadow(offset: .zero, blur: 18, color: cgColor(0x38BDF8, alpha: 0.58))
        ctx.setLineCap(.round)
        ctx.setLineWidth(13.0)
        ctx.setStrokeColor(cgColor(0x38BDF8, alpha: 0.88))
        ctx.move(to: center)
        ctx.addLine(to: node)
        ctx.strokePath()
        ctx.restoreGState()

        // Gradient core along trunk (Signal Teal at center -> Sky Cyan -> Ice White at perimeter)
        ctx.saveGState()
        let trunkPath = CGMutablePath()
        trunkPath.move(to: center)
        trunkPath.addLine(to: node)
        ctx.addPath(trunkPath)
        ctx.setLineCap(.round)
        ctx.setLineWidth(11.5)
        ctx.replacePathWithStrokedPath()
        ctx.clip()

        let trunkGrad = CGGradient(
            colorsSpace: colorSpace,
            colors: [
                cgColor(0x5EEAD4, alpha: 1.0),
                cgColor(0x38BDF8, alpha: 1.0),
                cgColor(0xF0F9FF, alpha: 1.0),
            ] as CFArray,
            locations: [0.0, 0.55, 1.0]
        )!
        ctx.drawLinearGradient(
            trunkGrad,
            start: center,
            end: node,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
        ctx.restoreGState()
    }

    // 4e. Render the 3 Secondary Edge Relay Nodes (indices 1, 3, 5: sleek teal-ringed sapphire capsules)
    let relayOuterR: CGFloat = 17.5
    let relayInnerR: CGFloat = 8.5
    for idx in [1, 3, 5] {
        let node = ringNodes[idx]
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -4), blur: 10, color: cgColor(0x020611, alpha: 0.65))
        ctx.setFillColor(cgColor(0x0D1B2E, alpha: 1.0))
        ctx.fillEllipse(in: CGRect(
            x: node.x - relayOuterR,
            y: node.y - relayOuterR,
            width: relayOuterR * 2,
            height: relayOuterR * 2
        ))
        ctx.restoreGState()

        ctx.setStrokeColor(cgColor(0x7DD3FC, alpha: 0.88))
        ctx.setLineWidth(4.0)
        ctx.strokeEllipse(in: CGRect(
            x: node.x - relayOuterR + 2.0,
            y: node.y - relayOuterR + 2.0,
            width: (relayOuterR - 2.0) * 2,
            height: (relayOuterR - 2.0) * 2
        ))

        ctx.setFillColor(cgColor(0x4EC9B0, alpha: 1.0))
        ctx.fillEllipse(in: CGRect(
            x: node.x - relayInnerR + 1.5,
            y: node.y - relayInnerR + 1.5,
            width: (relayInnerR - 1.5) * 2,
            height: (relayInnerR - 1.5) * 2
        ))
    }

    // 4f. Render the 3 Primary Domain Nodes (indices 0, 2, 4: luminous white collar + obsidian recess + azure jewel)
    let primaryOuterR: CGFloat = 30.0
    for idx in [0, 2, 4] {
        let node = ringNodes[idx]
        let outerRect = CGRect(
            x: node.x - primaryOuterR,
            y: node.y - primaryOuterR,
            width: primaryOuterR * 2,
            height: primaryOuterR * 2
        )

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -6), blur: 14, color: cgColor(0x020611, alpha: 0.65))
        ctx.setFillColor(cgColor(0xF8FAFC, alpha: 1.0))
        ctx.fillEllipse(in: outerRect)
        ctx.restoreGState()

        let midR: CGFloat = 17.5
        ctx.setFillColor(cgColor(0x0B1628, alpha: 1.0))
        ctx.fillEllipse(in: CGRect(x: node.x - midR, y: node.y - midR, width: midR * 2, height: midR * 2))

        let jewelR: CGFloat = 9.5
        ctx.setFillColor(cgColor(0x38BDF8, alpha: 1.0))
        ctx.fillEllipse(in: CGRect(x: node.x - jewelR, y: node.y - jewelR, width: jewelR * 2, height: jewelR * 2))
    }

    // 4g. Central Sculpted Diamond Core Switch / Vault Hub (4-sided rounded diamond at 512, 512)
    // Ambient teal-cyan halo around central diamond
    ctx.saveGState()
    let haloGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            cgColor(0x4EC9B0, alpha: 0.46),
            cgColor(0x0284C7, alpha: 0.16),
            cgColor(0x0284C7, alpha: 0.0),
        ] as CFArray,
        locations: [0.0, 0.58, 1.0]
    )!
    ctx.drawRadialGradient(
        haloGrad,
        startCenter: center,
        startRadius: 0,
        endCenter: center,
        endRadius: 82.0,
        options: [.drawsBeforeStartLocation]
    )
    ctx.restoreGState()

    // Outer luminous white sculpted diamond chassis
    let diamondOuter = createRoundedPolygonPath(
        center: center,
        radius: 62.0,
        sides: 4,
        cornerRadius: 18.0,
        rotationOffset: .pi / 2.0
    )
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 20, color: cgColor(0x01040B, alpha: 0.72))
    ctx.addPath(diamondOuter)
    ctx.setFillColor(cgColor(0xF8FAFC, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    // Deep obsidian inner recess diamond
    let diamondMid = createRoundedPolygonPath(
        center: center,
        radius: 43.0,
        sides: 4,
        cornerRadius: 12.5,
        rotationOffset: .pi / 2.0
    )
    ctx.saveGState()
    ctx.addPath(diamondMid)
    ctx.setFillColor(cgColor(0x0A1424, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    // Inner Signal-Teal -> Electric-Azure faceted core diamond jewel
    let diamondCore = createRoundedPolygonPath(
        center: center,
        radius: 26.5,
        sides: 4,
        cornerRadius: 7.5,
        rotationOffset: .pi / 2.0
    )
    ctx.saveGState()
    ctx.addPath(diamondCore)
    ctx.clip()
    let coreGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            cgColor(0x99F6E4, alpha: 1.0),
            cgColor(0x2DD4BF, alpha: 1.0),
            cgColor(0x0284C7, alpha: 1.0),
        ] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )!
    ctx.drawLinearGradient(
        coreGrad,
        start: CGPoint(x: center.x - 18, y: center.y + 22),
        end: CGPoint(x: center.x + 18, y: center.y - 22),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )
    ctx.restoreGState()

    // 5. macOS Squircle Inner Specular Rim Highlight
    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.setLineWidth(4.0)
    ctx.replacePathWithStrokedPath()
    ctx.clip()
    let rimGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            cgColor(0xE0F2FE, alpha: 0.44),
            cgColor(0x38BDF8, alpha: 0.14),
            cgColor(0x0F172A, alpha: 0.36),
        ] as CFArray,
        locations: [0.0, 0.45, 1.0]
    )!
    ctx.drawLinearGradient(
        rimGrad,
        start: CGPoint(x: 512, y: 924),
        end: CGPoint(x: 512, y: 100),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )
    ctx.restoreGState()

    ctx.restoreGState() // end squircle clip
    NSGraphicsContext.restoreGraphicsState()
    return rep
}

func writePNG(_ rep: NSBitmapImageRep, to url: URL) throws {
    guard let pngData = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "IconGen", code: 1, userInfo: [NSLocalizedDescriptionKey: "PNG encode failed"])
    }
    try pngData.write(to: url)
}

func resizeRep(_ source: NSBitmapImageRep, pixelSize: Int, pointSize: Int) -> NSBitmapImageRep {
    let dst = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    // Critical for `/usr/bin/iconutil`: `@2x` assets must declare logical `pointSize` (144 DPI)!
    dst.size = NSSize(width: CGFloat(pointSize), height: CGFloat(pointSize))

    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(bitmapImageRep: dst)!
    NSGraphicsContext.current = nsCtx
    nsCtx.imageInterpolation = .high
    // Draw in logical point coordinates of `dst`
    let srcImage = NSImage(size: NSSize(width: canvasSize, height: canvasSize))
    srcImage.addRepresentation(source)
    srcImage.draw(
        in: NSRect(x: 0, y: 0, width: CGFloat(pointSize), height: CGFloat(pointSize)),
        from: NSRect(x: 0, y: 0, width: canvasSize, height: canvasSize),
        operation: .copy,
        fraction: 1.0
    )
    NSGraphicsContext.restoreGraphicsState()
    return dst
}

func encodePNG(_ rep: NSBitmapImageRep) throws -> Data {
    guard let pngData = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "IconGen", code: 1, userInfo: [NSLocalizedDescriptionKey: "PNG encode failed"])
    }
    return pngData
}

func appendUInt32BE(_ value: UInt32, to data: inout Data) {
    var be = value.bigEndian
    withUnsafeBytes(of: &be) { data.append(contentsOf: $0) }
}

/// Writes a native Apple `.icns` container with all 10 standard + Retina PNG representations.
func writeAppleICNS(master: NSBitmapImageRep, to url: URL) throws {
    // (OSType tag, pixelSize, logicalPointSize)
    let entries: [(String, Int, Int)] = [
        ("icp4", 16, 16),
        ("ic11", 32, 16),
        ("icp5", 32, 32),
        ("ic12", 64, 32),
        ("ic07", 128, 128),
        ("ic13", 256, 128),
        ("ic08", 256, 256),
        ("ic14", 512, 256),
        ("ic09", 512, 512),
        ("ic10", 1024, 512),
    ]

    var chunks = Data()
    for (tag, px, pt) in entries {
        let rep = resizeRep(master, pixelSize: px, pointSize: pt)
        let png = try encodePNG(rep)
        let tagBytes = Array(tag.utf8)
        precondition(tagBytes.count == 4)
        chunks.append(contentsOf: tagBytes)
        appendUInt32BE(UInt32(8 + png.count), to: &chunks)
        chunks.append(png)
    }

    var icns = Data()
    icns.append(contentsOf: Array("icns".utf8))
    appendUInt32BE(UInt32(8 + chunks.count), to: &icns)
    icns.append(chunks)
    try icns.write(to: url)
}

let fm = FileManager.default
let repoRoot = URL(fileURLWithPath: fm.currentDirectoryPath)
let assetsDir = repoRoot.appendingPathComponent("assets", isDirectory: true)
try fm.createDirectory(at: assetsDir, withIntermediateDirectories: true)

let masterRep = renderMasterIcon()

// Write a 256px Retina README / Dock preview badge
let previewRep = resizeRep(masterRep, pixelSize: 256, pointSize: 128)
let previewPNG = assetsDir.appendingPathComponent("app-icon-preview.png")
try encodePNG(previewRep).write(to: previewPNG)

let icnsOut = assetsDir.appendingPathComponent("AppIcon.icns")
try writeAppleICNS(master: masterRep, to: icnsOut)

print("Generated \(previewPNG.path) and \(icnsOut.path)")
