//
//  FontAwesome.swift
//  Bosnia Road Traffic
//
//  Font Awesome Free 6 (Solid) icons. Font license: Resources/Fonts/FontAwesome-LICENSE.txt
//

import CoreText
import SwiftUI

enum FontAwesome {

    static let fontName = "FontAwesome6Free-Solid"

    /// Registers the bundled font. Call once at launch.
    static func register() {
        let name = "FontAwesome6Free-Solid-900"
        guard let url = Bundle.main.url(forResource: name, withExtension: "otf")
            ?? Bundle.main.url(forResource: name, withExtension: "otf", subdirectory: "Fonts")
        else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
}

enum FAIcon: String {
    case reload = "\u{f2f9}"    // rotate-right
    case map = "\u{f279}"       // map
    case report = "\u{f0a1}"    // bullhorn
    case filter = "\u{f1de}"    // sliders
    case info = "\u{f05a}"      // circle-info
    case flag = "\u{f024}"      // flag
}

/// Shows a Font Awesome icon. Scales with Dynamic Type.
struct FAIconView: View {
    let icon: FAIcon
    var size: CGFloat = 18

    var body: some View {
        Text(verbatim: icon.rawValue)
            .font(.custom(FontAwesome.fontName, size: size, relativeTo: .body))
            .accessibilityHidden(true)
    }
}
