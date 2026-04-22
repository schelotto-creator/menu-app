import SwiftUI

struct WeekGridView: View {
    let dishForSlot: (DayOfWeek, MealType) -> String?
    var onSlotTapped: ((DayOfWeek, MealType) -> Void)?

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 16) {
            ForEach(DayOfWeek.allCases) { day in
                VStack(alignment: .leading, spacing: 6) {
                    Text(day.displayName)
                        .font(.headline)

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
            }
        }
    }
}
