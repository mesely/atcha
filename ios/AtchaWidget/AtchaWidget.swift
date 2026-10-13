// Atcha HS home screen widget for iPhone (WidgetKit).
//
// Reads the same closed snapshot the Android widget reads (written by the
// app through home_widget into the shared App Group): whose turn it is for
// today's three, days together and this week's counts. Never question or
// answer text: a sealed envelope, not content.
//
// Not part of the Personal Team (free account) build: App Groups need a paid
// Apple Developer account. Enable it with tool/ios/enable_paid_account.md.
import SwiftUI
import UIKit
import WidgetKit

let atchaAppGroup = "group.app.atcha.atcha"

struct AtchaSnapshot {
  var active = false
  var partner = ""
  var states = ["open", "open", "open"]
  var answers = 0
  var games = 0
  var same = 0
  var different = 0
  var days = 0
  var focusDays = false
  var weekFresh = false

  static func load() -> AtchaSnapshot {
    var s = AtchaSnapshot()
    guard
      let raw = UserDefaults(suiteName: atchaAppGroup)?.string(forKey: "snapshot"),
      let data = raw.data(using: .utf8),
      let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    else { return s }
    let couple = json["couple_id"] as? String ?? ""
    s.active = !couple.isEmpty && couple != "null"
    if json["show_names"] as? Bool ?? true { s.partner = json["partner_name"] as? String ?? "" }
    if let st = json["states"] as? [String], st.count == 3 { s.states = st }
    s.days = json["days"] as? Int ?? 0
    s.focusDays = (json["focus"] as? String) == "days"
    if let week = json["week"] as? [String: Any] {
      let end = ISO8601DateFormatter().date(from: week["end_at"] as? String ?? "")
      s.weekFresh = (end ?? .distantPast) > Date()
      if s.weekFresh {
        s.answers = week["answers"] as? Int ?? 0
        s.games = week["games"] as? Int ?? 0
        s.same = week["same"] as? Int ?? 0
        s.different = week["different"] as? Int ?? 0
      }
    }
    return s
  }
}

struct AtchaEntry: TimelineEntry {
  let date: Date
  let snapshot: AtchaSnapshot
}

struct AtchaProvider: TimelineProvider {
  func placeholder(in context: Context) -> AtchaEntry {
    AtchaEntry(date: Date(), snapshot: AtchaSnapshot())
  }

  func getSnapshot(in context: Context, completion: @escaping (AtchaEntry) -> Void) {
    completion(AtchaEntry(date: Date(), snapshot: .load()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<AtchaEntry>) -> Void) {
    // The app reloads the widget when something changes; this is a fallback.
    let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
    completion(Timeline(entries: [AtchaEntry(date: Date(), snapshot: .load())], policy: .after(next)))
  }
}

private let wine = Color(red: 0.25, green: 0.06, blue: 0.14)
private let rose = Color(red: 0.92, green: 0.65, blue: 0.72)
private let ink = Color(red: 0.97, green: 0.91, blue: 0.89)

/// The widget's words, written by the app in the language chosen there
/// (`labels`, see widget_snapshot.dart); English until the app writes them.
struct AtchaLabels {
  private let map: [String: String]
  static let fallback: [String: String] = [
    "question": "Question", "quiz": "Quiz", "game": "Game",
    "both": "Both answered", "mine": "You answered", "partner": "Your turn", "open": "Waiting for you",
    "week": "This week · answers: {a} · rounds: {g}\nsame: {s} · different: {d}",
  ]

  static func load() -> AtchaLabels {
    guard
      let raw = UserDefaults(suiteName: atchaAppGroup)?.string(forKey: "labels"),
      let data = raw.data(using: .utf8),
      let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: String]
    else { return AtchaLabels(map: [:]) }
    return AtchaLabels(map: json)
  }

  subscript(_ key: String) -> String {
    let value = map[key] ?? ""
    return value.isEmpty ? (AtchaLabels.fallback[key] ?? "") : value
  }
}

struct AtchaWidgetView: View {
  @Environment(\.widgetFamily) var family
  let entry: AtchaEntry

