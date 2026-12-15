import CoreGraphics

/// Tamaño y posición del panel y de la ventana respecto a la pantalla: puro y
/// testeable. `visible` es siempre el `visibleFrame` de la pantalla de destino.
enum PanelGeometry {
    static let sideMargin: CGFloat = 8
    static let topMargin: CGFloat = 6

    /// Ancho del panel: que quepan todas las columnas sin scroll lateral y,
    /// con tablero visible, al menos media pantalla (≈ un cuadrante junto con
    /// el alto al 50 %). Tope al 85 % de la pantalla. En modo gantt el ancho
    /// no depende de columnas: panel generoso para el eje temporal.
    static func width(boardMode: String, columns: Int, fontScale: CGFloat, screenWidth: CGFloat) -> CGFloat {
        switch boardMode {
        case "gantt": return screenWidth * 0.62
        case "portfolio": return screenWidth * 0.5
        default:
            let ideal = CGFloat(max(2, columns)) * 216 * fontScale + 28
            let minWidth = columns == 0 ? 0 : screenWidth * 0.5
            return min(max(ideal, minWidth), screenWidth * 0.85)
        }
    }

    /// Marco del panel: anclado arriba a la derecha y nunca mayor que `visible`.
    static func panelFrame(content: CGSize, visible: CGRect) -> CGRect {
        let width = min(content.width, visible.width - 2 * sideMargin)
        let height = min(content.height, visible.height - 2 * topMargin)
        return CGRect(
            x: visible.maxX - width - sideMargin, y: visible.maxY - height - topMargin,
            width: width, height: height
        )
    }

    /// Encaja una ventana en `visible`: la encoge si no cabe y la desplaza lo
    /// mínimo. Si ya está dentro, la devuelve igual.
    static func fitted(_ frame: CGRect, in visible: CGRect) -> CGRect {
        let width = min(frame.width, visible.width)
        let height = min(frame.height, visible.height)
        return CGRect(
            x: min(max(frame.minX, visible.minX), visible.maxX - width),
            y: min(max(frame.minY, visible.minY), visible.maxY - height),
            width: width, height: height
        )
    }
}
