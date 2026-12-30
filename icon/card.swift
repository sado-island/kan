// 画面用の絵を描く: swiftc icon/card.swift -o /tmp/card && /tmp/card 出力先.png [倍率(2か3)]
// 花札の「松に鶴」をイメージした札。260x396ptで、札のまわりは影のために透明にしてある
import AppKit
typealias F = CGFloat
func P(_ a: F, _ b: F) -> CGPoint { CGPoint(x: a, y: b) }
func c(_ h: UInt, _ a: F = 1) -> CGColor { CGColor(srgbRed: F(h>>16&255)/255, green: F(h>>8&255)/255, blue: F(h&255)/255, alpha: a) }
struct Rng { var s: UInt64 = 7; mutating func f(_ a: F, _ b: F) -> F { s = s &* 6364136223846793005 &+ 1442695040888963407; return a+(b-a)*F(s >> 40)/F(1 << 24) } }
var g = Rng(s: 700)
let srgb = CGColorSpace(name: CGColorSpace.sRGB)!
func ctx(_ w: Int, _ h: Int) -> CGContext { let k = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: srgb, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; k.setLineCap(.round); k.setLineJoin(.round); k.interpolationQuality = .high; return k }
let W = F(260), H = F(396), scale = CommandLine.arguments.count > 2 ? F(Double(CommandLine.arguments[2])!) : 3
let x = ctx(Int(W*scale), Int(H*scale))
// 版の色。画面の藤色になじむ淡い色合いにする
struct Ink { let red: UInt = 0xEDA9A0, sumi: UInt = 0x8C8596, paper: UInt = 0xF9F5FC, green: UInt = 0xB4D2BD, gold: UInt = 0xF5E8CB, beak: UInt = 0xF1E2BC, leg: UInt = 0xA9A2B2, sun: UInt = 0xF3BBB2, frame: UInt = 0xFFFFFF }
let k = Ink()
func fill(_ p: CGPath, _ col: UInt, _ a: F = 1) { x.addPath(p); x.setFillColor(c(col, a)); x.fillPath() }
func edge(_ p: CGPath, _ col: UInt, _ w: F) { x.addPath(p); x.setStrokeColor(c(col)); x.setLineWidth(w); x.strokePath() }
func dot(_ p: CGPoint, _ r: F, _ col: UInt, _ a: F = 1) { fill(CGPath(ellipseIn: CGRect(x: p.x-r, y: p.y-r, width: r*2, height: r*2), transform: nil), col, a) }
func line(_ a: CGPoint, _ b: CGPoint, _ w: F, _ col: UInt, via q: CGPoint? = nil) { x.setStrokeColor(c(col)); x.setLineWidth(w); x.move(to: a); if let q = q { x.addQuadCurve(to: b, control: q) } else { x.addLine(to: b) }; x.strokePath() }
func along(_ v: [CGPoint], _ t: F) -> CGPoint { let n = v.count-1, f = min(F(n)-0.0001, max(0, t*F(n))), i = Int(f), u = f-F(i), a = v[max(0, i-1)], b = v[i], d = v[i+1], e = v[min(n, i+2)]
  func m(_ a: F, _ b: F, _ d: F, _ e: F) -> F { let p = 2*b+(d-a)*u; let q = (2*a-5*b+4*d-e)*u*u; let r = (3*b-a-3*d+e)*u*u*u; return (p+q+r)/2 }
  return P(m(a.x, b.x, d.x, e.x), m(a.y, b.y, d.y, e.y)) }
func strip(_ v: [CGPoint], _ t0: F, _ t1: F, _ lo: (F) -> F, _ hi: (F) -> F) -> CGPath { let n = 50, q = CGMutablePath(); var A: [CGPoint] = [], B: [CGPoint] = []
  for i in 0...n { let t = t0+(t1-t0)*F(i)/F(n), p = along(v, t), a = along(v, max(0, t-0.01)), b = along(v, min(1, t+0.01)), l = max(0.01, hypot(b.x-a.x, b.y-a.y)), nx = -(b.y-a.y)/l, ny = (b.x-a.x)/l
    A.append(P(p.x+nx*lo(t), p.y+ny*lo(t))); B.append(P(p.x+nx*hi(t), p.y+ny*hi(t))) }
  q.addLines(between: A+B.reversed()); q.closeSubpath(); return q }
// 羽一枚
func feather(_ a: CGPoint, _ b: CGPoint, _ w: F, _ bend: F, _ col: UInt, _ out: UInt, _ lw: F, shaft: Bool = true, tip: UInt? = nil) {
  let dx = b.x-a.x, dy = b.y-a.y, l = max(1, hypot(dx, dy)), n = P(-dy/l, dx/l), m = P(a.x+dx*0.6+n.x*bend, a.y+dy*0.6+n.y*bend), q = CGMutablePath()
  q.move(to: a); q.addCurve(to: b, control1: P(a.x+dx*0.3+n.x*(w*0.7+bend*0.8), a.y+dy*0.3+n.y*(w*0.7+bend*0.8)), control2: P(m.x+dx*0.32+n.x*w, m.y+dy*0.32+n.y*w))
  q.addCurve(to: a, control1: P(m.x+dx*0.32-n.x*w, m.y+dy*0.32-n.y*w), control2: P(a.x+dx*0.3-n.x*(w*0.7-bend*0.8), a.y+dy*0.3-n.y*(w*0.7-bend*0.8))); q.closeSubpath()
  fill(q, col); if let tip = tip { x.saveGState(); x.addPath(q); x.clip(); dot(b, w*1.35, tip); x.restoreGState() }
  if shaft { line(a, P(a.x+dx*0.86, a.y+dy*0.86), lw*0.6, out, via: P(m.x-dx*0.1, m.y-dy*0.1)) }; edge(q, out, lw) }
