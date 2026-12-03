import SwiftUI

struct FvSweet:View {
 var v:Int;var skin=0;var special=0
 private var symbol:String {let sets=[["heart.fill","star.fill","leaf.fill","drop.fill","diamond.fill","seal.fill"],["heart.fill","oval.fill","leaf.fill","carrot.fill","diamond.fill","sun.max.fill"],["heart.fill","moon.fill","star.fill","drop.fill","diamond.fill","cloud.fill"],["heart.fill","star.fill","leaf.fill","circle.fill","diamond.fill","seal.fill"]];return sets[min(3,max(0,skin))][max(0,v)%6]}
 private var c:Color {let a:[Color]=[cqPink,cqLilac,Color(red:0.4,green:0.72,blue:0.58),Color(red:0.4,green:0.7,blue:0.95),Color(red:1,green:0.69,blue:0.38),Color(red:0.94,green:0.69,blue:0.3)];let b:[Color]=[cqPink,Color(red:0.82,green:0.44,blue:0.78),Color(red:0.35,green:0.66,blue:0.55),Color(red:0.45,green:0.58,blue:0.91),Color(red:0.96,green:0.63,blue:0.4),cqLilac];return (skin==2 ? b:a)[max(0,v)%6]}
 var body:some View{GeometryReader{g in let s=min(g.size.width,g.size.height);ZStack{Image(systemName:symbol).resizable().scaledToFit().foregroundStyle(LinearGradient(colors:[c.opacity(0.6),c,c.opacity(0.85)],startPoint:.topLeading,endPoint:.bottomTrailing)).shadow(color:c.opacity(0.45),radius:2,y:3);Image(systemName:symbol).resizable().scaledToFit().foregroundStyle(.white.opacity(0.12)).padding(s*0.15).offset(x:-s*0.05,y:-s*0.09);Ellipse().fill(.white.opacity(0.7)).frame(width:s*0.22,height:s*0.1).rotationEffect(.degrees(-35)).offset(x:-s*0.13,y:-s*0.2);if special>0{Image(systemName:special==1 ? "line.3.horizontal":"sparkle").font(.system(size:s*0.45,weight:.black)).foregroundStyle(.white).shadow(color:cqInk.opacity(0.5),radius:1)}}.padding(s*0.08).frame(width:g.size.width,height:g.size.height)}}
}
struct FvBoard:View {
 @EnvironmentObject var j:JqPulse;@Environment(\.dismiss) var dismiss
 @Environment(\.layoutDirection) private var readingDirection
 @Environment(\.accessibilityReduceMotion) private var reduceMotion
 @Environment(\.scenePhase) private var scenePhase
 @State private var playback: CandyTurn?
 @State private var beatIndex = 0
 @State private var beatStart = Date()
 @State var selected:Int?;@State var hint:[Int]=[];@State var burst=false;@State var help=false;@State var retry=false
 var body:some View{GeometryReader{g in ScrollView{if let b=j.board {VStack(spacing:18){HStack{Button{j.remember();j.board=nil;dismiss()}label:{Image(systemName:"xmark").font(.headline).frame(width:44,height:44).background(.white,in:Circle())}.accessibilityLabel(T("Save and close"));Spacer();VStack(spacing:3){Text(T(b.l.id.hasPrefix("d") ? "Daily challenge":b.l.id.hasPrefix("s") ? "Seasonal puzzle":"Jelly journey")).font(.caption.bold()).textCase(.uppercase).tracking(1);Text(b.l.id.hasPrefix("d") ? Nq.z9(String(b.l.id.dropFirst()),"MMM d"):T("Level")+" \(b.l.n)").font(.system(.title2,design:.rounded,weight:.heavy))};Spacer();Button{help=true}label:{Image(systemName:"questionmark").font(.headline).frame(width:44,height:44).background(.white,in:Circle())}.accessibilityLabel(T("How to play"))}
 if b.done && playback == nil {resultHero(b);ending(b)} else if g.size.width>800 {HStack(alignment:.center,spacing:35){grid(b,width:min(510,g.size.width*0.57));VStack(spacing:22){goals(hudBoard(b));tools(b);if playback == nil {ending(b)}}.frame(maxWidth:300)}.frame(maxWidth:900)}else{goals(hudBoard(b));grid(b,width:min(g.size.width-36,490));tools(b);if playback == nil {ending(b)}}
 }.padding(18).frame(maxWidth:950).frame(maxWidth:.infinity)}}.background(cqPaper)}.foregroundStyle(cqInk)
 .task(id: playback?.id) { await playBeats() }
 .onChange(of: j.board?.l.id) { _, _ in playback = nil }
 .onChange(of: scenePhase) { _, phase in if phase == .background { playback = nil } }
 .sheet(isPresented:$help){FvHelp()}.confirmationDialog(T("Start this puzzle again?"),isPresented:$retry,titleVisibility:.visible){Button(T("Start again"),role:.destructive){if let l=j.board?.l{j.board=Bq(l);j.remember();selected=nil;hint=[]}}}.alert(T("Candy Match"),isPresented:Binding(get:{!j.message.isEmpty},set:{value in if !value {let old=j.message;DispatchQueue.main.async {if j.message==old {j.message=""}}}})){Button(T("OK")){}}message:{Text(j.message)}}
 private func resultHero(_ board: Bq) -> some View {
  VStack(spacing: 20) {
   ZStack {
    Circle().fill(.white.opacity(0.14)).frame(width: 170, height: 170)
    Circle().stroke(.white.opacity(0.33), lineWidth: 1).frame(width: 206, height: 206)
    HStack(spacing: -12) {
     ForEach(0..<3) { star in
      FvSweet(v: 1, skin: 0).frame(width: star == 1 ? 105 : 65, height: star == 1 ? 105 : 65)
       .rotationEffect(.degrees(Double(star - 1) * 18))
       .offset(y: star == 1 ? -10 : 10)
       .opacity(star < board.stars ? 1 : 0.35)
     }
    }
   }.accessibilityHidden(true)
   HStack {
    FvStat(value: String(board.score), label: "Score", icon: "sparkles")
    FvStat(value: String(board.stars), label: "stars", icon: "star.fill")
    FvStat(value: String(board.left), label: "Moves", icon: "arrow.left.arrow.right")
   }
  }.padding(20).frame(maxWidth: 580)
   .background(LinearGradient(colors: [Color(red: 0.33, green: 0.14, blue: 0.47),
                                        Color(red: 0.67, green: 0.31, blue: 0.57)],
                              startPoint: .topLeading, endPoint: .bottomTrailing),
               in: RoundedRectangle(cornerRadius: 32))
 }
 private func goals(_ board: Bq) -> some View {
  HStack(spacing: 12) {
   VStack(spacing: 7) {
    Text(T("Moves")).font(.caption.bold())
    Text("\(board.left)").accessibilityIdentifier("moves-count")
     .font(.system(size: 33, weight: .heavy, design: .rounded))
     .contentTransition(.numericText(value: Double(board.left)))
   }.frame(width: 70)
   Divider().frame(height: 58)
   VStack(alignment: .leading, spacing: 9) {
    HStack {
     Text(T("Score")).font(.caption.bold())
     Spacer()
     Text("\(board.score) / \(board.l.target)")
      .font(.system(.subheadline, design: .rounded, weight: .bold)).monospacedDigit()
      .contentTransition(.numericText(value: Double(board.score)))
    }
    ProgressView(value: min(1, Double(board.score) / Double(board.l.target))).tint(cqLilac)
    if board.l.fruit > 0 {
     HStack {
      Image(systemName: "heart.fill").foregroundStyle(cqPink)
      Text("\(min(board.fruit, board.l.fruit)) / \(board.l.fruit)")
      Spacer()
      Text(T("Collect hearts")).font(.caption)
     }.font(.subheadline.bold())
    } else {
     Text(T("Match sweets to fill the score bar")).font(.caption)
    }
   }
  }
  .padding(19).background(.white, in: RoundedRectangle(cornerRadius: 23)).frame(maxWidth: 530)
  .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: board.score)
  .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: board.left)
 }
 private func grid(_ b:Bq,width:CGFloat)->some View {
  let safe=width.isFinite ? max(210,width):210
  let cell=(safe-54)/7
  return VStack(spacing:5){ForEach(0..<7,id:\.self){r in HStack(spacing:5){ForEach(0..<7,id:\.self){c in tile(b,i:r*7+c,cell:cell)}}}}
   .overlay {
    if let playback, let beat = currentBeat {
     CandyMotionCanvas(beat: beat, started: beatStart, reduced: reduceMotion,
                       skin: j.p.skin, cell: cell, rtl: readingDirection == .rightToLeft)
      .id(playback.id).clipped().allowsHitTesting(false).accessibilityHidden(true)
    }
   }
   .padding(12).frame(width:safe).background(Color(red:0.95,green:0.82,blue:0.93),in:RoundedRectangle(cornerRadius:25))
   .shadow(color:cqInk.opacity(0.07),radius:12,y:7)
 }
 private func tile(_ b:Bq,i:Int,cell:CGFloat)->some View {
  Button{tap(i)}label:{
   FvSweet(v:b.cells[i].v,skin:j.p.skin,special:b.cells[i].p).frame(width:cell,height:cell)
    .opacity(playback == nil ? 1 : 0)
    .background(.white.opacity(0.8),in:RoundedRectangle(cornerRadius:11))
    .overlay(RoundedRectangle(cornerRadius:11).stroke(selected==i || hint.contains(i) ? cqInk:.clear,lineWidth:2.5))
    .scaleEffect(selected==i && !reduceMotion ? 1.07:1)
    .animation(reduceMotion ? nil : .spring(response:0.22,dampingFraction:0.66),value:selected==i)
  }.buttonStyle(.plain).disabled(b.done || playback != nil)
   .simultaneousGesture(DragGesture(minimumDistance:15).onEnded{v in slide(b,i:i,v:v.translation)})
   .accessibilityIdentifier("tile-\(i)").accessibilityLabel(tileName(b,i))
   .accessibilityHint(T(burst ? "Tap to clear nearby sweets":"Select, then tap a neighboring sweet"))
 }
 private func tileName(_ b:Bq,_ i:Int)->String {
  let sets=[["Pink heart","Lilac star","Green leaf","Blue drop","Orange diamond","Golden flower"],
   ["Pink heart","Lilac fruit","Green leaf","Blue carrot","Orange diamond","Golden sun"],
   ["Pink heart","Lilac moon","Green star","Blue drop","Orange diamond","Lilac cloud"],
   ["Pink heart","Lilac star","Green leaf","Blue circle","Orange diamond","Golden flower"]]
  let name=T(sets[j.p.skin][b.cells[i].v]);let row=T("row")+" \(i/7+1)";let col=T("column")+" \(i%7+1)"
  let extra=b.cells[i].p>0 ? ", "+T(b.cells[i].p==1 ? "Striped sweet":"Burst sweet"):""
  return name+", "+row+", "+col+extra
 }
 private func slide(_ b:Bq,i:Int,v:CGSize) {guard !b.done,playback == nil else{return};let end=abs(v.width)>abs(v.height) ? i+(v.width>0 ? 1:-1)*(readingDirection == .rightToLeft ? -1:1) : i+(v.height>0 ? 7:-7);selected=nil;hint=[];swap(b, i, end)}
 private func tools(_ b:Bq)->some View{VStack(spacing:13){HStack(spacing:12){tool("lightbulb.fill","Hint","∞"){hint=b.hint() ?? [];selected=nil;burst=false};tool("sparkles","Burst","\(j.p.boosters("burst"))"){if j.p.boosters("burst")>0 {burst.toggle();selected=nil;hint=[]}else{j.message=T("Earn more tools by completing levels")}};tool("arrow.triangle.2.circlepath","Mix","\(j.p.boosters("mix"))"){mix(b);selected=nil;hint=[];burst=false}}.disabled(b.done || playback != nil);Text(T(burst ? "Tap a sweet to clear the area around it":"Swap neighbors. Match three or more.")).font(.footnote).multilineTextAlignment(.center);if !b.done{Button(T("Start again")){retry=true}.disabled(playback != nil).font(.footnote.bold()).padding(8)}}.frame(maxWidth:510)}
 private func tool(_ symbol:String,_ title:String,_ count:String,action:@escaping()->Void)->some View{Button(action:action){VStack(spacing:6){HStack(spacing:6){Image(systemName:symbol).font(.title3);Text(count).font(.caption.bold())};Text(T(title)).font(.system(.caption,design:.rounded,weight:.bold))}.frame(maxWidth:.infinity).padding(.vertical,14).background(burst && title=="Burst" ? cqPink.opacity(0.45):.white,in:RoundedRectangle(cornerRadius:19))}.buttonStyle(.plain).accessibilityIdentifier(title.lowercased())}
 @ViewBuilder private func ending(_ b:Bq)->some View{if b.done{VStack(spacing:16){Text(T(b.won ? "Sweetly done!":"A little more practice")).font(.system(.title2,design:.rounded,weight:.heavy));if b.won{HStack(spacing:10){ForEach(1...3,id:\.self){i in Image(systemName:i<=b.stars ? "star.fill":"star").font(.largeTitle).foregroundStyle(cqLilac)}};Text(T("Your best result is saved")).font(.subheadline)}else{Text(T("Try a new approach. You can replay as often as you like.")).font(.subheadline).multilineTextAlignment(.center)};Button{selected=nil;hint=[];burst=false;if b.won,b.l.id.hasPrefix("c"),b.l.n<160{j.open(.level(b.l.n+1))}else{j.board=Bq(b.l);j.remember()}}label:{Text(T(b.won && b.l.id.hasPrefix("c") && b.l.n<160 ? "Next level":"Play again")).font(.headline).frame(maxWidth:.infinity).padding(16).background(cqPink,in:Capsule())}.buttonStyle(.plain).accessibilityIdentifier("continue");Button(T("Back to journey")){j.page=0;j.board=nil;dismiss()}.font(.subheadline.bold())}.padding(22).background(.white,in:RoundedRectangle(cornerRadius:26)).frame(maxWidth:510)}}
 private func tap(_ i:Int){guard let b=j.board,!b.done,playback == nil else{return};hint=[];if burst{areaBurst(b,i);burst=false;selected=nil;return};if let a=selected {if a==i{selected=nil}else if Bq.near(a,i){selected=nil;swap(b,a,i)}else{selected=i}}else{selected=i}}
 private var currentBeat: CandyBeat? {
  guard let playback, playback.beats.indices.contains(beatIndex) else { return nil }
  return playback.beats[beatIndex]
 }

 private func hudBoard(_ final: Bq) -> Bq {
  guard let playback else { return final }
  var shown = playback.before
  shown.left = final.left
  for beat in playback.beats.prefix(beatIndex + 1) {
   if case let .clear(cascade) = beat {
    shown.score += cascade.points
    shown.fruit = cascade.heartsAfter
   }
  }
  return shown
 }

 private func swap(_ board: Bq, _ first: Int, _ second: Int) {
  guard board.cells.indices.contains(second), Bq.near(first, second) else { return }
  var waves: [CandyCascade] = []
  let accepted = j.move(first, second) { waves.append($0) }
  animate(board, opening: [.swap(board.cells, first, second, accepted)], waves: waves)
  if !accepted && UIAccessibility.isVoiceOverRunning {
   UIAccessibility.post(notification: .announcement, argument: T("Match three to make a move"))
  }
 }

 private func areaBurst(_ board: Bq, _ position: Int) {
  var waves: [CandyCascade] = []
  if j.boost(position, onCascade: { waves.append($0) }) {
   animate(board, opening: [], waves: waves)
  }
 }

 private func mix(_ board: Bq) {
  if j.shuffle(), let final = j.board {
   animate(board, opening: [.replace(board.cells, final.cells)], waves: [])
  }
 }

 private func animate(_ board: Bq, opening: [CandyBeat], waves: [CandyCascade]) {
  var beats = opening
  for wave in waves { beats += [.clear(wave), .fall(wave)] }
  if let last = waves.last, let final = j.board, last.landedBoard != final.cells {
   beats.append(.replace(last.landedBoard, final.cells))
  }
  guard !beats.isEmpty else { return }
  beatIndex = 0
  beatStart = Date()
  playback = CandyTurn(before: board, beats: beats)
 }

 @MainActor private func playBeats() async {
  guard let turn = playback else { return }
  for (index, beat) in turn.beats.enumerated() {
   guard !Task.isCancelled, playback?.id == turn.id else { return }
   beatStart = Date()
   beatIndex = index
   do { try await Task.sleep(for: .seconds(beat.duration(reduced: reduceMotion))) }
   catch { return }
  }
  if playback?.id == turn.id { playback = nil }
 }

}

