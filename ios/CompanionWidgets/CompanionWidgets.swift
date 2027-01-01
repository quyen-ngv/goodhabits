import SwiftUI
import WidgetKit

// The companion outside the app: on the Home Screen, on the Lock Screen and,
// while an app is open "anyway", in the Dynamic Island. Everything it says
// was written by the app in the user's language; nothing here asks for
// attention or counts anything down except the pass the user started.

@main
struct CompanionWidgets: WidgetBundle {
  var body: some Widget {
    CompanionWidget()
    PassLiveActivity()
    DayLiveActivity()
    FocusLiveActivity()
    SpendWidget()
    if #available(iOS 17.0, *) {
      QuickWidget()
    }
    if #available(iOS 18.0, *) {
      ExpenseControl()
      TodoControl()
      VoiceControl()
    }
  }
}

// MARK: Timeline

struct CompanionEntry: TimelineEntry {
  let date: Date
  let snapshot: SurfaceSnapshot
  let image: UIImage?
}

struct CompanionProvider: TimelineProvider {
  func placeholder(in context: Context) -> CompanionEntry {
    CompanionEntry(date: Date(), snapshot: .blank, image: nil)
  }

  func getSnapshot(in context: Context, completion: @escaping (CompanionEntry) -> Void) {
    completion(entry(at: Date(), content: SurfaceStore.load()))
  }

  /// One entry now and one at each time the sky changes in the next day.
  /// Midnight is one of them: from then on the entry shows the next day's
  /// start, so the widget is right even if the app is not opened.
  func getTimeline(in context: Context, completion: @escaping (Timeline<CompanionEntry>) -> Void) {
    let content = SurfaceStore.load()
    let now = Date()
    var dates = [now]
    let calendar = Calendar.current
    for hour in SkyPhase.changeHours {
      if let next = calendar.nextDate(
        after: now,
        matching: DateComponents(hour: hour, minute: 0, second: 0),
        matchingPolicy: .nextTime
      ) {
        dates.append(next)
      }
    }
    dates.sort()
    completion(
      Timeline(entries: dates.map { entry(at: $0, content: content) }, policy: .atEnd)
    )
  }

  private func entry(at date: Date, content: SurfaceContent?) -> CompanionEntry {
    let snapshot = content?.snapshot(at: date) ?? .blank
    return CompanionEntry(
      date: date,
      snapshot: snapshot,
      image: SurfaceStore.image(next: snapshot.isNext)
    )
  }
}

// MARK: Widget

struct CompanionWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "CompanionWidget", provider: CompanionProvider()) { entry in
      CompanionWidgetView(entry: entry)
    }
    .configurationDisplayName("Socius")
    .description("Today, with your companion.")
    .supportedFamilies([
      .systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryCircular,
    ])
    .contentMarginsDisabled()
  }
}

struct CompanionWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: CompanionEntry

  var body: some View {
    switch family {
    case .systemMedium:
      MediumView(entry: entry).widgetBackground(Scenery(date: entry.date))
    case .systemLarge:
      LargeView(entry: entry).widgetBackground(Scenery(date: entry.date))
    case .accessoryRectangular:
      RectangularView(snapshot: entry.snapshot).widgetBackground(Color.clear)
    case .accessoryCircular:
      CircularView(snapshot: entry.snapshot).widgetBackground(Color.clear)
    default:
      SmallView(entry: entry).widgetBackground(Scenery(date: entry.date))
    }
  }
}

extension View {
  /// From iOS 17 a widget must name its background this way; before that
  /// it is an ordinary background.
  @ViewBuilder
  func widgetBackground<Background: View>(_ background: Background) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(for: .widget) { background }
    } else {
      self.background(background)
    }
  }
}

// MARK: The sky

/// The time of day, as the sky shows it. The same idea as the scene behind
/// the companion in the app.
enum SkyPhase {
  case day, dusk, night

  /// Hours at which the picture changes, midnight included for the new day.
  static let changeHours = [0, 5, 6, 11, 17, 20, 21]

