import Foundation

struct Departure {
    let start: Date
    let target: Date

    init?(selection: Date, now: Date, calendar: Calendar = .current) {
        let time = calendar.dateComponents([.hour, .minute], from: selection)
        guard let next = calendar.nextDate(after: now, matching: time, matchingPolicy: .strict)
        else { return nil }
        start = now
        target = next
    }

    func seconds(at now: Date) -> Int {
        max(0, Int(ceil(target.timeIntervalSince(now))))
    }

    func progress(at now: Date) -> Double {
        min(1, max(0, now.timeIntervalSince(start) / target.timeIntervalSince(start)))
    }

    static func display(_ seconds: Int) -> String {
        let minutes = String(format: "%02d:%02d", seconds / 60 % 60, seconds % 60)
        return seconds >= 3600 ? "\(seconds / 3600):" + minutes : minutes
    }
}
