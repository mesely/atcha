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

@main
struct AtchaWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "AtchaWidget", provider: AtchaProvider()) { entry in
      AtchaWidgetView(entry: entry)
    }
    .configurationDisplayName("Atcha HS")
    .description("Whose turn today, your week and your days.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
