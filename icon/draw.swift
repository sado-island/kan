// アイコンを描く: swiftc icon/draw.swift -o /tmp/draw && /tmp/draw 出力先.png
// 画面用に鶴と松だけを背景なしで描く: /tmp/draw 出力先.png scene
// 「和暦西暦」のアイコンと同じ描き方で、丹頂鶴と松を描く。環は十二支の12区画
import AppKit
let W = CGFloat(1024), scene = CommandLine.arguments.count > 2
func c(_ h: UInt, _ a: CGFloat = 1) -> CGColor { CGColor(srgbRed: CGFloat(h>>16&255)/255, green: CGFloat(h>>8&255)/255, blue: CGFloat(h&255)/255, alpha: a) }
func P(_ a: CGFloat, _ b: CGFloat) -> CGPoint { CGPoint(x: a, y: b) }
func mix(_ a: UInt, _ b: UInt, _ t: CGFloat) -> UInt {
  let t = min(1, max(0, t))
  func ch(_ s: UInt) -> UInt { let p = CGFloat((a >> s) & 255), q = CGFloat((b >> s) & 255); return UInt((p + (q-p)*t).rounded()) << s }
  return ch(16) | ch(8) | ch(0) }
func step(_ a: CGFloat, _ b: CGFloat, _ v: CGFloat) -> CGFloat { let t = min(1, max(0, (v-a)/(b-a))); return t*t*(3-2*t) }
func near(_ p: CGPoint, _ cx: CGFloat, _ cy: CGFloat, _ rx: CGFloat, _ ry: CGFloat) -> CGFloat { 1 - step(0.2, 1, hypot((p.x-cx)/rx, (p.y-cy)/ry)) }
struct Rng { var s: UInt64 = 20; mutating func f(_ a: CGFloat, _ b: CGFloat) -> CGFloat { s = s &* 6364136223846793005 &+ 1442695040888963407; return a + (b-a) * CGFloat(s >> 40) / CGFloat(1 << 24) } }
var g = Rng()
let x = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: (scene ? CGImageAlphaInfo.premultipliedLast : .noneSkipLast).rawValue)!
x.setLineCap(.round); x.setLineJoin(.round)

func line(_ a: CGPoint, _ b: CGPoint, _ q: CGPoint, _ w: CGFloat, _ col: CGColor) {
  x.setStrokeColor(col); x.setLineWidth(w); x.move(to: a); x.addQuadCurve(to: b, control: q); x.strokePath() }
func fill(_ p: CGPath, _ col: CGColor) { x.addPath(p); x.setFillColor(col); x.fillPath() }
func dot(_ p: CGPoint, _ r: CGFloat, _ col: CGColor) { x.setFillColor(col); x.fillEllipse(in: CGRect(x: p.x-r, y: p.y-r, width: r*2, height: r*2)) }
// 羽毛: 場所ごとの色(tone)と向き(flow)に沿った細い線を重ねる
func fur(_ path: CGPath, _ n: Int, _ len: CGFloat, tone: (CGPoint) -> UInt, flow: (CGPoint) -> CGFloat) {
  let r = path.boundingBox
  for _ in 0..<n { let p = P(g.f(r.minX, r.maxX), g.f(r.minY, r.maxY)); if !path.contains(p) { continue }
    let a = flow(p) + g.f(-0.16, 0.16), edge = !path.contains(P(p.x + cos(a)*len, p.y + sin(a)*len)), l = len * (edge ? g.f(0.3, 0.6) : g.f(0.6, 1.2)), q = g.f(-1, 1), t = tone(p)
    line(p, P(p.x + cos(a)*l, p.y + sin(a)*l), P(p.x + cos(a+0.18)*l*0.5, p.y + sin(a+0.18)*l*0.5), g.f(1.2, 2.6), c(q > 0 ? mix(t, 0xFFFFFF, q*0.35) : mix(t, 0x3A4650, -q*0.22), 0.6)) } }