private struct CandyTurn: Identifiable {
 let id = UUID()
 let before: Bq
 let beats: [CandyBeat]
}

private enum CandyBeat {
 case swap([Vq], Int, Int, Bool)
 case clear(CandyCascade)
 case fall(CandyCascade)
 case replace([Vq], [Vq])

 func duration(reduced: Bool) -> Double {
  if reduced { return 0.14 }
  switch self {
  case .swap(_, _, _, let accepted): return accepted ? 0.22 : 0.38
  case .clear: return 0.32
  case .fall(let wave):
   let distance = wave.sourceRows.enumerated().map { $0.offset / 7 - $0.element }.max() ?? 1
   return 0.32 + 0.045 * Double(distance)
  case .replace: return 0.58
  }
 }
}

private struct CandyMotionCanvas: View {
 let beat: CandyBeat
 let started: Date
 let reduced: Bool
 let skin: Int
 let cell: CGFloat
 let rtl: Bool

 private var pitch: CGFloat { cell + 5 }

 var body: some View {
  TimelineView(.animation) { tick in
   let t = min(1, max(0, tick.date.timeIntervalSince(started) / beat.duration(reduced: reduced)))
   Canvas { context, _ in
    switch beat {
    case let .swap(board, first, second, accepted):
     let travel = accepted ? smooth(t) : pow(sin(.pi * t), 2)
     for index in board.indices where index != first && index != second {
      draw(board[index], at: center(index), in: context)
     }
     for (from, to) in [(second, first), (first, second)] {
      let a = center(from), b = center(to)
      let position = CGPoint(x: a.x + (b.x - a.x) * travel, y: a.y + (b.y - a.y) * travel)
      draw(board[from], at: reduced ? a : position,
           scale: reduced ? 1 : 1 + 0.12 * sin(.pi * travel),
           opacity: reduced ? 1 - 0.38 * sin(.pi * t) : 1, in: context)
     }
    case let .clear(wave):
     for index in wave.matchedBoard.indices {
      let sweet = wave.matchedBoard[index], point = center(index)
      if wave.removed.contains(index) {
       let size = t < 0.3 ? 1 + 0.23 * sin(.pi * t / 0.6) : 1.23 * (1 - smooth((t - 0.3) / 0.7))
       draw(sweet, at: point, scale: reduced ? 1 : size, opacity: 1 - t * t, in: context)
       if !reduced {
        sparks(at: point, kind: sweet.v, index: index, t: t, in: context)
        if sweet.p > 0 { specialFlash(at: point, kind: sweet.p, t: t, in: context) }
       }
      } else { draw(sweet, at: point, in: context) }
     }
     if !reduced { points(wave, t: t, in: context) }
    case let .fall(wave):
     for destination in wave.landedBoard.indices {
      var point = center(destination)
      let distance = CGFloat(destination / 7 - wave.sourceRows[destination])
      if distance > 0 && !reduced {
       let delay = Double(destination % 7) * 0.012
       let progress = min(1, max(0, (t - delay) / (1 - delay)))
       let descent = min(1, progress / 0.79)
       let bounce = max(0, (progress - 0.79) / 0.21)
       point.y -= distance * pitch * (1 - descent * descent)
       point.y -= cell * 0.12 * sin(.pi * bounce)
      }
      draw(wave.landedBoard[destination], at: point,
           opacity: reduced && distance > 0 ? smooth(t) : 1, in: context)
     }
    case let .replace(before, after):
     for index in before.indices {
      let delay = reduced ? 0 : Double(index / 7 + index % 7) * 0.022
      let progress = smooth(min(1, max(0, (t - delay) / (1 - delay))))
      let old = progress < 0.5
      let size = abs(cos(.pi * progress))
      draw(old ? before[index] : after[index], at: center(index),
           scale: reduced ? 1 : 0.6 + 0.4 * size, opacity: size, in: context)
     }
    }
   } symbols: {
    ForEach(0..<18, id: \.self) { token in
     FvSweet(v: token % 6, skin: skin, special: token / 6)
      .frame(width: cell, height: cell).tag(token)
    }
   }
  }
 }

