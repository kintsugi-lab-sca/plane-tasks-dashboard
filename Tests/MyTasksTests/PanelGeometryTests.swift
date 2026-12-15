import SwiftUI
import Testing

@testable import MyTasks

/// Tamaño del panel y de la ventana respecto a la pantalla (recorte del gantt).
struct PanelGeometryTests {
    /// visibleFrame reales: monitor externo con Dock a la derecha y portátil a
    /// su izquierda (origen negativo).
    private static let external = CGRect(x: 0, y: 0, width: 2503, height: 1410)
    private static let laptop = CGRect(x: -1352, y: -211, width: 1352, height: 849.5)

    @Test(arguments: [external, laptop], ["gantt", "kanban", "portfolio"])
    func elPanelMuestraTodoSuAnchoDentroDeLaPantalla(visible: CGRect, mode: String) {
        for scale in [0.9, 1.0, 1.15, 1.3] as [CGFloat] {
            let width = PanelGeometry.width(
                boardMode: mode, columns: 8, fontScale: scale, screenWidth: visible.width
            )
            let frame = PanelGeometry.panelFrame(content: CGSize(width: width, height: 747), visible: visible)
            #expect(visible.contains(frame))
            // Si el marco fuera más estrecho que el contenido, se cortaría por los lados.
            #expect(frame.width == width)
            #expect(frame.maxX == visible.maxX - PanelGeometry.sideMargin)
        }
    }

    /// El caso de la captura: de kanban (50 %) a gantt (62 %) el panel debe crecer.
    @Test func elGanttPideMasAnchoQueElKanban() {
        let kanban = PanelGeometry.width(boardMode: "kanban", columns: 4, fontScale: 1.15, screenWidth: 2503)
        let gantt = PanelGeometry.width(boardMode: "gantt", columns: 4, fontScale: 1.15, screenWidth: 2503)
        #expect(abs(kanban - 1251.5) < 0.01)
        #expect(abs(gantt - 1551.86) < 0.01)
    }

    @Test func unContenidoMayorQueLaPantallaNoSacaElPanelDeElla() {
        let frame = PanelGeometry.panelFrame(content: CGSize(width: 1552, height: 1200), visible: Self.laptop)
        #expect(Self.laptop.contains(frame))
    }

    @Test func laVentanaGuardadaEnOtroMonitorSeEncaja() {
        let saved = CGRect(x: 900, y: 500, width: 1800, height: 1000)
        #expect(PanelGeometry.fitted(saved, in: Self.laptop) == Self.laptop)
    }

    @Test func laVentanaQueYaCabeNoSeMueve() {
        let frame = CGRect(x: 771, y: 622, width: 960, height: 580)
        #expect(PanelGeometry.fitted(frame, in: Self.external) == frame)
    }

    /// Los selectores de la cabecera: ancho natural si cabe, encogen si no.
    @MainActor @Test func elSelectorEncogeSoloSiFaltaSitio() {
        let host = NSHostingController(rootView: ShrinkableWidth {
            Color.clear.frame(minWidth: 0, idealWidth: 300, maxWidth: .infinity).frame(height: 20)
        })
        #expect(host.sizeThatFits(in: CGSize(width: 1000, height: 20)).width == 300)
        #expect(host.sizeThatFits(in: CGSize(width: 120, height: 20)).width == 120)
    }
}
