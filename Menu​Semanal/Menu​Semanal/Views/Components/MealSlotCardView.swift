import SwiftUI

/// Comensales de una comida concreta.
struct SlotDiners {
    /// Los que cuentan de verdad para esta comida.
    let count: Int
    /// `true` si esta comida lleva número propio; `false` si hereda el del plan.
    let isOwn: Bool
    /// El del plan, para poder ofrecer "volver al del plan".
    let planCount: Int
}

struct MealSlotCardView: View {
    let mealType: MealType
    let dishName: String?
    var onTap: (() -> Void)?

    private var isAssigned: Bool { dishName != nil }

    var body: some View {
        Button {
            onTap?()
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(mealType.color)
                        .frame(width: 6, height: 6)
                    Text(mealType.displayName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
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
                    .fill(isAssigned ? AnyShapeStyle(mealType.color.opacity(0.08)) : AnyShapeStyle(.fill.tertiary))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isAssigned ? mealType.color.opacity(0.2) : .clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

/// Pastilla de comensales de una comida.
///
/// Vive fuera de la tarjeta a propósito: la tarjeta es arrastrable para
/// intercambiar platos, y el gesto de arrastre se comía el clic del menú.
struct SlotDinersBadge: View {
    let diners: SlotDiners
    let tint: Color
    /// `nil` = solo lectura. Como valor del cambio, `nil` = volver a los del plan.
    var onChange: ((Int?) -> Void)?

    var body: some View {
        if let onChange {
            Menu {
                Button {
                    onChange(nil)
                } label: {
                    Text(diners.isOwn ? "Los del plan (\(diners.planCount))" : "✓  Los del plan (\(diners.planCount))")
                }
                Divider()
                ForEach(1...12, id: \.self) { n in
                    Button {
                        onChange(n)
                    } label: {
                        Text(diners.isOwn && n == diners.count ? "✓  \(n)" : "\(n)")
                    }
                }
            } label: {
                badge
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .help("Comensales de esta comida")
        } else {
            badge
        }
    }

    /// Apagada cuando hereda del plan, encendida cuando esta comida va por su
    /// cuenta: así se ve de un vistazo cuál es la excepción.
    private var badge: some View {
        HStack(spacing: 3) {
            Image(systemName: "person.2.fill")
            Text("\(diners.count)")
                .monospacedDigit()
        }
        .font(.caption2.weight(.semibold))
        .foregroundStyle(diners.isOwn ? AnyShapeStyle(tint) : AnyShapeStyle(.secondary))
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(
            Capsule().fill(diners.isOwn ? AnyShapeStyle(tint.opacity(0.22)) : AnyShapeStyle(.fill.secondary))
        )
    }
}
