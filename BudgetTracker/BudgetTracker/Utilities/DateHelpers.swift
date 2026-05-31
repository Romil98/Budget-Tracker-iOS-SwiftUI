//
//  DateHelpers.swift
//  BudgetTracker
//
//  Shared date utility functions used across the app.
//

import Foundation

enum DateHelpers {
    /// Returns the first day of the month for any given date.
    static func startOfMonth(_ date: Date = Date()) -> Date {
        let cal = Calendar.current
        return cal.date(from: cal.dateComponents([.year, .month], from: date))!
    }

    /// Returns a display string like "May 2026".
    static func monthYearString(_ date: Date = Date()) -> String {
        date.formatted(.dateTime.month(.wide).year())
    }

    /// True if two dates fall in the same calendar month.
    static func isSameMonth(_ a: Date, _ b: Date) -> Bool {
        let cal = Calendar.current
        return cal.component(.year,  from: a) == cal.component(.year,  from: b)
            && cal.component(.month, from: a) == cal.component(.month, from: b)
    }
}