if !scene {
// 地色
x.drawLinearGradient(CGGradient(colorsSpace: nil, colors: [c(0xD6C8F0), c(0x8675C4)] as CFArray, locations: [0, 1])!, start: P(0, W), end: P(W, 0), options: [])
// 十二支の環。文字の後ろは途切れさせる
x.saveGState(); x.addRect(CGRect(x: 0, y: 0, width: W, height: W)); x.addRect(CGRect(x: 627, y: 380, width: 397, height: 604)); x.clip(using: .evenOdd); x.setLineCap(.butt)
for i in 0..<12 { let on = i == 9, a0 = CGFloat.pi/2 - CGFloat(i)/12 * 2 * .pi - 0.013, a1 = a0 - 2 * .pi/12 + 0.026
  x.setStrokeColor(on ? c(0xE8503F) : c(0xFAF5FF, 0.45)); x.setLineWidth(on ? 78 : 46)
  x.addArc(center: P(W/2, W/2), radius: on ? 414 : 398, startAngle: a0, endAngle: a1, clockwise: true); x.strokePath() }
x.restoreGState()
// 文字
func glyph(_ s: String, _ cx: CGFloat, _ cy: CGFloat) {
  let l = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: [.font: NSFont(name: "HiraMinProN-W6", size: 290)!, .foregroundColor: NSColor.white]))
  x.textPosition = .zero; let b = CTLineGetImageBounds(l, x); x.textPosition = P(cx - b.midX, cy - b.midY); CTLineDraw(l, x) }
glyph("干", 800, 827); glyph("支", 800, 537)
}

x.saveGState(); x.translateBy(x: -24, y: 0)  // 鶴を文字から離す
// 脚
for (top, knee, foot, col) in [(P(505, 330), P(528, 215), P(506, 124), UInt(0x39444B)), (P(440, 330), P(452, 205), P(432, 114), 0x56646C)] {
  for (a, b, w) in [(top, knee, CGFloat(19)), (knee, foot, 14)] {
    line(a, b, P((a.x+b.x)/2, (a.y+b.y)/2), w, c(col)); line(P(a.x-4, a.y), P(b.x-4, b.y), P((a.x+b.x)/2-4, (a.y+b.y)/2), 3.5, c(mix(col, 0xFFFFFF, 0.4), 0.8)) }
  dot(knee, 13, c(col)) }

// 体
let body = CGMutablePath(); body.move(to: P(292, 500))
body.addCurve(to: P(400, 304), control1: P(262, 410), control2: P(310, 330)); body.addCurve(to: P(600, 322), control1: P(470, 284), control2: P(540, 296))
body.addCurve(to: P(640, 350), control1: P(615, 326), control2: P(630, 336)); body.addCurve(to: P(560, 498), control1: P(640, 410), control2: P(610, 465))
body.addCurve(to: P(372, 560), control1: P(500, 532), control2: P(430, 540)); body.addCurve(to: P(292, 500), control1: P(340, 566), control2: P(304, 540)); body.closeSubpath()
func white(_ p: CGPoint) -> UInt {
  var t = mix(0xF8F8F4, 0xA9BAC2, 0.75 * (1 - step(300, 410, p.y - (p.x-400)*0.06)))
  t = mix(t, 0xFFFFFF, 0.8 * near(p, 350, 470, 90, 90)); return mix(t, 0xC9D3D6, 0.5 * near(p, 440, 370, 130, 50)) }
func shade(_ path: CGPath, _ tone: (CGPoint) -> UInt) { x.saveGState(); x.addPath(path); x.clip(); x.setShouldAntialias(false); let r = path.boundingBox
  for u in stride(from: r.minX, to: r.maxX, by: 4) { for v in stride(from: r.minY, to: r.maxY, by: 4) { x.setFillColor(c(tone(P(u+2, v+2)))); x.fill(CGRect(x: u, y: v, width: 5, height: 5)) } }
  x.restoreGState() }
func bodyFlow(_ p: CGPoint) -> CGFloat { -0.35 - 0.95 * near(p, 290, 450, 130, 150) }

