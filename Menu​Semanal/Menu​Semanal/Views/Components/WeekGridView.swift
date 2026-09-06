import SwiftUI
import UniformTypeIdentifiers

struct SlotID: Codable, Transferable {
    let day: Int
    let meal: Int

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .json)
    }
}

struct WeekGridView: View {
    let dishForSlot: (DayOfWeek, MealType) -> String?
    /// Comensales de la comida; nil en las comidas sin plato y en vistas sin comensales.
    var dinersForSlot: ((DayOfWeek, MealType) -> SlotDiners?)?
    /// Fija los comensales de una comida. `nil` como valor = volver a los del plan.
    var onDinersChange: ((DayOfWeek, MealType, Int?) -> Void)?
    var onSlotTapped: ((DayOfWeek, MealType) -> Void)?
    var onSlotSwap: ((DayOfWeek, MealType, DayOfWeek, MealType) -> Void)?

    @State private var dropTargetDay: Int?
    @State private var dropTargetMeal: Int?

    private var isDragEnabled: Bool { onSlotSwap != nil }

    private var todayDayOfWeek: DayOfWeek? {
        let weekday = Calendar.current.component(.weekday, from: Date())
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
                                .background(Color.accentColor, in: Capsule())
                        }
                    }

                    HStack(spacing: 8) {
                        ForEach(MealType.allCases) { meal in
                            slotView(day: day, meal: meal)
                        }
                    }
                }
                .padding(10)
                .background {
                    if isToday {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.accentColor.opacity(0.06))
                    }
                }

                if day != .domingo {
                    Divider()
                }
            }
        }
    }

    @ViewBuilder
    private func slotView(day: DayOfWeek, meal: MealType) -> some View {
        // La pastilla se superpone al final, por encima del .draggable: si queda
        // dentro, el gesto de arrastre se come el clic y el menú no llega a abrirse.
        draggableCard(day: day, meal: meal)
            .overlay(alignment: .topTrailing) {
                if let diners = dinersForSlot?(day, meal) {
                    SlotDinersBadge(
                        diners: diners,
                        tint: meal.color,
                        onChange: onDinersChange != nil ? { onDinersChange?(day, meal, $0) } : nil
                    )
                    .padding(.top, 7)
                    .padding(.trailing, 8)
                }
            }
    }

    @ViewBuilder
    private func draggableCard(day: DayOfWeek, meal: MealType) -> some View {
        let card = MealSlotCardView(
            mealType: meal,
            dishName: dishForSlot(day, meal),
            onTap: onSlotTapped != nil ? { onSlotTapped?(day, meal) } : nil
        )

        if isDragEnabled {
            let hasDish = dishForSlot(day, meal) != nil
            let isHighlighted = dropTargetDay == day.rawValue && dropTargetMeal == meal.rawValue

            card
                .if(hasDish) { view in
                    view.draggable(SlotID(day: day.rawValue, meal: meal.rawValue))
                }
                .dropDestination(for: SlotID.self) { items, _ in
                    guard let source = items.first,
                          let sourceDay = DayOfWeek(rawValue: source.day),
                          let sourceMeal = MealType(rawValue: source.meal),
                          (sourceDay != day || sourceMeal != meal) else { return false }
                    withAnimation(.easeInOut(duration: 0.25)) {
                        onSlotSwap?(sourceDay, sourceMeal, day, meal)
                    }
                    return true
                } isTargeted: { targeted in
                    withAnimation(.easeInOut(duration: 0.15)) {
                        if targeted {
                            dropTargetDay = day.rawValue
                            dropTargetMeal = meal.rawValue
                        } else if dropTargetDay == day.rawValue && dropTargetMeal == meal.rawValue {
                            dropTargetDay = nil
                            dropTargetMeal = nil
                        }
                    }
                }
                .overlay {
                    if isHighlighted {
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(Color.accentColor, lineWidth: 2)
                    }
                }
        } else {
            card
        }
    }
}

private extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
