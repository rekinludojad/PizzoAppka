import ActivityKit
import Foundation

/// Live Activity tylko podczas pracy z ciastem.
enum LiveActivity {
    static func sync(_ batch: Batch) {
        guard let event = batch.events.last else { return }
        let handsOn: [Stage] = [.autolyse, .knead, .rest, .balling]
        let end = event.minutes > 0 ? event.start.addingTimeInterval(Double(event.minutes) * 60) : nil
        let content = ActivityContent(state: DoughAttributes.ContentState(stage: event.stage.rawValue, start: event.start, end: end, made: event.stage == .balling ? batch.made ?? 0 : nil), staleDate: end)
        let existing = Activity<DoughAttributes>.activities.first { $0.attributes.batchID == batch.id }
        if !handsOn.contains(event.stage) {
            stop(batch.id)
        } else if let existing {
            Task { await existing.update(content) }
        } else {
            let attributes = DoughAttributes(batchID: batch.id, name: batch.recipe.name, balls: batch.recipe.balls, weight: batch.recipe.ballWeight)
            _ = try? Activity.request(attributes: attributes, content: content)
        }
    }

    static func stop(_ id: UUID) {
        for activity in Activity<DoughAttributes>.activities where activity.attributes.batchID == id {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
    }
}
