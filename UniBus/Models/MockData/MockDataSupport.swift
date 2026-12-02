//
//  Support.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import Foundation

/// Namespace for all sample data (each model's data lives in its own `MockData+*.swift` file).
enum MockData {}

/// One number per entity type, used to build stable UUIDs.
enum MockKind {
    static let university = 1
    static let pickupSpot = 2
    static let stop = 3
    static let user = 4
    static let driver = 5
    static let bus = 6
    static let route = 7
    static let assignment = 8
    static let entry = 9
    static let trip = 10
    static let report = 11
    static let conflict = 12
}

/// Fixed UUIDs so every reference between mock objects stays the same on every launch.
enum MockID {
    static func make<T>(_ kind: Int, _ n: Int) -> EntityID<T> {
        let text = String(format: "00000000-0000-4000-8000-%04d%08d", kind, n)
        return EntityID(UUID(uuidString: text)!)
    }
}

/// The mock world is frozen at one moment so schedules / phases / ETAs are predictable.
/// "Now" is Tue 1 Dec 2026, 08:00 IST (morning rush: some trips done, some on the way, some boarding).
/// Change `today` / `nowTime` to move the whole mock world.
enum MockClock {
    static let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Kolkata")!
        return c
    }()

    static let today = CalendarDay(year: 2026, month: 12, day: 1)
    static let nowTime = TimeOfDay(hour: 8, minute: 0)

    static var yesterday: CalendarDay { shift(today, by: -1) }
    static var tomorrow: CalendarDay { shift(today, by: 1) }
    static var now: Date { date(today, nowTime) }

    static func date(_ day: CalendarDay, _ time: TimeOfDay) -> Date {
        calendar.date(from: DateComponents(year: day.year, month: day.month, day: day.day,
                                           hour: time.hour, minute: time.minute))!
    }

    static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    static func shift(_ day: CalendarDay, by days: Int) -> CalendarDay {
        let noon = date(day, TimeOfDay(hour: 12))
        let moved = calendar.date(byAdding: .day, value: days, to: noon)!
        let c = calendar.dateComponents([.year, .month, .day], from: moved)
        return CalendarDay(year: c.year!, month: c.month!, day: c.day!)
    }

    static func timeOfDay(_ date: Date) -> TimeOfDay {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        return TimeOfDay(hour: c.hour ?? 0, minute: c.minute ?? 0)
    }
}

extension MockData {
    /// Short helper: t(8, 30) -> 08:30
    static func t(_ hour: Int, _ minute: Int = 0) -> TimeOfDay {
        TimeOfDay(hour: hour, minute: minute)
    }

    static func userId(_ n: Int) -> User.ID { MockID.make(MockKind.user, n) }
}
