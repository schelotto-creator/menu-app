import SwiftUI

struct MealSlotCardView: View {
    let mealType: MealType
    let dishName: String?
    /// Solo se muestra cuando esta comida tiene comensales distintos a los del plan.
    var diners: Int?
    var onTap: (() -> Void)?

    private var mealColor: Color {
        switch mealType {
        case .desayuno: return .orange
        case .comida:   return .blue
        case .cena:     return .purple
        }
    }

    private var isAssigned: Bool { dishName != nil }

    var body: some View {
        Button {
            onTap?()
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(mealColor)
                        .frame(width: 6, height: 6)
                    Text(mealType.displayName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)

                    if let diners {
                        Spacer(minLength: 0)
                        Label("\(diners)", systemImage: "person.2.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(mealColor)
                            .labelStyle(.titleAndIcon)
                    }
                }

                if let dishName {
                    Text(dishName)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                } else {
                    Label("Sin asignar", systemImage: "plus.circle.dashed")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isAssigned ? AnyShapeStyle(mealColor.opacity(0.08)) : AnyShapeStyle(.fill.tertiary))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isAssigned ? mealColor.opacity(0.2) : .clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