// 首: 中心線にそって太さを変える。のど側は黒、うなじは白
let n0 = P(352, 470), n1 = P(200, 610), n2 = P(400, 650), n3 = P(292, 800)
func neckAt(_ t: CGFloat) -> (CGPoint, CGPoint) { let s = 1-t
  let p = P(s*s*s*n0.x + 3*s*s*t*n1.x + 3*s*t*t*n2.x + t*t*t*n3.x, s*s*s*n0.y + 3*s*s*t*n1.y + 3*s*t*t*n2.y + t*t*t*n3.y)
  let d = P(3*s*s*(n1.x-n0.x) + 6*s*t*(n2.x-n1.x) + 3*t*t*(n3.x-n2.x), 3*s*s*(n1.y-n0.y) + 6*s*t*(n2.y-n1.y) + 3*t*t*(n3.y-n2.y)), l = hypot(d.x, d.y)
  return (p, P(d.y/l, -d.x/l)) }                                        // 点と、うなじ側への向き
func half(_ t: CGFloat) -> CGFloat { 31 + 55 * pow(1-t, 2.2) }
func strip(_ a: CGFloat, _ b: CGFloat, _ lo: (CGFloat) -> CGFloat, _ hi: (CGFloat) -> CGFloat) -> CGPath { let q = CGMutablePath(); let n = 60
  for i in 0...n { let t = a + (b-a)*CGFloat(i)/CGFloat(n), (p, d) = neckAt(t), k = half(t)*lo(t); let v = P(p.x + d.x*k, p.y + d.y*k); i == 0 ? q.move(to: v) : q.addLine(to: v) }
  for i in (0...n).reversed() { let t = a + (b-a)*CGFloat(i)/CGFloat(n), (p, d) = neckAt(t), k = half(t)*hi(t); q.addLine(to: P(p.x + d.x*k, p.y + d.y*k)) }
  q.closeSubpath(); return q }
func neckFlow(_ p: CGPoint) -> CGFloat { var best = CGFloat.infinity, a = CGFloat(0)
  for i in 0...24 { let t = CGFloat(i)/24, (q, d) = neckAt(t), l = hypot(q.x-p.x, q.y-p.y); if l < best { best = l; a = atan2(-d.x, d.y) + .pi/2 + .pi/2 } }
  return a }
shade(body, white); fur(body, 9000, 24, tone: white, flow: bodyFlow)
let neck = strip(0, 1, { _ in -1 }, { _ in 1 })
let neckWhite: (CGPoint) -> UInt = { p in mix(0xF6F6F2, 0xFFFFFF, near(p, 330, 680, 80, 120)) }
fill(neck, c(0xF6F6F2)); fur(neck, 5000, 16, tone: neckWhite, flow: neckFlow)
let black = strip(0.27, 1, { _ in -1 }, { t in -1 + 2 * step(0.25, 0.5, t) * (1 - 0.42 * step(0.5, 0.9, t)) })
fill(black, c(0x1E2226)); fur(black, 4200, 16, tone: { _ in 0x23282D }, flow: neckFlow)

// 三列風切: 尾をおおって垂れる黒い羽
for i in 0..<8 { let t = CGFloat(i)/7, s = P(490 + 10*t, 392 + 96*t), e = P(634 + 38*sin(t * .pi * 0.62), 236 + 112*t), m = P(618 + 18*t, 392 + 88*t)
  let f = CGMutablePath(); f.move(to: P(s.x, s.y-14)); f.addQuadCurve(to: e, control: P(m.x-22, m.y-26)); f.addQuadCurve(to: P(s.x, s.y+14), control: P(m.x+18, m.y+18)); f.closeSubpath()
  x.saveGState(); x.setShadow(offset: CGSize(width: 0, height: -3), blur: 6, color: c(0x0A1014, 0.5)); fill(f, c(mix(0x171B1F, 0x2C343A, t))); x.restoreGState()
  line(P(s.x+6, s.y+11), e, P(m.x+13, m.y+13), 2.6, c(0x8798A2, 0.85)); line(s, e, P(m.x-2, m.y-4), 1.8, c(0x55636C, 0.9)) }
