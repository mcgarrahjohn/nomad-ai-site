import AppKit
import CoreText

// 1200x630 Open Graph card, drawn with the app's own fonts and palette.
let W = 1200.0, H = 630.0
// Run from the repo root. The three typefaces live in the app repo, which is
// assumed to sit beside this one; pass a different path as argv[1] if not.
let repo = FileManager.default.currentDirectoryPath
let fontDir = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : URL(fileURLWithPath: repo).deletingLastPathComponent()
        .appendingPathComponent("nomad-ai/App/Fonts").path
guard FileManager.default.fileExists(atPath: fontDir) else {
    FileHandle.standardError.write(
        "no fonts at \(fontDir)\nusage: swift tools/make-og.swift [path/to/App/Fonts]\n"
            .data(using: .utf8)!)
    exit(1)
}
for f in ["SpaceGrotesk-Bold.ttf", "PlusJakartaSans-Medium.ttf", "JetBrainsMono-Medium.ttf"] {
    CTFontManagerRegisterFontsForURL(
        URL(fileURLWithPath: fontDir).appendingPathComponent(f) as CFURL, .process, nil)
}

let ember = NSColor(srgbRed: 1.0, green: 0.369, blue: 0.118, alpha: 1)   // #FF5E1E
let ink    = NSColor(srgbRed: 0.043, green: 0.110, blue: 0.188, alpha: 1) // #0B1C30
let slate  = NSColor(srgbRed: 0.20, green: 0.255, blue: 0.333, alpha: 1)  // #334155

let img = NSImage(size: NSSize(width: W, height: H))
img.lockFocus()
let ctx = NSGraphicsContext.current!.cgContext

// canvas #F8F9FF with the hero's soft colour wash
NSColor(srgbRed: 0.973, green: 0.976, blue: 1.0, alpha: 1).setFill()
NSRect(x: 0, y: 0, width: W, height: H).fill()
func blob(_ cx: Double, _ cy: Double, _ r: Double, _ c: NSColor) {
    ctx.saveGState()
    let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                       colors: [c.withAlphaComponent(0.30).cgColor,
                                c.withAlphaComponent(0).cgColor] as CFArray,
                       locations: [0, 1])!
    ctx.drawRadialGradient(g, startCenter: CGPoint(x: cx, y: cy), startRadius: 0,
                           endCenter: CGPoint(x: cx, y: cy), endRadius: r,
                           options: .drawsAfterEndLocation)
    ctx.restoreGState()
}
blob(140, 540, 420, ember)
blob(1080, 520, 400, NSColor(srgbRed: 0.055, green: 0.647, blue: 0.914, alpha: 1)) // glacial
blob(980, 90,  360, NSColor(srgbRed: 0.063, green: 0.725, blue: 0.506, alpha: 1))  // meadow

// app icon, rounded the way iOS masks it
if let icon = NSImage(contentsOfFile: repo + "/icon.png") {
    let s = 170.0, x = 86.0, y = H - 108 - s
    ctx.saveGState()
    NSBezierPath(roundedRect: NSRect(x: x, y: y, width: s, height: s),
                 xRadius: s * 0.225, yRadius: s * 0.225).addClip()
    icon.draw(in: NSRect(x: x, y: y, width: s, height: s))
    ctx.restoreGState()
}

func draw(_ text: String, _ font: NSFont, _ color: NSColor, _ x: Double, _ y: Double,
          kern: Double = 0) {
    let a: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color, .kern: kern]
    NSAttributedString(string: text, attributes: a).draw(at: NSPoint(x: x, y: y))
}

let grotesk = { (s: Double) in NSFont(name: "SpaceGrotesk-Bold", size: s)! }
let jakarta = { (s: Double) in NSFont(name: "PlusJakartaSans-Medium", size: s)! }
let mono    = { (s: Double) in NSFont(name: "JetBrainsMono-Medium", size: s)! }

draw("Nomad AI", grotesk(96), ink, 290, H - 232, kern: -3.5)
draw("Survival intelligence that works", grotesk(44), ink, 86, H - 330, kern: -1.2)
draw("with no signal at all.",            grotesk(44), ember, 86, H - 392, kern: -1.2)
draw("The chat AI, the maps, complete manuals and the emergency tools",
     jakarta(25), slate, 86, H - 468)
draw("all run on the phone itself. Put it in airplane mode and everything works.", jakarta(25), slate, 86, H - 506)
draw("IPHONE  ·  FREE  ·  NO SUBSCRIPTION  ·  OPEN SOURCE",
     mono(20), ember, 86, 56, kern: 1.6)

img.unlockFocus()

let out = repo + "/og-image.png"
let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
