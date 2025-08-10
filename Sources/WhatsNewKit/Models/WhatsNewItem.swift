//
//  WhatsNewItem.swift
//  WhatsNewKit
//
//  Created by Kuba on 8/10/25.
//

import SwiftUI

public struct WhatsNewItem: Identifiable, Hashable {
    public var id: String = UUID().uuidString
    public var symbol: String
    public var title: String
    public var subtitle: String
}