// 翼: 白い雨覆を瓦のように重ねる
for r in 0..<3 { for i in 0..<(6-r/2) { let t = CGFloat(i)/CGFloat(5-r/2), q = P(590 - CGFloat(r)*52 - 34*t, 372 + CGFloat(r)*8 + (106 - CGFloat(r)*4)*t)
  let f = CGMutablePath(); f.move(to: P(q.x-86, q.y+34)); f.addQuadCurve(to: P(q.x, q.y-10), control: P(q.x-4, q.y+32)); f.addQuadCurve(to: P(q.x-86, q.y-6), control: P(q.x-34, q.y-24)); f.closeSubpath()
  fill(f, c(mix(0xE9EEEE, 0xFFFFFF, t))); line(P(q.x-50, q.y-16), P(q.x, q.y-10), P(q.x-16, q.y-20), 3, c(0x8FA2AB, 0.8)); line(P(q.x-60, q.y+8), P(q.x-10, q.y-4), P(q.x-30, q.y+6), 1.6, c(0xB3C0C5, 0.8)) } }
let shoulder = CGMutablePath(); shoulder.move(to: P(330, 520)); shoulder.addCurve(to: P(545, 500), control1: P(400, 556), control2: P(480, 530)); shoulder.addCurve(to: P(400, 400), control1: P(480, 470), control2: P(430, 440)); shoulder.addCurve(to: P(330, 520), control1: P(350, 420), control2: P(320, 470)); shoulder.closeSubpath()
fill(shoulder, c(0xFAFAF7)); fur(shoulder, 3200, 24, tone: white, flow: bodyFlow)
// 頭
let H = P(284, 812)
let bill = CGMutablePath(); bill.move(to: P(H.x-30, H.y+20)); bill.addQuadCurve(to: P(H.x-190, H.y-30), control: P(H.x-100, H.y+8)); bill.addQuadCurve(to: P(H.x-28, H.y-18), control: P(H.x-100, H.y-24)); bill.closeSubpath()
fill(bill, c(0xB9B58E)); x.saveGState(); x.addPath(bill); x.clip()
let low = CGMutablePath(); low.move(to: P(H.x-20, H.y-1)); low.addLine(to: P(H.x-190, H.y-30)); low.addLine(to: P(H.x-20, H.y-50)); low.closeSubpath(); fill(low, c(0x85835F)); x.restoreGState()
line(P(H.x-34, H.y), P(H.x-180, H.y-28), P(H.x-105, H.y-10), 2.4, c(0x4B4A34)); line(P(H.x-58, H.y+4), P(H.x-86, H.y-1), P(H.x-72, H.y+4), 4, c(0x4B4A34))
let head = CGMutablePath(); head.move(to: P(H.x-50, H.y+4)); head.addCurve(to: P(H.x+6, H.y+44), control1: P(H.x-42, H.y+30), control2: P(H.x-20, H.y+44)); head.addCurve(to: P(H.x+50, H.y-6), control1: P(H.x+36, H.y+44), control2: P(H.x+52, H.y+22))
head.addCurve(to: P(H.x+8, H.y-44), control1: P(H.x+46, H.y-32), control2: P(H.x+30, H.y-44)); head.addCurve(to: P(H.x-50, H.y+4), control1: P(H.x-22, H.y-42), control2: P(H.x-46, H.y-20)); head.closeSubpath()
let headTone: (CGPoint) -> UInt = { p in mix(0x23282D, 0xF8F8F4, step(-5, 5, (p.x-H.x-6) + (p.y-H.y)*0.25)) }
shade(head, headTone); fur(head, 2200, 11, tone: headTone, flow: { _ in -0.5 })
let crown = CGMutablePath(); crown.move(to: P(H.x-42, H.y+20)); crown.addCurve(to: P(H.x+4, H.y+52), control1: P(H.x-34, H.y+42), control2: P(H.x-16, H.y+52)); crown.addCurve(to: P(H.x+40, H.y+28), control1: P(H.x+22, H.y+52), control2: P(H.x+36, H.y+42)); crown.addCurve(to: P(H.x-42, H.y+20), control1: P(H.x+14, H.y+24), control2: P(H.x-14, H.y+20)); crown.closeSubpath()
fill(crown, c(0xD9301F)); for _ in 0..<420 { let p = P(g.f(H.x-42, H.x+40), g.f(H.y+18, H.y+52)); if crown.contains(p) { dot(p, g.f(1, 2.4), c(g.f(0, 1) > 0.5 ? 0xF4644C : 0xAE1D12, 0.8)) } }
let e = P(H.x-6, H.y+6); dot(e, 13, c(0x0D0B09)); dot(e, 10.5, c(0x8A5A30)); dot(e, 7.4, c(0x0C0907)); dot(P(e.x-3.5, e.y+4), 3, c(0xFFFFFF))

