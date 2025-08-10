//
//  CardResultBuilder.swift
//  WhatsNewKit
//
//  Created by Kuba on 8/10/25.
//

import SwiftUI

@resultBuilder
struct CardResultBuilder {
    static func buildBlock(_ components: WhatsNewItem...) -> [WhatsNewItem] {
        return components
            .compactMap { $0 }
    }
}
