import SwiftUI

struct ShoppingListRow: View {
    let item: ShoppingItem
    @Binding var isChecked: Bool

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                isChecked.toggle()
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isChecked ? .green : .secondary)

                Text(item.name)
                    .strikethrough(isChecked)
                    .foregroundStyle(isChecked ? .secondary : .primary)

                Spacer()

                Text(formattedQuantity)
                    .font(.subheadline)
                    .foregroundStyle(isChecked ? .tertiary : .secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var formattedQuantity: String {
        let qty = item.totalQuantity
        if qty == qty.rounded() {
            return "\(Int(qty)) \(item.unit)"
        } else {
            return String(format: "%.1f %@", qty, item.unit)
        }
    }
}
