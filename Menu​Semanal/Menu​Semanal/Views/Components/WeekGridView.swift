import SwiftUI

struct WeekGridView: View {
    let dishForSlot: (DayOfWeek, MealType) -> String?
    var onSlotTapped: ((DayOfWeek, MealType) -> Void)?

    private var todayDayOfWeek: DayOfWeek? {
        let weekday = Calendar.current.component(.weekday, from: Date())
        // Calendar weekday: 1=Sunday, 2=Monday... -> map to our enum
        let mapped = weekday == 1 ? 7 : weekday - 1
        return DayOfWeek(rawValue: mapped)
    }

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 12) {
            ForEach(DayOfWeek.allCases) { day in
                let isToday = day == todayDayOfWeek

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(day.displayName)
                            .font(.headline)
                        if isToday {
                            Text("Hoy")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.blue, in: Capsule())
                        }
                    }

                    HStack(spacing: 8) {
                        ForEach(MealType.allCases) { meal in
                            MealSlotCardView(
                                mealType: meal,
                                dishName: dishForSlot(day, meal),
                                onTap: onSlotTapped != nil ? { onSlotTapped?(day, meal) } : nil
                            )
                        }
                    }
                }
                .padding(10)
                .background {
                    if isToday {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.blue.opacity(0.05))
                    }
                }

                if day != .domingo {
                    Divider()
                }
            }
        }
    }
}
