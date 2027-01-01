import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

/// The minutes left of an "open anyway" pass, on the Lock Screen and in the
/// Dynamic Island. It only tells the time; it does not blink or warn.
struct PassLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: PassAttributes.self) { context in
      PassLockScreenView(context: context)
        .activityBackgroundTint(Color(red: 0.05, green: 0.12, blue: 0.14).opacity(0.9))
        .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          CompanionPicture(image: SurfaceStore.image(next: false), size: 46)
            .padding(.leading, 4)
        }
        DynamicIslandExpandedRegion(.trailing) {
          PassClock(context: context)
            .font(.system(.title2, design: .rounded).weight(.bold))
            .frame(width: 70, alignment: .trailing)
            .padding(.trailing, 4)
        }
        DynamicIslandExpandedRegion(.center) {
          Text(context.attributes.title)
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .lineLimit(1)
        }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(alignment: .leading, spacing: 8) {
            if !context.attributes.body.isEmpty {
              Text(context.attributes.body)
                .font(.system(.footnote, design: .rounded))
                .foregroundStyle(.secondary)
                .lineLimit(2)
            }
            PassBar(context: context)
          }
          .padding(.horizontal, 6)
        }
      } compactLeading: {
        Image(systemName: "leaf.fill").foregroundStyle(PassColors.leaf)
      } compactTrailing: {
        PassClock(context: context)
          .font(.system(.footnote, design: .rounded).weight(.semibold))
          .foregroundStyle(PassColors.leaf)
          .frame(width: 42, alignment: .trailing)
      } minimal: {
        Image(systemName: context.isStale ? "checkmark" : "leaf.fill")
          .foregroundStyle(PassColors.leaf)
      }
      .keylineTint(PassColors.leaf)
    }
  }
}

enum PassColors {
  static let leaf = Color(red: 0.30, green: 0.85, blue: 0.55)
}

/// The time left, counting down by itself; a tick once it is over.
struct PassClock: View {
  let context: ActivityViewContext<PassAttributes>

  var body: some View {
    let end = context.state.endsAt
    let now = Date()
    if context.isStale || end <= now {
      Image(systemName: "checkmark")
    } else {
      Text(timerInterval: now...end, countsDown: true)
        .monospacedDigit()
        .multilineTextAlignment(.trailing)
    }
  }
}

/// A bar that empties as the pass runs out.
struct PassBar: View {
  let context: ActivityViewContext<PassAttributes>

  var body: some View {
    let end = context.state.endsAt
    let start = end.addingTimeInterval(-Double(max(context.attributes.minutes, 1)) * 60)
    ProgressView(timerInterval: start...end, countsDown: true) {
      EmptyView()
    } currentValueLabel: {
      EmptyView()
    }
    .progressViewStyle(.linear)
    .tint(PassColors.leaf)
  }
}

struct PassLockScreenView: View {
  let context: ActivityViewContext<PassAttributes>

  var body: some View {
    HStack(spacing: 12) {
      CompanionPicture(image: SurfaceStore.image(next: false), size: 54)
      VStack(alignment: .leading, spacing: 6) {
        HStack(alignment: .firstTextBaseline) {
          Text(context.attributes.title)
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(.white)
            .lineLimit(1)
          Spacer(minLength: 8)
          PassClock(context: context)
            .font(.system(.title3, design: .rounded).weight(.bold))
            .foregroundStyle(PassColors.leaf)
            .frame(width: 64, alignment: .trailing)
        }
        if !context.attributes.body.isEmpty {
          Text(context.attributes.body)
            .font(.system(.footnote, design: .rounded))
            .foregroundStyle(.white.opacity(0.78))
            .lineLimit(2)
        }
        PassBar(context: context)
      }
    }
    .padding(14)
  }
}

// MARK: Shared pieces of the Dynamic Island

enum IslandColors {
  static let leaf = PassColors.leaf
  static let night = Color(red: 0.05, green: 0.12, blue: 0.14)
  static let track = Color.white.opacity(0.16)
  static let amber = Color(red: 1.0, green: 0.78, blue: 0.36)
}

/// A ring that fills as the day's list gets done. The change of the number
/// and of the arc is what moves when an item is ticked off; nothing moves
/// otherwise.
struct DayRing: View {
  let done: Int
  let total: Int
  var size: CGFloat = 44
  var line: CGFloat = 5
  var showsCount = true

