//
//  CategoryStyle.swift
//  BudgetTracker
//
//  Single source of truth for category icons, colors, and gradients.
//  Used by AddExpenseView, ExpenseHistoryView, SpendingChartView.
//

import SwiftUI

enum CategoryStyle {

    // MARK: - SF Symbol name
    static func icon(for category: String) -> String {
        switch category {
        case "Food":          return "fork.knife"
        case "Transport":     return "car.fill"
        case "Shopping":      return "bag.fill"
        case "Health":        return "heart.fill"
        case "Entertainment": return "popcorn.fill"
        case "Bills":         return "doc.text.fill"
        default:              return "ellipsis.circle.fill"
        }
    }

    // MARK: - Single accent colour (for chart slices, legend dots)
    static func color(for category: String) -> Color {
        switch category {
        case "Food":          return Color(hex: "F5576C")
        case "Transport":     return Color(hex: "4facfe")
        case "Shopping":      return Color(hex: "43e97b")
        case "Health":        return Color(hex: "f093fb")
        case "Entertainment": return Color(hex: "fee140")
        case "Bills":         return Color(hex: "a18cd1")
        default:              return Color(hex: "6E8EF5")
        }
    }

    // MARK: - Gradient pair (for icon backgrounds, row tiles)
    static func gradient(for category: String) -> [Color] {
        switch category {
        case "Food":          return [Color(hex: "F093FB"), Color(hex: "F5576C")]
        case "Transport":     return [Color(hex: "4facfe"), Color(hex: "00f2fe")]
        case "Shopping":      return [Color(hex: "43e97b"), Color(hex: "38f9d7")]
        case "Health":        return [Color(hex: "f5576c"), Color(hex: "f093fb")]
        case "Entertainment": return [Color(hex: "fa709a"), Color(hex: "fee140")]
        case "Bills":         return [Color(hex: "a18cd1"), Color(hex: "fbc2eb")]
        default:              return [Color(hex: "6E8EF5"), Color(hex: "A855F7")]
        }
    }
}

// MARK: - Reusable Category Icon View
struct CategoryIcon: View {
    let category: String
    var size: CGFloat = 48
    var cornerRadius: CGFloat = 14

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(LinearGradient(
                    colors: CategoryStyle.gradient(for: category),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: size, height: size)
            Image(systemName: CategoryStyle.icon(for: category))
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(.white)
        }
    }
}
