import Foundation

enum DateGrouping {
    static func group<T>(_ items: [T], by keyPath: KeyPath<T, Date>) -> [String: [T]] {
        let calendar = Calendar.current
        let now = Date()

        var groups: [String: [T]] = [:]

        for item in items {
            let date = item[keyPath: keyPath]
            let key = groupKey(for: date, relativeTo: now, calendar: calendar)
            groups[key, default: []].append(item)
        }

        return groups
    }

    static func groupKey(for date: Date, relativeTo now: Date, calendar: Calendar) -> String {
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else if let weekAgo = calendar.date(byAdding: .day, value: -7, to: now),
                  date > weekAgo {
            return "This Week"
        } else if let monthAgo = calendar.date(byAdding: .month, value: -1, to: now),
                  date > monthAgo {
            return "This Month"
        } else {
            return "Earlier"
        }
    }

    static var sortedGroupKeys: [String] {
        ["Today", "Yesterday", "This Week", "This Month", "Earlier"]
    }
}