  private var fraction: Double {
    total > 0 ? min(1, Double(done) / Double(total)) : 0
  }

  var body: some View {
    ZStack {
      Circle().stroke(IslandColors.track, lineWidth: line)
      Circle()
        .trim(from: 0, to: fraction)
        .stroke(IslandColors.leaf, style: StrokeStyle(lineWidth: line, lineCap: .round))
        .rotationEffect(.degrees(-90))
        .animation(.spring(response: 0.6, dampingFraction: 0.7), value: fraction)
      if showsCount {
        if total > 0 && done >= total {
          Image(systemName: "checkmark")
            .font(.system(size: size * 0.36, weight: .bold))
            .foregroundStyle(IslandColors.leaf)
            .transition(.scale.combined(with: .opacity))
        } else {
          Text("\(max(total - done, 0))")
            .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(.white)
            .contentTransition(.numericText())
        }
      }
    }
    .frame(width: size, height: size)
    .accessibilityLabel(Text("\(done)/\(total)"))
  }
}

/// "3/5", rolling to the next number when it changes.
struct DayCount: View {
  let done: Int
  let total: Int

  var body: some View {
    Text("\(done)/\(total)")
      .font(.system(.footnote, design: .rounded).weight(.semibold))
      .monospacedDigit()
      .foregroundStyle(IslandColors.leaf)
      .contentTransition(.numericText())
  }
}

/// A button that opens the app on one thing. Before iOS 17 a button cannot
/// run anything here, so it is left out and a tap opens the app.
struct QuickButton: View {
  let action: String
  let symbol: String
  let fallback: String

  var body: some View {
    if #available(iOS 17.0, *) {
      Button(intent: OpenSociusIntent(action)) {
        Label(SurfaceStore.label(action, fallback), systemImage: symbol)
          .font(.system(.caption, design: .rounded).weight(.semibold))
          .lineLimit(1)
          .minimumScaleFactor(0.8)
          .frame(maxWidth: .infinity)
          .padding(.vertical, 7)
      }
      .buttonStyle(.plain)
      .foregroundStyle(.white)
      .background(Capsule().fill(Color.white.opacity(0.14)))
    }
  }
}

/// Expense, to-do and voice side by side: three choices, no more.
struct QuickRow: View {
  var body: some View {
    HStack(spacing: 6) {
      QuickButton(action: "expense", symbol: "creditcard", fallback: "Expense")
      QuickButton(action: "todo", symbol: "plus.circle", fallback: "To-do")
      QuickButton(action: "voice", symbol: "mic", fallback: "Voice")
    }
  }
}

/// The next open item with a circle to tick it off right here.
struct DayNextRow: View {
  let state: DayAttributes.ContentState

  var body: some View {
    HStack(spacing: 8) {
      if state.total > 0 && state.done >= state.total {
        Image(systemName: "checkmark.seal.fill").foregroundStyle(IslandColors.leaf)
        Text(state.title)
          .font(.system(.footnote, design: .rounded).weight(.semibold))
          .lineLimit(1)
      } else if !state.next.isEmpty {
        if #available(iOS 17.0, *) {
          if state.nextId >= 0 {
            Button(intent: TickItemIntent(state.nextId)) {
              Image(systemName: "circle")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(IslandColors.leaf)
                .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(SurfaceStore.label("tick", "Done")))
          } else {
            Image(systemName: "circle").foregroundStyle(IslandColors.leaf)
          }
        } else {
          Image(systemName: "circle").foregroundStyle(IslandColors.leaf)
        }
        Text(state.next)
          .font(.system(.subheadline, design: .rounded).weight(.medium))
          .lineLimit(1)
          // A ticked item slides out and the next one comes up in its place.
          .id(state.nextId)
          .transition(.push(from: .bottom))
      }
      Spacer(minLength: 0)
    }
    .foregroundStyle(.white)
  }
}

// MARK: Today