  var body: some View {
    let s = entry.snapshot
    let l = AtchaLabels.load()
    let labels = [l["quiz"], l["game"], l["question"]]
    // Bugün order: quiz, game, question (the snapshot keeps question first).
    let order = [1, 2, 0]
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        Image(systemName: "envelope.fill").foregroundColor(rose)
        Text(s.active && !s.partner.isEmpty ? s.partner : "Atcha HS")
          .font(.headline).foregroundColor(ink).lineLimit(1)
      }
      ForEach(0..<3, id: \.self) { i in
        let st = s.active ? s.states[order[i]] : "open"
        HStack(spacing: 6) {
          Text(st == "both" ? "●●" : st == "mine" ? "●○" : st == "partner" ? "○●" : "○○")
            .font(.caption).foregroundColor(rose)
          Text(family == .systemSmall ? labels[i] : "\(labels[i]) · \(l[st])")
            .font(.caption).foregroundColor(ink).lineLimit(1)
        }
      }
      if family != .systemSmall {
        Spacer(minLength: 2)
        if s.active && s.focusDays && !l["days"].isEmpty {
          Text(l["days"]).font(.subheadline).foregroundColor(ink)
        } else if s.active {
          Text(l["week"].replacingOccurrences(of: "{a}", with: "\(s.answers)")
                 .replacingOccurrences(of: "{g}", with: "\(s.games)")
                 .replacingOccurrences(of: "{s}", with: "\(s.same)")
                 .replacingOccurrences(of: "{d}", with: "\(s.different)"))
            .font(.caption2).foregroundColor(ink.opacity(0.85)).lineLimit(2)
        }
      }
    }
    .padding(12)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .widgetURL(URL(string: "atcha://widget?target_type=today"))
    .containerBackground(wine, for: .widget)
  }
}

// MARK: - Faces drawn by the app

/// The app draws each widget's face with its own components and saves it in
/// the App Group (lib/features/home_widget/widget_faces.dart); the path is
/// stored under the face's key. Same keys as Android.
func atchaFace(_ key: String) -> UIImage? {
  guard let path = UserDefaults(suiteName: atchaAppGroup)?.string(forKey: key) else { return nil }
  return UIImage(contentsOfFile: path)
}

private func atchaInt(_ key: String) -> Int {
  UserDefaults(suiteName: atchaAppGroup)?.integer(forKey: key) ?? 0
}

/// Which of `count` pictures shows at `date`: they turn every `minutes` in
/// an order shuffled per day, never repeating before all have shown.
func atchaTurn(count: Int, minutes: Int, at date: Date) -> Int {
  guard count > 0 else { return -1 }
  let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
  var seed = UInt64(day) &* 6364136223846793005 &+ 1442695040888963407
  var order = Array(0..<count)
  for i in stride(from: count - 1, to: 0, by: -1) {
    seed = seed &* 6364136223846793005 &+ 1442695040888963407
    order.swapAt(i, Int((seed >> 33) % UInt64(i + 1)))
  }
  let slot = Int(date.timeIntervalSince1970) / (minutes * 60)
  return order[((slot % count) + count) % count]
}

private var atchaWorld: Color {
  AtchaSnapshot.theme == "sun" ? Color(red: 1, green: 0.973, blue: 0.922) : wine
}

extension AtchaSnapshot {
  static var theme: String {
    guard
      let raw = UserDefaults(suiteName: atchaAppGroup)?.string(forKey: "snapshot"),
      let data = raw.data(using: .utf8),
      let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    else { return "red" }
    return json["theme"] as? String ?? "red"
  }
}

struct FaceEntry: TimelineEntry {
  let date: Date
  let turn: Int
  let snapshot: AtchaSnapshot
}

/// A timeline that turns through `countKey` pictures every `minutes`.
struct TurningProvider: TimelineProvider {
  let countKey: String
  let minutes: Int
  let entries: Int

  func placeholder(in context: Context) -> FaceEntry {
    FaceEntry(date: Date(), turn: 0, snapshot: AtchaSnapshot())
  }

