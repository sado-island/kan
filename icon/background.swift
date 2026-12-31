// 画面の背景画を描く: swiftc icon/background.swift -o /tmp/background && /tmp/background 出力先.png [倍率(2か3)]
// 日輪を背に歩くタンチョウ。背景のグラデーションが透けるように地は透明にする
// 画面の下端に合わせ、余った左右は切り落とすので、鶴と日輪は中央に置く
// iPhoneでは下から170ほどがタブバーに隠れるので、足元はそれより上に置く
// 座標は横中央が0、下端が0、高さ1000。左右は±1225まで見える
import AppKit
typealias F = CGFloat
typealias V = (F, F, F)   // x, y, 太さ
func P(_ a: F, _ b: F) -> CGPoint { CGPoint(x: a, y: b) }
func c(_ h: UInt, _ a: F = 1) -> CGColor { CGColor(srgbRed: F(h>>16&255)/255, green: F(h>>8&255)/255, blue: F(h&255)/255, alpha: a) }
struct Rng { var s: UInt64 = 7; mutating func f(_ a: F, _ b: F) -> F { s = s &* 6364136223846793005 &+ 1442695040888963407; return a+(b-a)*F(s >> 40)/F(1 << 24) } }
var g = Rng(s: 700)
func ctx(_ w: Int, _ h: Int) -> CGContext { let k = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; k.setLineCap(.round); k.setLineJoin(.round); k.interpolationQuality = .high; return k }
let W = F(1176), H = F(480), scale = CommandLine.arguments.count > 2 ? F(Double(CommandLine.arguments[2])!) : 3
let x = ctx(Int(W*scale), Int(H*scale))
let WHITE: UInt = 0xFDFBFF, BLACK: UInt = 0x2E2B38, LEG: UInt = 0x3A3844, LINE: UInt = 0xC3BCD4, SUN: UInt = 0xF0A79B, GOLD: UInt = 0xE9D29A

// ---- 基本の部品
func fill(_ p: CGPath, _ col: UInt, _ a: F = 1) { x.addPath(p); x.setFillColor(c(col, a)); x.fillPath() }
func edge(_ p: CGPath, _ col: UInt, _ w: F, _ a: F = 1) { if w <= 0 { return }; x.addPath(p); x.setStrokeColor(c(col, a)); x.setLineWidth(w); x.strokePath() }
func circ(_ p: CGPoint, _ r: F) -> CGPath { CGPath(ellipseIn: CGRect(x: p.x-r, y: p.y-r, width: r*2, height: r*2), transform: nil) }
func dot(_ p: CGPoint, _ r: F, _ col: UInt, _ a: F = 1) { fill(circ(p, r), col, a) }
func poly(_ v: [CGPoint]) -> CGPath { let q = CGMutablePath(); q.addLines(between: v); q.closeSubpath(); return q }
func at(_ X: F, _ Y: F, _ s: F = 1, rot: F = 0, flip: Bool = false, _ f: () -> Void) { x.saveGState(); x.translateBy(x: X, y: Y); x.rotate(by: rot); x.scaleBy(x: flip ? -s : s, y: s); f(); x.restoreGState() }
func clip(_ p: CGPath, _ f: () -> Void) { x.saveGState(); x.addPath(p); x.clip(); f(); x.restoreGState() }
func spl(_ v: [V], _ t: F) -> V { let n = v.count-1, f = min(F(n)-0.0001, max(0, t*F(n))), i = Int(f), u = f-F(i), a = v[max(0, i-1)], b = v[i], d = v[i+1], e = v[min(n, i+2)]
  func m(_ a: F, _ b: F, _ d: F, _ e: F) -> F { let p = 2*b+(d-a)*u, q = (2*a-5*b+4*d-e)*u*u, r = (3*b-a-3*d+e)*u*u*u; return (p+q+r)/2 }
  return (m(a.0, b.0, d.0, e.0), m(a.1, b.1, d.1, e.1), max(0.5, m(a.2, b.2, d.2, e.2))) }
