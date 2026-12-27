import ActivityKit
import SwiftUI
import WidgetKit

@main
struct DoughWidgets: WidgetBundle {
    var body: some Widget { DoughActivity() }
}

struct DoughActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DoughAttributes.self) { context in
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    DoughPicture(stage: context.state.stage)
                    VStack(alignment: .leading) {
                        Text(context.state.stage).font(.headline)
                        Text("\(context.attributes.name), \(context.attributes.balls) x \(context.attributes.weight.formatted()) g").font(.caption)
                    }
                    Spacer()
                    time(context.state).font(.title2).monospacedDigit().frame(width: 90)
                }
                if let made = context.state.made {
                    ProgressView(value: Double(made), total: Double(max(1, context.attributes.balls))) { Text("Gotowe kulki: \(made) z \(context.attributes.balls)").font(.caption) }
                }
                if let end = context.state.end {
                    ProgressView(timerInterval: context.state.start...end, countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
                }
            }
            .padding()
            .activityBackgroundTint(.black)
            .foregroundStyle(.white)
            .tint(.orange)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Image(systemName: icon(context.state.stage)).font(.title) }
                DynamicIslandExpandedRegion(.trailing) { time(context.state).monospacedDigit() }
                DynamicIslandExpandedRegion(.bottom) { Text(context.state.made.map { "\(context.state.stage): \($0) z \(context.attributes.balls)" } ?? "\(context.state.stage), \(context.attributes.name)") }
            } compactLeading: {
                Image(systemName: icon(context.state.stage))
            } compactTrailing: {
                time(context.state).monospacedDigit().frame(width: 56)
            } minimal: {
                Image(systemName: icon(context.state.stage))
            }
        }
    }

    private func icon(_ stage: String) -> String {
        switch stage {
        case "Autoliza": "drop.fill"
        case "Wyrabianie": "arrow.triangle.2.circlepath"
        case "Kulkowanie": "circle.grid.3x3.fill"
        default: "pause.circle"
        }
    }

    @ViewBuilder private func time(_ state: DoughAttributes.ContentState) -> some View {
        if let end = state.end { Text(timerInterval: state.start...end, countsDown: true) }
        else { Text(state.start, style: .timer) }
    }
}

struct DoughPicture: View {
    var stage: String
    private let dough = RadialGradient(colors: [Color(red: 0.98, green: 0.92, blue: 0.78), Color(red: 0.78, green: 0.63, blue: 0.42)], center: .topLeading, startRadius: 0, endRadius: 40)

    var body: some View {
        ZStack {
            if stage == "Kulkowanie" {
                HStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { _ in Circle().fill(dough).frame(width: 18, height: 18) }
                }
            } else if stage == "Wyrabianie" {
                Circle().stroke(.gray, lineWidth: 3)
                Ellipse().fill(dough).frame(width: 34, height: 28).rotationEffect(.degrees(-25))
                Capsule().fill(.white.opacity(0.85)).frame(width: 5, height: 26).rotationEffect(.degrees(35))
            } else {
                Ellipse().fill(dough).frame(width: 52, height: 30)
            }
        }
        .frame(width: 58, height: 48)
    }
}