/// What is left of today, in sight without opening anything. It changes
/// only when the user does something; it never asks for attention.
struct DayLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: DayAttributes.self) { context in
      DayLockScreenView(state: context.state)
        .activityBackgroundTint(IslandColors.night.opacity(0.92))
        .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          CompanionPicture(image: SurfaceStore.image(next: false), size: 48)
            .padding(.leading, 4)
        }
        DynamicIslandExpandedRegion(.trailing) {
          DayRing(done: context.state.done, total: context.state.total)
            .padding(.trailing, 4)
        }
        DynamicIslandExpandedRegion(.center) {
          Text(context.state.title)
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .lineLimit(1)
            .contentTransition(.opacity)
        }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(spacing: 8) {
            DayNextRow(state: context.state)
            QuickRow()
          }
          .padding(.horizontal, 6)
          .animation(.spring(response: 0.45, dampingFraction: 0.8), value: context.state)
        }
      } compactLeading: {
        CompanionPicture(image: SurfaceStore.image(next: false), size: 22)
      } compactTrailing: {
        DayCount(done: context.state.done, total: context.state.total)
      } minimal: {
        DayRing(
          done: context.state.done, total: context.state.total, size: 20, line: 3,
          showsCount: false)
      }
      .keylineTint(IslandColors.leaf)
    }
  }
}

struct DayLockScreenView: View {
  let state: DayAttributes.ContentState

  var body: some View {
    VStack(spacing: 10) {
      HStack(spacing: 12) {
        CompanionPicture(image: SurfaceStore.image(next: false), size: 52)
        VStack(alignment: .leading, spacing: 4) {
          Text(state.title)
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(.white)
            .lineLimit(1)
          DayNextRow(state: state)
        }
        DayRing(done: state.done, total: state.total, size: 46)
      }
      QuickRow()
    }
    .padding(14)
    .animation(.spring(response: 0.45, dampingFraction: 0.8), value: state)
  }
}

// MARK: Focus

/// A focus session: a ring that runs down by itself and the companion
/// keeping watch. Waiting with something to look at feels shorter.
struct FocusLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: FocusAttributes.self) { context in
      FocusLockScreenView(context: context)
        .activityBackgroundTint(IslandColors.night.opacity(0.92))
        .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          CompanionPicture(image: SurfaceStore.image(next: false), size: 48)
            .padding(.leading, 4)
        }
        DynamicIslandExpandedRegion(.trailing) {
          FocusRing(context: context, size: 44)
            .padding(.trailing, 4)
        }
        DynamicIslandExpandedRegion(.center) {
          Text(FocusClock.isOver(context) ? context.attributes.doneText : context.attributes.title)
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .lineLimit(1)
        }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
              Text(context.attributes.body)
                .font(.system(.footnote, design: .rounded))
                .foregroundStyle(.secondary)
                .lineLimit(2)
              Spacer(minLength: 8)
              FocusClock(context: context)
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(IslandColors.amber)
                .frame(width: 96, alignment: .trailing)
            }
            if !FocusClock.isOver(context) {
              FocusStopButton()
            }
          }
          .padding(.horizontal, 6)
        }
      } compactLeading: {
        FocusRing(context: context, size: 20, line: 3)
      } compactTrailing: {
        FocusClock(context: context)
          .font(.system(.footnote, design: .rounded).weight(.semibold))
          .foregroundStyle(IslandColors.amber)
          .frame(width: 46, alignment: .trailing)
      } minimal: {
        FocusRing(context: context, size: 20, line: 3)
      }
      .keylineTint(IslandColors.amber)
    }
  }
}

/// The time left of the session, counted by the system so it moves without
/// the app running; a tick once it is over.
struct FocusClock: View {
  let context: ActivityViewContext<FocusAttributes>

  static func isOver(_ context: ActivityViewContext<FocusAttributes>) -> Bool {
    context.isStale || context.state.isDone || context.state.endsAt <= Date()
  }

  var body: some View {
    // One look at the clock: a range that ends before it starts traps.
    let now = Date()
    if context.isStale || context.state.isDone || context.state.endsAt <= now {
      Image(systemName: "checkmark.circle.fill").foregroundStyle(IslandColors.leaf)
    } else {
      Text(timerInterval: now...context.state.endsAt, countsDown: true)
        .monospacedDigit()
        .multilineTextAlignment(.trailing)
    }
  }
}

/// A ring that empties over the session.
struct FocusRing: View {
  let context: ActivityViewContext<FocusAttributes>
  var size: CGFloat = 44
  var line: CGFloat = 5

