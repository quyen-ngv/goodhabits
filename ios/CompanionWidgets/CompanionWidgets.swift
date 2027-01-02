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
    if #available(iOS 18.0, *) {
      ExpenseControl()
      TodoControl()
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
    .description(SurfaceStore.label("social", "Social media today"))
    .supportedFamilies([
      .systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular,
    ])
    .contentMarginsDisabled()
  }
}

struct CompanionWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: CompanionEntry

  var body: some View {
    let numbers = GuardNumbers(at: entry.date)
    switch family {
    case .systemMedium:
      MediumView(numbers: numbers, image: entry.image)
        .widgetBackground(DimmedScenery(date: entry.date))
    case .accessoryRectangular:
      RectangularView(numbers: numbers).widgetBackground(Color.clear)
    case .accessoryCircular:
      CircularView(numbers: numbers).widgetBackground(Color.clear)
    default:
      SmallView(numbers: numbers, image: entry.image)
        .widgetBackground(DimmedScenery(date: entry.date))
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

extension UIImage {
  /// This picture with no more pixels than [points] need on any screen. The
  /// system may not start a Live Activity whose pictures are larger than
  /// the place they are shown in.
  func fitting(_ points: CGFloat) -> UIImage {
    let pixels = CGSize(width: size.width * scale, height: size.height * scale)
    let longest = max(pixels.width, pixels.height)
    let most = points * 3
    guard most >= 1, longest > most else { return self }
    let fitted = CGSize(
      width: max(1, (pixels.width * most / longest).rounded()),
      height: max(1, (pixels.height * most / longest).rounded()))
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: fitted, format: format).image { _ in
      draw(in: CGRect(origin: .zero, size: fitted))
    }
  }
}

struct CompanionPicture: View {
  let image: UIImage?
  let size: CGFloat

  var body: some View {
    if let image {
      Image(uiImage: image.fitting(size))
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

// MARK: The numbers

/// What the widget is about, the same as on Android: what the pause won
/// back today and, above it, the time on social media. iOS tells that time
/// only in steps of a few minutes, and not before Screen Time was allowed;
/// until then the time saved stands in its place.
struct GuardNumbers {
  /// Nil while the system has never told any.
  var spentMinutes: Int?
  var savedMinutes = 0
  var waitedMinutes = 0
  var walks = 0
  var opens = 0
  var openItems = 0
  var spent = ""

  init(at date: Date) {
    spentMinutes = SurfaceStore.usedMinutes(on: date)
    guard let content = SurfaceStore.load() else { return }
    let snapshot = content.snapshot(at: date)
    if snapshot.isNext {
      // A new day starts from nothing, with every habit open again.
      openItems = content.habits.count
      return
    }
    let numbers = content.guardNumbers ?? [:]
    savedMinutes = numbers["savedMinutes"] ?? 0
    // Any wait at all shows as a minute at least.
    waitedMinutes = ((numbers["waitedSeconds"] ?? 0) + 59) / 60
    walks = numbers["walks"] ?? 0
    opens = numbers["opens"] ?? 0
    // Less what was ticked off outside the app since it last published.
    openItems = max(0, (numbers["openItems"] ?? 0) - (snapshot.done - (content.done ?? 0)))
    spent = content.spendToday ?? ""
  }

  /// An estimate, and marked as one.
  var saved: String {
    savedMinutes > 0 ? "≈" + Self.span(savedMinutes) : Self.span(0)
  }

  var waited: String { Self.span(waitedMinutes) }

  /// The big number and its word: the time on social media where it is
  /// known, as on Android.
  var headline: (value: String, label: String) {
    guard let spentMinutes else { return (saved, SurfaceStore.label("saved", "saved")) }
    return (
      spentMinutes > 0 ? "≈" + Self.span(spentMinutes) : Self.span(0),
      SurfaceStore.label("spent", "spent")
    )
  }

  /// The one small line about everything else.
  var minor: String {
    let items = openItems > 0 ? "○ \(openItems)" : "✓"
    return spent.isEmpty ? items : items + "   ·   " + spent
  }

  /// "23m", "1h 5m": minutes written short, with the app's own units.
  static func span(_ minutes: Int) -> String {
    let minute = SurfaceStore.label("unitMin", "m")
    let hour = SurfaceStore.label("unitHour", "h")
    if minutes < 60 { return "\(minutes)\(minute)" }
    let rest = minutes % 60
    return "\(minutes / 60)\(hour)" + (rest > 0 ? " \(rest)\(minute)" : "")
  }
}

// MARK: Home Screen

/// The scenery, a little darker and more so at the bottom, so white numbers
/// read on a bright morning sky as well as at night.
struct DimmedScenery: View {
  let date: Date

  var body: some View {
    Color.clear
      .overlay(Scenery(date: date))
      .overlay(
        LinearGradient(
          colors: [Color.black.opacity(0.2), Color.black.opacity(0.55)],
          startPoint: .top, endPoint: .bottom
        )
      )
      .clipped()
  }
}

/// One number with its word under it.
struct GuardStat: View {
  let value: String
  let label: String
  var alignment: HorizontalAlignment = .leading

  var body: some View {
    VStack(alignment: alignment, spacing: 0) {
      Text(value)
        .font(.system(size: 15, weight: .bold))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
      Text(label)
        .font(.system(size: 11))
        .foregroundStyle(.white.opacity(0.95))
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }
    .shadow(color: .black.opacity(0.45), radius: 2)
    .frame(maxWidth: .infinity, alignment: alignment == .center ? .center : .leading)
  }
}

/// The widget's one subject: a small word and, under it, the time as big as
/// the room allows.
struct GuardHeadline: View {
  let numbers: GuardNumbers
  let size: CGFloat
  var alignment: HorizontalAlignment = .leading

  var body: some View {
    VStack(alignment: alignment, spacing: 0) {
      Text(numbers.headline.label)
        .font(.system(size: 12))
        .foregroundStyle(.white.opacity(0.95))
        .lineLimit(1)
      Text(numbers.headline.value)
        .font(.system(size: size, weight: .bold))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.35)
    }
    .shadow(color: .black.opacity(0.45), radius: 2)
    .frame(maxWidth: .infinity, alignment: alignment == .center ? .center : .leading)
  }
}

/// To-dos and spending, in one small line.
struct GuardMinor: View {
  let numbers: GuardNumbers

  var body: some View {
    Text(numbers.minor)
      .font(.system(size: 11))
      .foregroundStyle(.white.opacity(0.9))
      .shadow(color: .black.opacity(0.45), radius: 2)
      .lineLimit(1)
      .minimumScaleFactor(0.8)
  }
}

/// Two cells by two: the companion on top, the time under it.
struct SmallView: View {
  let numbers: GuardNumbers
  let image: UIImage?

  var body: some View {
    VStack(spacing: 2) {
      // Takes what the writing leaves.
      GeometryReader { geometry in
        CompanionPicture(image: image, size: geometry.size.height)
          .frame(width: geometry.size.width, height: geometry.size.height)
      }
      GuardHeadline(numbers: numbers, size: 34, alignment: .center)
      HStack(spacing: 4) {
        if numbers.spentMinutes != nil {
          GuardStat(
            value: numbers.saved, label: SurfaceStore.label("saved", "saved"),
            alignment: .center)
        }
        GuardStat(
          value: numbers.waited, label: SurfaceStore.label("waited", "waited"),
          alignment: .center)
        if numbers.spentMinutes == nil {
          GuardStat(
            value: "\(numbers.walks)", label: SurfaceStore.label("walks", "walked away"),
            alignment: .center)
        }
      }
    }
    .padding(12)
  }
}

/// Four cells by two: the companion on the left at full height, the numbers
/// beside it.
struct MediumView: View {
  let numbers: GuardNumbers
  let image: UIImage?

  var body: some View {
    GeometryReader { geometry in
      HStack(spacing: 16) {
        CompanionPicture(
          image: image,
          size: max(0, min(geometry.size.height, geometry.size.width * 0.36)))
        VStack(alignment: .leading, spacing: 4) {
          GuardHeadline(numbers: numbers, size: 44)
          HStack(spacing: 4) {
            if numbers.spentMinutes != nil {
              GuardStat(value: numbers.saved, label: SurfaceStore.label("saved", "saved"))
            }
            GuardStat(value: numbers.waited, label: SurfaceStore.label("waited", "waited"))
            GuardStat(
              value: "\(numbers.walks)", label: SurfaceStore.label("walks", "walked away"))
            if numbers.spentMinutes == nil {
              GuardStat(value: "\(numbers.opens)", label: SurfaceStore.label("opens", "opened"))
            }
          }
          GuardMinor(numbers: numbers)
        }
      }
      .frame(width: geometry.size.width, height: geometry.size.height)
    }
    .padding(.horizontal, 16)
    .padding(.vertical, 12)
  }
}

// MARK: Lock Screen

struct RectangularView: View {
  let numbers: GuardNumbers

  var body: some View {
    VStack(alignment: .leading, spacing: 1) {
      Label(numbers.saved, systemImage: "leaf.fill")
        .font(.headline)
        .lineLimit(1)
        .widgetAccentable()
      Text(SurfaceStore.label("saved", "saved")).font(.caption).lineLimit(1)
      Text("\(numbers.walks) \(SurfaceStore.label("walks", "walked away"))")
        .font(.caption).lineLimit(1)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

/// The times walked away today.
struct CircularView: View {
  let numbers: GuardNumbers

  var body: some View {
    ZStack {
      AccessoryWidgetBackground()
      VStack(spacing: -1) {
        Image(systemName: "leaf.fill").font(.caption2).widgetAccentable()
        Text("\(numbers.walks)").font(.system(.title2).weight(.bold))
      }
    }
  }
}