  init(_ date: Date) {
    switch Calendar.current.component(.hour, from: date) {
    case 6..<17: self = .day
    case 17..<20: self = .dusk
    default: self = .night
    }
  }

  var sky: [Color] {
    switch self {
    case .day: return [Color(red: 0.22, green: 0.66, blue: 0.96), Color(red: 0.62, green: 0.86, blue: 0.99)]
    case .dusk: return [Color(red: 0.43, green: 0.33, blue: 0.72), Color(red: 0.98, green: 0.62, blue: 0.45)]
    case .night: return [Color(red: 0.06, green: 0.09, blue: 0.22), Color(red: 0.16, green: 0.22, blue: 0.45)]
    }
  }

  var hill: Color {
    switch self {
    case .day: return Color(red: 0.19, green: 0.76, blue: 0.42)
    case .dusk: return Color(red: 0.16, green: 0.52, blue: 0.40)
    case .night: return Color(red: 0.08, green: 0.30, blue: 0.28)
    }
  }

  /// The sun, or the moon at night.
  var orb: Color {
    switch self {
    case .day: return Color(red: 1.0, green: 0.89, blue: 0.40)
    case .dusk: return Color(red: 1.0, green: 0.78, blue: 0.52)
    case .night: return Color(red: 0.93, green: 0.94, blue: 1.0)
    }
  }
}

/// The scenery of the app's home screen for this part of the day, as the
/// app last drew it; the plain sky until the app has been opened once.
struct Scenery: View {
  let date: Date

  var body: some View {
    if let scene = SurfaceStore.scene(at: date) {
      Image(uiImage: scene)
        .resizable()
        .aspectRatio(contentMode: .fill)
    } else {
      Sky(date: date)
    }
  }
}

struct Sky: View {
  let date: Date

  var body: some View {
    let phase = SkyPhase(date)
    GeometryReader { geometry in
      let size = geometry.size
      ZStack {
        LinearGradient(colors: phase.sky, startPoint: .top, endPoint: .bottom)
        Circle()
          .fill(phase.orb)
          .frame(width: 24, height: 24)
          .position(x: size.width - 26, y: phase == .dusk ? size.height * 0.42 : 26)
        if phase == .night {
          ForEach(0..<5, id: \.self) { index in
            Circle()
              .fill(Color.white.opacity(0.75))
              .frame(width: 2.5, height: 2.5)
              .position(
                x: size.width * [0.16, 0.38, 0.55, 0.70, 0.30][index],
                y: size.height * [0.14, 0.26, 0.10, 0.30, 0.42][index]
              )
          }
        }
        // A hill for the companion to stand on.
        Ellipse()
          .fill(phase.hill)
          .frame(width: size.width * 1.6, height: size.height * 0.74)
          .position(x: size.width * 0.38, y: size.height * 1.06)
      }
    }
  }
}

// MARK: Pieces

struct CompanionPicture: View {
  let image: UIImage?
  let size: CGFloat

  var body: some View {
    if let image {
      Image(uiImage: image)
        .resizable()
        .interpolation(.high)
        .scaledToFit()
        .frame(width: size, height: size)
    } else {
      Image(systemName: "leaf.fill")
        .font(.system(size: size * 0.5))
        .foregroundStyle(.white)
        .frame(width: size, height: size)
    }
  }
}

/// What the companion has to say, on a card like a note it holds up.
struct NoteCard: View {
  let text: String
  var lines = 2

  var body: some View {
    Text(text)
      .font(.system(.caption, design: .rounded).weight(.semibold))
      .foregroundStyle(Color(red: 0.06, green: 0.09, blue: 0.16))
      .lineLimit(lines)
      .multilineTextAlignment(.leading)
      .padding(.horizontal, 9)
      .padding(.vertical, 6)
      .background(
        RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Color.white.opacity(0.94))
      )
  }
}

private let softShadow = Color.black.opacity(0.28)

// MARK: Home Screen

