// タブボタンの線画を描く: swiftc icon/tabs.swift -o /tmp/tabs && /tmp/tabs kan/Assets.xcassets
// 色はアプリ側で付けるので黒一色で描く(template)。100x100の座標を30ptに縮める
import AppKit
let pi = CGFloat.pi, w = CGFloat(5)
func P(_ a: CGFloat, _ b: CGFloat) -> CGPoint { CGPoint(x: a, y: b) }
func circle(_ x: CGContext, _ p: CGPoint, _ r: CGFloat) { x.strokeEllipse(in: CGRect(x: p.x-r, y: p.y-r, width: r*2, height: r*2)) }
func dot(_ x: CGContext, _ p: CGPoint, _ r: CGFloat) { x.fillEllipse(in: CGRect(x: p.x-r, y: p.y-r, width: r*2, height: r*2)) }
func line(_ x: CGContext, _ a: CGPoint, _ b: CGPoint, _ w: CGFloat) { x.setLineWidth(w); x.move(to: a); x.addLine(to: b); x.strokePath() }
let icons: [(String, (CGContext) -> Void)] = [
  ("tabMain", { x in  // 暗記カード
    x.saveGState(); x.translateBy(x: 9, y: 5); x.rotate(by: -0.24)
    x.addPath(CGPath(roundedRect: CGRect(x: -23, y: -32, width: 48, height: 66), cornerWidth: 9, cornerHeight: 9, transform: nil)); x.strokePath(); x.restoreGState()
    let f = CGPath(roundedRect: CGRect(x: -36, y: -38, width: 50, height: 68), cornerWidth: 9, cornerHeight: 9, transform: nil)
    x.setBlendMode(.clear); x.addPath(f); x.fillPath(); x.setBlendMode(.normal); x.addPath(f); x.strokePath()
    let l = CTLineCreateWithAttributedString(NSAttributedString(string: "甲", attributes: [.font: NSFont(name: "HiraMinProN-W6", size: 32)!, .foregroundColor: NSColor.black]))
    x.textPosition = .zero; let b = CTLineGetImageBounds(l, x); x.textPosition = P(-11 - b.midX, -4 - b.midY); CTLineDraw(l, x) }),
  ("tabKanshi", { x in circle(x, P(-15, 0), 26); circle(x, P(15, 0), 26); dot(x, .zero, 6) }),  // 干と支の組み合わせ
  ("tabKan", { x in for k in 0..<5 { let a = pi/2 + CGFloat(k)*2*pi/5; circle(x, P(cos(a)*28, sin(a)*28), 12) } }),  // 五行
  ("tabShi", { x in circle(x, .zero, 38); dot(x, .zero, 6)  // 十二の方位・時刻
    for k in 0..<12 { let a = CGFloat(k)*pi/6, r: CGFloat = k%3 == 0 ? 22 : 27; line(x, P(cos(a)*30, sin(a)*30), P(cos(a)*r, sin(a)*r), 4) } }),
  ("tabAbout", { x in circle(x, .zero, 38); dot(x, P(0, 19), 4.5); line(x, P(0, 3), P(0, -20), 6) }),
]
for (name, draw) in icons {
  let dir = CommandLine.arguments[1] + "/\(name).imageset"
  try! FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
  for s in 1...3 { let n = 30*s
    let x = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    x.scaleBy(x: CGFloat(n)/100, y: CGFloat(n)/100); x.translateBy(x: 50, y: 50); x.setLineWidth(w); x.setLineCap(.round); x.setLineJoin(.round); draw(x)
    try! NSBitmapImageRep(cgImage: x.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(dir)/\(name)\(s == 1 ? "" : "@\(s)x").png")) }
  let imgs = (1...3).map { "    {\n      \"filename\" : \"\(name)\($0 == 1 ? "" : "@\($0)x").png\",\n      \"idiom\" : \"universal\",\n      \"scale\" : \"\($0)x\"\n    }" }.joined(separator: ",\n")
  try! "{\n  \"images\" : [\n\(imgs)\n  ],\n  \"info\" : {\n    \"author\" : \"xcode\",\n    \"version\" : 1\n  },\n  \"properties\" : {\n    \"template-rendering-intent\" : \"template\"\n  }\n}\n".write(toFile: "\(dir)/Contents.json", atomically: true, encoding: .utf8)
}