// 頭: d=くちばしの向き
func head(_ h: CGPoint, _ d: F, _ s: F = 1, flipCap: Bool = false) { x.saveGState(); x.translateBy(x: h.x, y: h.y); x.rotate(by: d); x.scaleBy(x: s, y: flipCap ? -s : s)
  let bill = CGMutablePath(); bill.move(to: P(20, 15)); bill.addQuadCurve(to: P(142, -8), control: P(80, 12)); bill.addQuadCurve(to: P(20, -17), control: P(80, -17)); bill.closeSubpath()
  fill(bill, k.beak); edge(bill, k.sumi, 5); line(P(26, 0), P(120, -7), 3.5, k.sumi)
  let sk = CGMutablePath(); sk.addEllipse(in: CGRect(x: -36, y: -28, width: 74, height: 56)); fill(sk, k.sumi)
  x.saveGState(); x.addPath(sk); x.clip(); let w = CGMutablePath(); w.move(to: P(-50, 40)); w.addLine(to: P(-6, 30)); w.addQuadCurve(to: P(-40, -30), control: P(-2, -2)); w.addLine(to: P(-60, -30)); w.closeSubpath(); fill(w, k.paper); x.restoreGState(); edge(sk, k.sumi, 5)
  let cap = CGMutablePath(); cap.move(to: P(-24, 20)); cap.addCurve(to: P(30, 15), control1: P(-14, 46), control2: P(22, 44)); cap.addQuadCurve(to: P(-24, 20), control: P(4, 10)); cap.closeSubpath(); fill(cap, k.red); edge(cap, k.sumi, 3.5)
  dot(P(10, 4), 7.5, k.paper); dot(P(11, 4), 4, k.sumi); x.restoreGState() }
func neck(_ v: [CGPoint], _ w0: F, _ w1: F, nape: F) {
  let w: (F) -> F = { w1+(w0-w1)*pow(1-$0, 1.9) }
  let all = strip(v, 0, 1, { -w($0) }, { w($0) }); edge(all, k.sumi, 12); fill(all, k.paper)
  let bl = strip(v, 0.3, 1, { t in nape > 0 ? -w(t) : -w(t)*(1-1.1*max(0, (t-0.7)/0.3)) }, { t in nape > 0 ? w(t)*(1-1.1*max(0, (t-0.7)/0.3)) : w(t) }); fill(bl, k.sumi)
  // 黒と白の境のぎざぎざ
  for i in 0..<5 { let u = F(i)/4*1.7-0.85, p = along(v, 0.31), a = along(v, 0.29), b = along(v, 0.33), l = hypot(b.x-a.x, b.y-a.y), n = P(-(b.y-a.y)/l, (b.x-a.x)/l), o = P(p.x+n.x*w(0.31)*u, p.y+n.y*w(0.31)*u); line(o, P(o.x-(b.x-a.x)/l*30, o.y-(b.y-a.y)/l*30), 9, k.sumi) } }
func crane(_ X: F, _ Y: F, _ s: F) {
  x.saveGState(); x.translateBy(x: X, y: Y); x.scaleBy(x: s, y: s)
  for (a, kn, f) in [(P(48, 285), P(72, 150), P(52, 8)), (P(-4, 280), P(10, 145), P(-14, 0))] {
    for (w, col) in [(F(17), k.sumi), (8, k.leg)] { line(a, kn, w, col); line(kn, f, w, col); for t in [P(-44, -10), P(-26, -22), P(6, -24), P(26, -4)] { line(f, P(f.x+t.x, f.y+t.y), w*0.8, col) } }; dot(kn, 11, k.sumi) }
  // 尾のように垂れる黒い三列風切
  for i in 0..<7 { let t = F(i)/6; feather(P(70+20*t, 400-60*t), P(300-70*t-26*sin(t * .pi), 330-150*t), 25, 26-10*t, k.sumi, k.paper, 4) }
  let nk = [P(-88, 400), P(-160, 500), P(-104, 600), P(-140, 700)]
  neck(nk, 78, 24, nape: 1)
  let b = CGMutablePath(); b.move(to: P(-152, 392)); b.addCurve(to: P(-20, 258), control1: P(-168, 312), control2: P(-108, 260)); b.addCurve(to: P(196, 330), control1: P(70, 256), control2: P(150, 285)); b.addCurve(to: P(-40, 474), control1: P(140, 420), control2: P(50, 474)); b.addCurve(to: P(-152, 392), control1: P(-110, 474), control2: P(-140, 440)); b.closeSubpath()
  edge(b, k.sumi, 7); fill(b, k.paper)
  // 首の付け根をつなぐ
  let j = strip(nk, 0, 0.2, { -(24+54*pow(1-$0, 1.9))+4 }, { (24+54*pow(1-$0, 1.9))-4 }); fill(j, k.paper)
  // 胸の毛筋
  for i in 0..<5 { let u = F(i); line(P(-128+u*17, 372-u*17), P(-104+u*20, 336-u*13), 4, k.sumi, via: P(-122+u*18, 350-u*15)) }
  // 翼: 羽を三段に重ねる
  for (n, ox, oy, len, w) in [(6, F(-20), F(330), F(176), F(19)), (5, -44, 362, 128, 18), (4, -60, 396, 84, 17)] as [(Int, F, F, F, F)] { for i in 0..<n { let t = F(i)/F(n-1), a = P(ox+30*t, oy-26+t*88*(len/176)+6), e = P(a.x+len*(1-0.12*t), a.y-22+26*t); feather(a, e, w, 9, k.paper, k.sumi, 4.5) } }
  head(nk.last!, .pi+0.12, 1.05, flipCap: true); x.restoreGState() }