x.restoreGState()

// 松: 枝と、扇形に開く針葉
let bough = CGMutablePath(); bough.move(to: P(1060, 300)); bough.addCurve(to: P(150, 72), control1: P(860, 120), control2: P(480, 150)); bough.addCurve(to: P(1060, 216), control1: P(480, 96), control2: P(860, 50)); bough.closeSubpath()
x.saveGState(); x.addPath(bough); x.clip(); x.setFillColor(c(0x3B2A1C)); x.fill(bough.boundingBox)
for _ in 0..<2600 { let p = P(g.f(150, 1040), g.f(50, 300)); if !bough.contains(p) { continue }
  let up = !bough.contains(P(p.x, p.y+12)), l = g.f(8, 24); line(p, P(p.x+l, p.y+l*0.22), P(p.x+l*0.5, p.y+l*0.2), g.f(2, 4.4), c(up ? 0xA08060 : g.f(0, 1) > 0.5 ? 0x7A5C42 : 0x1C120A, 0.55)) }
x.restoreGState()
// 枝をつかむ指
for (f, col) in [(P(482, 124), UInt(0x39444B)), (P(408, 114), 0x56646C)] { for d in [CGFloat(24), -40, -22, -3] {
  line(f, P(f.x+d, f.y-22), P(f.x+d*1.05, f.y+3), 10, c(mix(col, 0x1C2226, d == -22 ? 0 : 0.2))); line(P(f.x+d, f.y-22), P(f.x+d+2, f.y-33), P(f.x+d-1, f.y-28), 5, c(0x15191C)) } }
func pine(_ p: CGPoint, _ r: CGFloat, _ turn: CGFloat) {
  for layer in 0..<3 { for i in 0..<46 { let t = CGFloat(i)/45, a = turn + (t-0.5) * 3.5 + g.f(-0.05, 0.05), l = r * (1 - CGFloat(layer)*0.17) * g.f(0.9, 1.04) * (0.8 + 0.2*sin(t * .pi))
    let col = mix([0x1F4A2C, 0x3C7A3C, 0x76AD50][layer], 0xC4DC84, g.f(0, 0.22)); line(p, P(p.x + cos(a)*l, p.y + sin(a)*l), P(p.x + cos(a+0.08)*l*0.5, p.y + sin(a+0.08)*l*0.5), 4.6 - CGFloat(layer)*0.7, c(col)) } }
  for i in 0..<5 { let a = turn + CGFloat(i-2)*0.5; dot(P(p.x + cos(a)*9, p.y + sin(a)*9), 8, c(i % 2 == 0 ? 0x9A6B3E : 0xB98A55)) } }
pine(P(610, 86), 118, 1.75); pine(P(170, 60), 128, 1.75); pine(P(860, 140), 160, 1.65)

let image = scene ? x.makeImage()!.cropping(to: CGRect(x: 40, y: 134, width: 984, height: 870))! : x.makeImage()!
try! NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
