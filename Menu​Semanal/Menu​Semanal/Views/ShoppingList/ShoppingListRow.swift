import SwiftUI

struct ShoppingListRow: View {
    let item: ShoppingItem

    var body: some View {
        HStack {
            Text(item.name)
            Spacer()
            Text(formattedQuantity)
                .foregroundStyle(.secondary)
        }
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