  var body: some View {
    ZStack {
      if FocusClock.isOver(context) {
        Circle().stroke(IslandColors.leaf, lineWidth: line)
        Image(systemName: "checkmark")
          .font(.system(size: size * 0.4, weight: .bold))
          .foregroundStyle(IslandColors.leaf)
      } else {
        ProgressView(
          timerInterval: min(context.attributes.startedAt, context.state.endsAt)...context.state
            .endsAt,
          countsDown: true
        ) {
          EmptyView()
        } currentValueLabel: {
          EmptyView()
        }
        .progressViewStyle(.circular)
        .tint(IslandColors.amber)
        if size >= 40 {
          Image(systemName: "hourglass")
            .font(.system(size: size * 0.34, weight: .semibold))
            .foregroundStyle(IslandColors.amber)
        }
      }
    }
    .frame(width: size, height: size)
  }
}

struct FocusLockScreenView: View {
  let context: ActivityViewContext<FocusAttributes>

  var body: some View {
    VStack(spacing: 10) {
      HStack(spacing: 12) {
        CompanionPicture(image: SurfaceStore.image(next: false), size: 54)
        VStack(alignment: .leading, spacing: 4) {
          Text(FocusClock.isOver(context) ? context.attributes.doneText : context.attributes.title)
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(.white)
            .lineLimit(1)
          Text(context.attributes.body)
            .font(.system(.footnote, design: .rounded))
            .foregroundStyle(.white.opacity(0.78))
            .lineLimit(2)
        }
        Spacer(minLength: 4)
        VStack(spacing: 4) {
          FocusRing(context: context, size: 40)
          FocusClock(context: context)
            .font(.system(.footnote, design: .rounded).weight(.bold))
            .foregroundStyle(IslandColors.amber)
            .frame(width: 60)
        }
      }
      if !FocusClock.isOver(context) {
        FocusStopButton()
      }
    }
    .padding(14)
  }
}

/// Ends the session right here. Before iOS 17 a button cannot run anything
/// here, so it is left out.
struct FocusStopButton: View {
  var body: some View {
    if #available(iOS 17.0, *) {
      Button(intent: StopFocusIntent()) {
        Label(SurfaceStore.label("focusStop", "Stop"), systemImage: "stop.fill")
          .font(.system(.caption, design: .rounded).weight(.semibold))
          .lineLimit(1)
          .minimumScaleFactor(0.8)
          .frame(maxWidth: .infinity)
          .padding(.vertical, 7)
      }
      .buttonStyle(.plain)
      .foregroundStyle(.white)
      .background(Capsule().fill(Color.white.opacity(0.14)))
      .accessibilityLabel(Text(SurfaceStore.label("focusStop", "Stop")))
    }
  }
}

// MARK: More widgets

/// Today's and this month's spending, with one tap to note a new expense.
struct SpendWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "SpendWidget", provider: CompanionProvider()) { entry in
      SpendView(date: entry.date).widgetBackground(IslandColors.night)
    }
    .configurationDisplayName(SurfaceStore.label("spendToday", "Spent today"))
    .description(SurfaceStore.label("spendMonth", "This month"))
    .supportedFamilies([.systemSmall])
  }
}

struct SpendView: View {
  let date: Date

  var body: some View {
    let content = SurfaceStore.load()
    // The sum belongs to the day the app last published on.
    let isToday = content?.day == SurfaceStore.dayKey(date)
    VStack(alignment: .leading, spacing: 4) {
      Text(SurfaceStore.label("spendToday", "Spent today"))
        .font(.system(.caption, design: .rounded).weight(.semibold))
        .foregroundStyle(.white.opacity(0.7))
      Text(isToday ? (content?.spendToday ?? "–") : "–")
        .font(.system(.title2, design: .rounded).weight(.heavy))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
      Spacer(minLength: 0)
      Text(SurfaceStore.label("spendMonth", "This month"))
        .font(.system(.caption2, design: .rounded))
        .foregroundStyle(.white.opacity(0.7))
      Text(content?.spendMonth ?? "–")
        .font(.system(.footnote, design: .rounded).weight(.semibold))
        .foregroundStyle(IslandColors.leaf)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
      QuickButton(action: "expense", symbol: "plus", fallback: "Expense")
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .padding(14)
  }
}

/// Three buttons: note an expense, add a to-do, speak.
@available(iOS 17.0, *)
struct QuickWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "QuickWidget", provider: CompanionProvider()) { entry in
      HStack(spacing: 10) {
        CompanionPicture(image: entry.image, size: 56)
        QuickRow()
      }
      .padding(14)
      .widgetBackground(IslandColors.night)
    }
    .configurationDisplayName("Socius +")
    .description(
      [
        SurfaceStore.label("expense", "Expense"), SurfaceStore.label("todo", "To-do"),
        SurfaceStore.label("voice", "Voice"),
      ].joined(separator: " · ")
    )
    .supportedFamilies([.systemMedium])
  }
}