func nrm(_ v: [V], _ t: F) -> CGPoint { let a = spl(v, max(0, t-0.008)), b = spl(v, min(1, t+0.008)), l = max(0.01, hypot(b.0-a.0, b.1-a.1)); return P(-(b.1-a.1)/l, (b.0-a.0)/l) }
// 太さの変わる線。円と台形をつないで、曲がりのきつい所でも破れない形にする
func blob(_ v: [V], _ t0: F = 0, _ t1: F = 1, n: Int = 90) -> CGPath { var q: CGPath = CGMutablePath(); let m = CGMutablePath(); var last: (CGPoint, CGPoint)? = nil
  for i in 0...n { let t = t0+(t1-t0)*F(i)/F(n), p = spl(v, t), d = nrm(v, t), A = P(p.0+d.x*p.2, p.1+d.y*p.2), B = P(p.0-d.x*p.2, p.1-d.y*p.2)
    m.addPath(circ(P(p.0, p.1), p.2)); if let l = last { var pts = [l.0, A, B, l.1]; var s: F = 0; for j in 0..<4 { let a = pts[j], b = pts[(j+1)%4]; s += a.x*b.y-b.x*a.y }; if s < 0 { pts.reverse() }; m.addPath(poly(pts)) }; last = (A, B) }
  q = m.normalized(using: .winding); return q }
func strip(_ v: [V], _ t0: F, _ t1: F, _ lo: (F) -> F, _ hi: (F) -> F) -> CGPath { var A: [CGPoint] = [], B: [CGPoint] = []
  for i in 0...60 { let u = F(i)/60, t = t0+(t1-t0)*u, p = spl(v, t), d = nrm(v, t); A.append(P(p.0+d.x*p.2*lo(u), p.1+d.y*p.2*lo(u))); B.append(P(p.0+d.x*p.2*hi(u), p.1+d.y*p.2*hi(u))) }
  return poly(A+B.reversed()) }
func smooth(_ v: [CGPoint]) -> CGPath { let q = CGMutablePath(), n = v.count; q.move(to: v[0]); for i in 0..<n { let a = v[(i+n-1)%n], b = v[i], d = v[(i+1)%n], e = v[(i+2)%n]; q.addCurve(to: d, control1: P(b.x+(d.x-a.x)/6, b.y+(d.y-a.y)/6), control2: P(d.x-(e.x-b.x)/6, d.y-(e.y-b.y)/6)) }; q.closeSubpath(); return q }
func hill(_ y: F, _ amp: F, _ ph: F, _ len: F = 300) -> CGPath { var v = [P(-1300, -60)]; for i in stride(from: F(-1300), through: 1300, by: 10) { v.append(P(i, y+amp*sin(i/len+ph))) }; v.append(P(1300, -60)); return poly(v) }
// 先の丸い羽一枚
func feather(_ a: CGPoint, _ ang: F, _ l: F, _ w: F, _ bend: F) {
  let q = CGMutablePath(); q.move(to: P(0, 0)); q.addCurve(to: P(l, bend), control1: P(l*0.25, w*0.9), control2: P(l*0.86, w*1.15+bend)); q.addCurve(to: P(0, 0), control1: P(l*0.96, bend-w*0.75), control2: P(l*0.4, -w*0.85)); q.closeSubpath()
  at(a.x, a.y, rot: ang) { fill(q, WHITE); edge(q, LINE, 2.2) } }

// ---- 鶴
func leg(_ v: [CGPoint], _ w: F = 9) { let col = LEG
  for (a, b, p, q) in [(v[0], v[1], w*1.25, w*0.62), (v[1], v[2], w*0.62, w*0.55)] { fill(blob([(a.x, a.y, p), ((a.x+b.x)/2, (a.y+b.y)/2, (p+q)*0.42), (b.x, b.y, q)], n: 24), col) }; dot(v[1], w*0.95, col)
  for (dx, dy) in [(F(-58), F(-9)), (-40, -20), (-8, -24), (24, -5)] { fill(blob([(v[2].x, v[2].y, w*0.5), (v[2].x+dx*0.5, v[2].y+dy*0.35, w*0.42), (v[2].x+dx, v[2].y+dy, w*0.2)], n: 14), col) } }