struct SmallView: View {
  let entry: CompanionEntry

  var body: some View {
    let snapshot = entry.snapshot
    ZStack(alignment: .bottomLeading) {
      VStack(alignment: .leading, spacing: 7) {
        Text(snapshot.title)
          .font(.system(.subheadline, design: .rounded).weight(.heavy))
          .foregroundStyle(.white)
          .shadow(color: softShadow, radius: 3, y: 1)
          .lineLimit(2)
          .minimumScaleFactor(0.8)
        if let first = snapshot.lines.first {
          NoteCard(text: first)
        } else if !snapshot.emptyText.isEmpty {
          NoteCard(text: snapshot.emptyText)
        }
        Spacer(minLength: 0)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
      .padding(14)

      CompanionPicture(image: entry.image, size: 58)
        .padding(.leading, 12)
        .padding(.bottom, 9)

      if snapshot.lines.count > 1 {
        Text("+\(snapshot.lines.count - 1)")
          .font(.system(.caption, design: .rounded).weight(.bold))
          .foregroundStyle(.white)
          .padding(.horizontal, 8)
          .padding(.vertical, 3)
          .background(Capsule().fill(Color.black.opacity(0.22)))
          .frame(maxWidth: .infinity, alignment: .trailing)
          .padding(.trailing, 12)
          .padding(.bottom, 12)
      }
    }
  }
}

struct MediumView: View {
  let entry: CompanionEntry

  var body: some View {
    let snapshot = entry.snapshot
    HStack(alignment: .bottom, spacing: 6) {
      CompanionPicture(image: entry.image, size: 92)
        .padding(.leading, 12)
        .padding(.bottom, 10)

      VStack(alignment: .leading, spacing: 5) {
        Text(snapshot.title)
          .font(.system(.headline, design: .rounded).weight(.heavy))
          .foregroundStyle(.white)
          .shadow(color: softShadow, radius: 3, y: 1)
          .lineLimit(1)
          .minimumScaleFactor(0.8)
        if snapshot.lines.isEmpty {
          if !snapshot.emptyText.isEmpty { NoteCard(text: snapshot.emptyText, lines: 3) }
        } else {
          ForEach(Array(snapshot.lines.prefix(3).enumerated()), id: \.offset) { _, line in
            NoteCard(text: line, lines: 1)
          }
        }
        Spacer(minLength: 0)
        if !snapshot.footer.isEmpty {
          Text(snapshot.footer)
            .font(.system(.caption2, design: .rounded).weight(.semibold))
            .foregroundStyle(.white.opacity(0.92))
            .shadow(color: softShadow, radius: 2, y: 1)
            .lineLimit(1)
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
      .padding(.vertical, 13)
      .padding(.trailing, 14)
    }
  }
}

// MARK: Lock Screen

struct RectangularView: View {
  let snapshot: SurfaceSnapshot

  var body: some View {
    VStack(alignment: .leading, spacing: 1) {
      Label(snapshot.title, systemImage: "leaf.fill")
        .font(.system(.headline, design: .rounded))
        .lineLimit(1)
        .widgetAccentable()
      if snapshot.lines.isEmpty {
        Text(snapshot.emptyText).font(.caption).lineLimit(2)
      } else {
        ForEach(Array(snapshot.lines.prefix(2).enumerated()), id: \.offset) { _, line in
          Text(line).font(.caption).lineLimit(1)
        }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

struct CircularView: View {
  let snapshot: SurfaceSnapshot

  var body: some View {
    ZStack {
      AccessoryWidgetBackground()
      if snapshot.lines.isEmpty {
        Image(systemName: "checkmark")
          .font(.system(.title2, design: .rounded).weight(.bold))
          .widgetAccentable()
      } else {
        VStack(spacing: -1) {
          Image(systemName: "leaf.fill").font(.caption2).widgetAccentable()
          Text("\(snapshot.lines.count)")
            .font(.system(.title2, design: .rounded).weight(.bold))
        }
      }
    }
  }
}
