//
//  WhatsNewView.swift
//  WhatsNewKit
//
//  Created by Kuba on 8/10/25.
//

import SwiftUI

public struct WhatsNewView<Icon: View, Footer: View>: View {
    var tint: Color
    var title: String
    var fontDesign: Font.Design
    var icon: Icon
    var items: [WhatsNewItem]
    var footer: Footer
    var onContinue: () -> Void
    
    public init(
        tint: Color,
        title: String,
        fontDesign: Font.Design = .default,
        @ViewBuilder icon: @escaping () -> Icon,
        @CardResultBuilder items: @escaping () -> [WhatsNewItem],
        @ViewBuilder footer: @escaping () -> Footer,
        onContinue: @escaping () -> Void
    ) {
        self.tint = tint
        self.title = title
        self.fontDesign = fontDesign
        self.icon = icon()
        self.items = items()
        self.footer = footer()
        self.onContinue = onContinue
        
        self._animateCards = .init(initialValue: Array(repeating: false, count: self.items.count))
    }
    
    @State private var animateIcon: Bool = false
    @State private var animateTitle: Bool = false
    @State private var animateCards: [Bool]
    @State private var animateFooter: Bool = false
    
    public var body: some View {
        VStack(spacing: 0) {
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 20) {
                    icon
                        .frame(maxWidth: .infinity)
                        .blurSlide(animateIcon)
                    
                    Text(title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .fontDesign(fontDesign)
                        .blurSlide(animateTitle)
                    
                    cardsView()
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            
            VStack(spacing: 0) {
                footer
                
                Button(action: onContinue) {
                    Text("Continue")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .fontDesign(fontDesign)
                        .frame(maxWidth: .infinity)
                    #if os(macOS)
                        .padding(.vertical, 8)
                    #else
                        .padding(.vertical, 4)
                    #endif
                }
                .tint(tint)
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .padding(.bottom, 10)
            }
            .blurSlide(animateFooter)
        }
        .frame(maxWidth: 330)
        .interactiveDismissDisabled()
        .allowsHitTesting(animateFooter)
        .task {
            guard !animateIcon else { return }
            
            await delayedAnimation(0.35) {
                animateIcon = true
            }
            
            await delayedAnimation(0.2) {
                animateTitle = true
            }
            
            try? await Task.sleep(for: .seconds(0.2))
            
            for index in animateCards.indices {
                let delay = Double(index) * 0.1
                await delayedAnimation(delay) {
                    animateCards[index] = true
                }
            }
            
            await delayedAnimation(0.2) {
                animateFooter = true
            }
        }
        .setupWhatsNew()
    }
    
    @ViewBuilder
    func cardsView() -> some View {
        Group {
            ForEach(items.indices, id: \.self) { index in
                let card = items[index]
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: card.symbol)
                        .font(.title2)
                        .foregroundStyle(tint)
                        .symbolVariant(.fill)
                        .frame(width: 44)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(card.title)
                            .font(.title3)
                            .fontWeight(.medium)
                            .lineLimit(1)
                            .fontDesign(fontDesign)
                        
                        Text(card.subtitle)
                            .lineLimit(2)
                    }
                }
                .blurSlide(animateCards[index])
            }
        }
    }
    
    func delayedAnimation(_ delay: Double, action: @escaping () -> Void) async {
        try? await Task.sleep(for: .seconds(delay))
        
        withAnimation(.smooth) {
            action()
        }
    }
}