  func getSnapshot(in context: Context, completion: @escaping (FaceEntry) -> Void) {
    let now = Date()
    completion(FaceEntry(date: now, turn: atchaTurn(count: atchaInt(countKey), minutes: minutes, at: now),
                         snapshot: .load()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<FaceEntry>) -> Void) {
    let now = Date()
    let count = atchaInt(countKey)
    let snapshot = AtchaSnapshot.load()
    let list = (0..<max(entries, 1)).map { i -> FaceEntry in
      let at = now.addingTimeInterval(Double(i * minutes * 60))
      return FaceEntry(date: at, turn: atchaTurn(count: count, minutes: minutes, at: at), snapshot: snapshot)
    }
    completion(Timeline(entries: list, policy: .atEnd))
  }
}

/// A drawn face filling the widget, or the text layout before the first one.
struct FaceView<Fallback: View>: View {
  let image: UIImage?
  let url: String
  @ViewBuilder let fallback: () -> Fallback

  var body: some View {
    Group {
      if let image {
        Image(uiImage: image).resizable().scaledToFit()
      } else {
        fallback()
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .widgetURL(URL(string: url))
    .containerBackground(atchaWorld, for: .widget)
  }
}

struct AtchaTodayWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "AtchaTodayWidget",
                        provider: TurningProvider(countKey: "today_count", minutes: 20, entries: 18)) { entry in
      FaceView(image: entry.snapshot.active && entry.turn >= 0 ? atchaFace("today_\(entry.turn)") : nil,
               url: "atcha://widget?target_type=today") {
        AtchaWidgetView(entry: AtchaEntry(date: entry.date, snapshot: entry.snapshot))
      }
    }
    .configurationDisplayName("Atcha HS")
    .description("Today's question, quiz and game.")
    .supportedFamilies([.systemMedium])
    .contentMarginsDisabled()
  }
}

struct AtchaWeekWidgetView: View {
  @Environment(\.widgetFamily) var family
  let entry: FaceEntry

  var body: some View {
    let key: String = switch family {
      case .systemSmall: "week_square"
      case .systemMedium: "week_strip"
      default: "week_face"
    }
    FaceView(image: entry.snapshot.active ? atchaFace(key) ?? atchaFace("week_face") : nil,
             url: "atcha://widget?target_type=weekly_report") {
      AtchaWidgetView(entry: AtchaEntry(date: entry.date, snapshot: entry.snapshot))
    }
  }
}

struct AtchaWeekWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "AtchaWeekWidget",
                        provider: TurningProvider(countKey: "week", minutes: 30, entries: 1)) { entry in
      AtchaWeekWidgetView(entry: entry)
    }
    .configurationDisplayName("Atcha HS")
    .description("Your week and your days together.")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    .contentMarginsDisabled()
  }
}

struct AtchaMemoryWidgetView: View {
  @Environment(\.widgetFamily) var family
  let entry: FaceEntry

  var body: some View {
    let wide = family != .systemSmall
    let id = UserDefaults(suiteName: atchaAppGroup)?.string(forKey: "memory_id_\(entry.turn)") ?? ""
    FaceView(image: entry.snapshot.active && entry.turn >= 0
               ? atchaFace(wide ? "memory_wide_\(entry.turn)" : "memory_sq_\(entry.turn)") : nil,
             url: "atcha://widget?target_type=memory&target_id=\(id)") {
      Image(systemName: "photo.on.rectangle").font(.largeTitle).foregroundColor(rose)
    }
  }
}

struct AtchaMemoryWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "AtchaMemoryWidget",
                        provider: TurningProvider(countKey: "memory_count", minutes: 5, entries: 24)) { entry in
      AtchaMemoryWidgetView(entry: entry)
    }
    .configurationDisplayName("Atcha HS")
    .description("Photos from your memories.")
    .supportedFamilies([.systemSmall, .systemMedium])
    .contentMarginsDisabled()
  }
}

@main
struct AtchaWidgets: WidgetBundle {
  var body: some Widget {
    AtchaTodayWidget()
    AtchaWeekWidget()
    AtchaMemoryWidget()
  }
}