 private func smooth(_ t: Double) -> Double { t * t * (3 - 2 * t) }

 private func center(_ index: Int) -> CGPoint {
  let column = rtl ? 6 - index % 7 : index % 7
  return CGPoint(x: cell / 2 + CGFloat(column) * pitch, y: cell / 2 + CGFloat(index / 7) * pitch)
 }

 private func draw(_ sweet: Vq, at point: CGPoint, scale: CGFloat = 1, opacity: Double = 1,
                   in context: GraphicsContext) {
  guard let symbol = context.resolveSymbol(id: sweet.p * 6 + sweet.v) else { return }
  var layer = context
  layer.opacity = opacity
  layer.translateBy(x: point.x, y: point.y)
  layer.scaleBy(x: scale, y: scale)
  layer.draw(symbol, at: .zero)
 }

 private static let colors: [Color] = [cqPink, cqLilac, .mint, .cyan, .orange, .yellow]

 private func sparks(at point: CGPoint, kind: Int, index: Int, t: Double, in context: GraphicsContext) {
  let travel = 1 - pow(1 - t, 2)
  var layer = context
  layer.opacity = sin(.pi * t)
  let color = Self.colors[kind]
  for ray in 0..<6 {
   let angle = Double(ray) * .pi / 3 + Double(index % 5) * 0.32
   let radius = cell * (0.14 + 0.66 * travel)
   let dot = cell * (0.08 - t * 0.05)
   let x = point.x + cos(angle) * radius, y = point.y + sin(angle) * radius
   let rect = CGRect(x: x - dot, y: y - dot, width: dot * 2, height: dot * 2)
   layer.fill(Path(ellipseIn: rect), with: .color(ray.isMultiple(of: 2) ? .white : color))
  }
 }