// 松: 半円に放射状の線
func fan(_ p: CGPoint, _ r: F) { let q = CGMutablePath(), n = 9
  q.move(to: P(p.x-r, p.y)); for i in 0..<n { let a0 = .pi-F(i)/F(n) * .pi, a1 = .pi-F(i+1)/F(n) * .pi, m = (a0+a1)/2; q.addQuadCurve(to: P(p.x+cos(a1)*r, p.y+sin(a1)*r*0.86), control: P(p.x+cos(m)*r*1.17, p.y+sin(m)*r*1.0)) }
  q.addQuadCurve(to: P(p.x-r, p.y), control: P(p.x, p.y-r*0.2)); q.closeSubpath(); fill(q, k.sumi); edge(q, k.paper, 5)
  for i in 0..<19 { let a = 0.1+F(i)/18*(.pi-0.2), o = r*0.2, e = r*(i%2 == 0 ? 0.93 : 0.8); line(P(p.x+cos(a)*o, p.y+sin(a)*o*0.86), P(p.x+cos(a)*e, p.y+sin(a)*e*0.86), r*0.05, k.green) }
  dot(P(p.x, p.y+r*0.05), r*0.13, k.red) }
func fans(_ v: [(F, F, F)]) { for (a, b, r) in v.sorted(by: { $0.1 > $1.1 }) { fan(P(a, b), r) } }
func hillP(_ y: F, _ amp: F, _ ph: F) -> CGPath { let q = CGMutablePath(); q.move(to: P(-20, -40)); for i in stride(from: F(-20), through: 1060, by: 10) { q.addLine(to: P(i, y+amp*sin(i/170+ph))) }; q.addLine(to: P(1060, -40)); q.closeSubpath(); return q }
// 札
func card(_ cx: F, _ cy: F, _ h: F, _ rot: F = 0, border: UInt, bg: UInt, _ f: () -> Void) { let w = h*0.63, s = h/820
  x.saveGState(); x.translateBy(x: cx, y: cy); x.rotate(by: rot); let out = CGPath(roundedRect: CGRect(x: -w/2, y: -h/2, width: w, height: h), cornerWidth: 26*s, cornerHeight: 26*s, transform: nil)
  x.saveGState(); x.setShadow(offset: CGSize(width: 0, height: -6), blur: 18, color: c(0x2A1B50, 0.35)); fill(out, border); x.restoreGState()
  let i = CGPath(roundedRect: CGRect(x: -w/2+20*s, y: -h/2+20*s, width: w-40*s, height: h-40*s), cornerWidth: 12*s, cornerHeight: 12*s, transform: nil); x.addPath(i); x.clip(); fill(i, bg); x.translateBy(x: -w/2, y: -h/2); x.scaleBy(x: s, y: s); f(); x.restoreGState() }
// 版画のかすれ
func grain(_ n: Int = 2600) { x.saveGState(); x.setBlendMode(.sourceAtop); for _ in 0..<n { dot(P(g.f(274, 790), g.f(45, 865)), g.f(0.6, 2), g.f(0, 1) > 0.4 ? 0xFFF8E8 : k.sumi, g.f(0.06, 0.2)) }; x.restoreGState() }

// 札の中心(532, 455)が画像の中央に来るように合わせる
let u = W*scale/576; x.scaleBy(x: u, y: u); x.translateBy(x: 288-532, y: H/W*288-455)
card(532, 455, 820, border: k.frame, bg: k.paper) {
  dot(P(350, 610), 118, k.sun); fill(hillP(150, 26, 1), k.gold); crane(266, 125, 0.71)
  fans([(60, 60, 105), (200, 20, 100), (330, 40, 100), (460, 70, 110), (480, 190, 80)]) }
grain(1100)
try! NSBitmapImageRep(cgImage: x.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