// すねの上のほうは白い羽毛におおわれる
func thigh(_ a: CGPoint, _ e: CGPoint) { let q = blob([(a.x, a.y+30, 38), (a.x+(e.x-a.x)*0.3, a.y+(e.y-a.y)*0.3, 16), (a.x+(e.x-a.x)*0.58, a.y+(e.y-a.y)*0.58, 7)], n: 30); edge(q, LINE, 2); fill(q, WHITE) }
// たたんだ翼。白い雨覆はなめらかで、黒い次列・三列風切が房になって白い尾をおおう
func fold() { for i in 0..<4 { feather(P(120, 8-F(i)*9), -0.28-0.1*F(i), 118, 13, -4) }
  for i in 0..<11 { let u = F(i)/10, j = g.f(-9, 9), v: [V] = [(70+16*u, 48-58*u, 12), (150-10*u, 60-80*u, 20), (226-50*u+j, 14-74*u, 16), (268-88*u+j*1.6, -62-52*u+j, 1.2)], q = blob(v, n: 30); edge(q, i%2 == 0 ? 0x77728A : 0x5A5568, 2.4); fill(q, LEG) }
  let w = CGMutablePath(); w.move(to: P(-128, 14)); w.addCurve(to: P(20, 84), control1: P(-112, 72), control2: P(-50, 92)); w.addCurve(to: P(172, 14), control1: P(92, 78), control2: P(140, 54)); w.addCurve(to: P(20, -56), control1: P(130, -16), control2: P(80, -52)); w.addCurve(to: P(-128, 14), control1: P(-60, -62), control2: P(-122, -36)); w.closeSubpath()
  fill(w, WHITE); clip(w) { for (r, n, l) in [(0, 6, F(104)), (1, 5, F(84))] { for i in 0..<n { let u = F(i)/F(n-1); feather(P(68-F(r)*52-14*u, -42+u*100), -0.1+0.02*u, l, 17, -4) } } }
  let e = CGMutablePath(); e.move(to: P(-122, -4)); e.addCurve(to: P(20, -56), control1: P(-108, -40), control2: P(-52, -60)); e.addCurve(to: P(150, -8), control1: P(76, -52), control2: P(118, -30)); edge(e, LINE, 2.8) }