 private func specialFlash(at point: CGPoint, kind: Int, t: Double, in context: GraphicsContext) {
  var layer = context
  layer.opacity = sin(.pi * t) * 0.78
  let radius = cell * (0.2 + 1.35 * t)
  if kind == 1 {
   let extent = pitch * 7 * smooth(t)
   let beam = CGRect(x: point.x - extent, y: point.y - 2, width: extent * 2, height: 4)
   layer.fill(Path(roundedRect: beam, cornerRadius: 2), with: .color(.white))
  } else {
   let circle = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
   layer.stroke(Path(ellipseIn: circle), with: .color(.white), lineWidth: 3)
  }
 }

 private func points(_ wave: CandyCascade, t: Double, in context: GraphicsContext) {
  guard !wave.removed.isEmpty else { return }
  let centers = wave.removed.map(center)
  let count = CGFloat(centers.count)
  let x = centers.map(\.x).reduce(0, +) / count, y = centers.map(\.y).reduce(0, +) / count
  let label = Text("+\(wave.points)").font(.system(size: cell * 0.42, weight: .black, design: .rounded))
  var layer = context
  layer.opacity = min(1, t * 5) * min(1, (1 - t) * 6)
  let point = CGPoint(x: x, y: max(cell * 0.25, y - t * cell * 0.55))
  layer.draw(label.foregroundStyle(cqInk), at: CGPoint(x: point.x, y: point.y + 1.5))
  layer.draw(label.foregroundStyle(.white), at: point)
 }
}
