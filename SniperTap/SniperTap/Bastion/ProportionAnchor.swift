//
//  ProportionAnchor.swift
//  SniperTap
//

import UIKit

/// Handles proportional layout for varying screen dimensions
struct ProportionAnchor {

    static var screenBounds: CGRect {
        UIScreen.main.bounds
    }

    static var canvasWidth: CGFloat {
        screenBounds.width
    }

    static var canvasHeight: CGFloat {
        screenBounds.height
    }

    static var safeTopInset: CGFloat {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return 44 }
        return window.safeAreaInsets.top
    }

    static var safeBottomInset: CGFloat {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return 34 }
        return window.safeAreaInsets.bottom
    }

    // Tile dimension based on screen width
    static var tileMagnitude: CGFloat {
        let baseUnit = canvasWidth / 7.0
        return min(baseUnit, 72)
    }

    // Arena playfield region
    static var arenaOriginY: CGFloat {
        safeTopInset + canvasHeight * 0.14
    }

    static var arenaTerminalY: CGFloat {
        canvasHeight - safeBottomInset - canvasHeight * 0.16
    }

    static var arenaSpan: CGFloat {
        arenaTerminalY - arenaOriginY
    }

    // HUD region heights
    static var bannerStripHeight: CGFloat {
        canvasHeight * 0.08
    }

    static var ruleDisplayHeight: CGFloat {
        canvasHeight * 0.06
    }

    // Font scaling
    static func scaledFont(baseSize: CGFloat) -> CGFloat {
        let ratio = canvasWidth / 375.0
        return baseSize * min(ratio, 1.4)
    }

    // Generate random position within arena bounds with margin
    static func randomArenaPosition(margin: CGFloat = 0) -> CGPoint {
        let xRange = margin...(canvasWidth - margin)
        let yRange = arenaOriginY + margin...(arenaTerminalY - margin)
        let x = CGFloat.random(in: xRange)
        let y = CGFloat.random(in: yRange)
        return CGPoint(x: x, y: y)
    }
}