// 頭の輪郭は写真(Wikimedia Commons「Wiki-c-tantyo-head.jpg」CC0)から測った。目が原点で、くちばしは左
let EYE = P(-190, 850), ROT: F = 0.04, HS: F = 1.25
func head() { at(EYE.x, EYE.y, HS, rot: ROT) {
  let up = CGMutablePath(); up.move(to: P(-14, 2)); up.addCurve(to: P(-68, -15), control1: P(-30, -4), control2: P(-50, -9.5)); up.addCurve(to: P(-106, -32), control1: P(-86, -20.5), control2: P(-102, -26)); up.addCurve(to: P(-22, -13), control1: P(-80, -25.5), control2: P(-50, -18)); up.closeSubpath()
  let lo = CGMutablePath(); lo.move(to: P(-14, -11)); lo.addLine(to: P(-22, -13)); lo.addCurve(to: P(-105, -32.3), control1: P(-50, -18), control2: P(-80, -25.5)); lo.addCurve(to: P(-68, -29.5), control1: P(-98, -34.5), control2: P(-84, -33)); lo.addCurve(to: P(-14, -23), control1: P(-50, -26.5), control2: P(-34, -23.5)); lo.closeSubpath()
  fill(lo, 0x928D66)
  fill(up, 0xB3AE84); fill(blob([(-40, -12.6, 0.4), (-48, -14.6, 1.3), (-58, -17.4, 0.3)], n: 24), BLACK, 0.6)
  let top = [P(-19, -1.5), P(-12, 5), P(-1.6, 11.4), P(14, 15), P(29, 11), P(40, 2), P(51, -9)]
  let sk = smooth(top+[P(57, -33), P(53.5, -59), P(50.5, -84), P(48.5, -99), P(36, -104), P(24.5, -99), P(21, -71), P(17, -46), P(7, -35), P(-8, -30), P(-20, -24), P(-22, -12)])
  fill(sk, BLACK)
  // 目の後ろの白。目のすぐ後ろから広がり、うなじで細く消える
  let low = [P(12, -11), P(28, -18), P(40, -23), P(47, -36), P(50.5, -53), P(50, -76), P(51, -97)]
  clip(sk) { let q = CGMutablePath(); q.move(to: P(2, 7.5)); q.addLine(to: P(4, -2)); let v = [P(4, -2)]+low; for i in 0..<v.count-1 { let a = v[max(0, i-1)], c0 = v[i], d = v[i+1], e = v[min(v.count-1, i+2)]; q.addCurve(to: d, control1: P(c0.x+(d.x-a.x)/6, c0.y+(d.y-a.y)/6), control2: P(d.x-(e.x-c0.x)/6, d.y-(e.y-c0.y)/6)) }
    q.addLine(to: P(80, -97)); q.addLine(to: P(80, 30)); q.addLine(to: P(20, 9)); q.closeSubpath(); fill(q, WHITE) }
  // 頭頂の裸出した赤い皮膚。目の真上から後ろだけで、額は黒い
  let cap = smooth([P(-1.5, 9.6), P(5, 14.9), P(14, 17.2), P(24, 14.6), P(33, 9.1), P(39, 0.6), P(31, 3.6), P(22, 6.6), P(10, 8.8)]); fill(cap, 0xCF3A30)
  clip(cap) { for _ in 0..<430 { dot(P(g.f(-2, 40), g.f(0, 19)), g.f(0.35, 0.7), g.f(0, 1) > 0.45 ? 0xE8705F : 0x9E2620, 0.55) } }
  // 目: 丸く、虹彩は暗い褐色。黒と白の境にある
  dot(P(0, 0), 5.7, BLACK); dot(P(0, 0), 5.1, 0x8C8160); dot(P(0, 0), 4.5, 0x5A3320); dot(P(-0.3, 0), 3.1, 0x120E10); dot(P(-1.5, 1.7), 1.05, 0xFFFFFF) } }
func onHead(_ a: F, _ b: F) -> V { (EYE.x+HS*(a*cos(ROT)-b*sin(ROT)), EYE.y+HS*(a*sin(ROT)+b*cos(ROT)), 13.3*HS) }
func crane() {
  for p in [[P(62, 400), P(132, 214), P(170, 14)], [P(10, 395), P(-6, 205), P(-60, 0)]] { leg(p); thigh(p[0], p[1]) }
  // 首から尾までの中心線と太さ
  let v: [V] = [onHead(37, -62), onHead(36.5, -96), (-134, 690, 20), (-140, 624, 27), (-118, 556, 48), (-46, 500, 84), (54, 464, 86), (150, 416, 46), (205, 380, 12)], end = 3.65/F(v.count-1), body = blob(v)
  fill(body, WHITE); clip(body) { fill(strip(v, 0, end, { _ in -1.3 }, { _ in 1.3 }), BLACK)
    // 首の黒の終わりは羽毛でぎざぎざになる
    for i in 0..<30 { let u = F(i)/29*2-1, p = spl(v, end-0.004), n = nrm(v, end), l = g.f(4, 30), o = P(p.0+n.x*p.2*u, p.1+n.y*p.2*u); fill(blob([(o.x, o.y, 3.2), (o.x+n.y*l, o.y-n.x*l, 0.5)], n: 10), BLACK) } }
  at(20, 482, rot: atan2(-48, 96)*0.8) { fold() }; head() }

// 背景らしく全体を薄める
x.scaleBy(x: H*scale/1000, y: H*scale/1000); x.translateBy(x: W*500/H, y: 0); x.setAlpha(0.6); x.beginTransparencyLayer(auxiliaryInfo: nil)
dot(P(106, 690), 203, SUN); fill(hill(238, 14, 1), GOLD, 0.8); at(10, 218, 0.76) { crane() }
x.endTransparencyLayer()
try! NSBitmapImageRep(cgImage: x.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
