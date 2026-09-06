import SwiftUI

extension View {
    /// Limita el contenido a un ancho legible y lo centra.
    ///
    /// En una ventana ancha de Mac una fila de lista ocupa más de 1.200 pt, así que
    /// el nombre queda en un extremo y su cantidad en el otro, sin forma de
    /// relacionarlos de un vistazo. En iPhone no hace falta: ahí ya es estrecho.
    func readableWidth(_ maxWidth: CGFloat = 820) -> some View {
        #if os(macOS)
        self
            .frame(maxWidth: maxWidth, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        #else
        self
        #endif
    }
}
