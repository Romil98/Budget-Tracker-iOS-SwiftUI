//
//  DoubleExtension.swift
//  BudgetTracker
//

import Foundation

extension Double {
    /// Converts to Int safely. Returns 0 if the value is NaN, infinite, or negative.
    var safeInt: Int {
        guard isFinite, !isNaN, self >= 0 else { return 0 }
        return Int(self)
    }

    /// Clamps a percentage value to [0, 100] and converts safely.
    var safePercentageInt: Int {
        guard isFinite, !isNaN else { return 0 }
        return Int(Swift.min(Swift.max(self, 0), 100))
    }
}
