import SwiftUI

struct MealSlotCardView: View {
    let mealType: MealType
    let dishName: String?
    var onTap: (() -> Void)?

    var body: some View {
        Button {
            onTap?()
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(mealType.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(dishName ?? "Sin asignar")
                    .font(.subheadline)
                    .foregroundStyle(dishName != nil ? .primary : .tertiary)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(8)
            .background(.fill.tertiary, in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}