/// The large widget: the companion, the list with circles to tick, what
/// was spent, and the three buttons.
struct LargeView: View {
  let entry: CompanionEntry

  var body: some View {
    let snapshot = entry.snapshot
    let content = SurfaceStore.load()
    VStack(alignment: .leading, spacing: 10) {
      HStack(alignment: .bottom, spacing: 10) {
        CompanionPicture(image: entry.image, size: 84)
        VStack(alignment: .leading, spacing: 6) {
          Text(snapshot.title)
            .font(.system(.title3, design: .rounded).weight(.heavy))
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.28), radius: 3, y: 1)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
          if !snapshot.footer.isEmpty {
            NoteCard(text: snapshot.footer, lines: 1)
          }
        }
        Spacer(minLength: 0)
        if !snapshot.isNext {
          DayRing(done: snapshot.done, total: snapshot.total, size: 42)
        }
      }
      VStack(alignment: .leading, spacing: 6) {
        if snapshot.lines.isEmpty, !snapshot.emptyText.isEmpty {
          NoteCard(text: snapshot.emptyText, lines: 3)
        }
        ForEach(Array(snapshot.lines.enumerated()), id: \.offset) { index, line in
          HStack(spacing: 8) {
            let id = index < snapshot.ids.count ? snapshot.ids[index] : -1
            if #available(iOS 17.0, *) {
              if id >= 0 {
                Button(intent: TickItemIntent(id)) {
                  Image(systemName: "circle")
                    .font(.system(size: 20, weight: .semibold))
                    .frame(width: 30, height: 30)
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color(red: 0.06, green: 0.09, blue: 0.16))
                .accessibilityLabel(Text(SurfaceStore.label("tick", "Done")))
              }
            }
            Text(line)
              .font(.system(.subheadline, design: .rounded).weight(.semibold))
              .foregroundStyle(Color(red: 0.06, green: 0.09, blue: 0.16))
              .lineLimit(1)
            Spacer(minLength: 0)
          }
          .padding(.horizontal, 10)
          .padding(.vertical, 4)
          .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.94))
          )
        }
      }
      Spacer(minLength: 0)
      if let spent = content?.spendToday, !spent.isEmpty, !snapshot.isNext {
        HStack {
          Text(SurfaceStore.label("spendToday", "Spent today"))
          Spacer()
          Text(spent).fontWeight(.bold)
        }
        .font(.system(.footnote, design: .rounded))
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.black.opacity(0.28)))
      }
      QuickRow()
        .padding(4)
        .background(Capsule().fill(Color.black.opacity(0.28)))
    }
    .padding(14)
  }
}

// MARK: Control Center, the Lock Screen and the Action button (iOS 18)

@available(iOS 18.0, *)
struct ExpenseControl: ControlWidget {
  var body: some ControlWidgetConfiguration {
    StaticControlConfiguration(kind: "com.luxofons.socius.control.expense") {
      ControlWidgetButton(action: OpenSociusIntent("expense")) {
        Label(SurfaceStore.label("expense", "Expense"), systemImage: "creditcard")
      }
    }
    .displayName("Socius: \(SurfaceStore.label("expense", "Expense"))")
  }
}

@available(iOS 18.0, *)
struct TodoControl: ControlWidget {
  var body: some ControlWidgetConfiguration {
    StaticControlConfiguration(kind: "com.luxofons.socius.control.todo") {
      ControlWidgetButton(action: OpenSociusIntent("todo")) {
        Label(SurfaceStore.label("todo", "To-do"), systemImage: "plus.circle")
      }
    }
    .displayName("Socius: \(SurfaceStore.label("todo", "To-do"))")
  }
}

@available(iOS 18.0, *)
struct VoiceControl: ControlWidget {
  var body: some ControlWidgetConfiguration {
    StaticControlConfiguration(kind: "com.luxofons.socius.control.voice") {
      ControlWidgetButton(action: OpenSociusIntent("voice")) {
        Label(SurfaceStore.label("voice", "Voice"), systemImage: "mic")
      }
    }
    .displayName("Socius: \(SurfaceStore.label("voice", "Voice"))")
  }
}
