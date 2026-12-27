import AlarmKit
import SwiftUI

struct BatchAlarmData: AlarmMetadata {}

/// Alarm systemowy: czas kulkować, wyjąć z lodówki, zacząć wypiek.
@MainActor enum Alarms {
    private static var scheduled: [UUID: Date] = [:]

    static func sync(_ batch: Batch) async {
        guard let event = batch.events.last else { return }
        let title: LocalizedStringResource? = switch event.stage {
        case .rest: "Czas kulkować"
        case .fridge: "Wyjmij kulki z lodówki"
        case .temper: "Przygotuj się do wypieku"
        default: nil
        }
        let date = event.start.addingTimeInterval(Double(event.minutes) * 60)
        guard let title, event.minutes > 0, date > .now else { return stop(batch.id) }
        guard scheduled[batch.id] != date else { return }
        scheduled[batch.id] = date
        do {
            guard try await AlarmManager.shared.requestAuthorization() == .authorized else {
                scheduled[batch.id] = nil
                return
            }
            try? AlarmManager.shared.cancel(id: batch.id)
            guard scheduled[batch.id] == date else { return }
            let alert = AlarmPresentation.Alert(title: title, stopButton: AlarmButton(text: "Stop", textColor: .white, systemImageName: "stop.fill"))
            let attributes = AlarmAttributes<BatchAlarmData>(presentation: AlarmPresentation(alert: alert), tintColor: .orange)
            let config = AlarmManager.AlarmConfiguration<BatchAlarmData>(schedule: .fixed(date), attributes: attributes)
            _ = try await AlarmManager.shared.schedule(id: batch.id, configuration: config)
        } catch {
            scheduled[batch.id] = nil
        }
    }

    static func stop(_ id: UUID) {
        scheduled[id] = nil
        try? AlarmManager.shared.cancel(id: id)
    }
}
