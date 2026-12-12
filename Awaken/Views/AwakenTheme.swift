//
//  AwakenTheme.swift
//  Awaken
//
//  UI 主题：紫色渐变背景 + 圆角卡片样式
//

import SwiftUI
import UIKit

enum AwakenTheme {

    static let purple = Color(red: 0.55, green: 0.30, blue: 0.95)
    static let purpleSoft = Color(red: 0.70, green: 0.52, blue: 1.00)
    static let purpleDeep = Color(red: 0.30, green: 0.12, blue: 0.58)

    static let green = Color(red: 0.30, green: 0.86, blue: 0.52)
    static let red = Color(red: 1.00, green: 0.42, blue: 0.46)
    static let amber = Color(red: 1.00, green: 0.76, blue: 0.36)

    static let cardFill = Color.white.opacity(0.055)
    static let cardStroke = Color.white.opacity(0.09)

    static let cardRadius: CGFloat = 26
}

/// 自下而上：紫色 → 深紫 → 黑
struct AwakenBackground: View {
    var body: some View {
        LinearGradient(
            stops: [
                .init(color: AwakenTheme.purpleDeep, location: 0.0),
                .init(color: Color(red: 0.26, green: 0.09, blue: 0.48), location: 0.24),
                .init(color: Color(red: 0.13, green: 0.04, blue: 0.26), location: 0.56),
                .init(color: Color(red: 0.04, green: 0.01, blue: 0.09), location: 0.80),
                .init(color: .black, location: 1.0)
            ],
            startPoint: .bottom,
            endPoint: .top
        )
        .ignoresSafeArea()
    }
}

/// 统一的圆角卡片容器
struct AwakenCard<Content: View>: View {
    var padding: CGFloat
    var content: Content

    init(padding: CGFloat = 18, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AwakenTheme.cardRadius, style: .continuous)
                    .fill(AwakenTheme.cardFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: AwakenTheme.cardRadius, style: .continuous)
                            .stroke(AwakenTheme.cardStroke, lineWidth: 1)
                    )
            )
    }
}

extension View {
    /// 隐藏 TabView 自带的不透明底，让紫色渐变透上来
    func awakenTabBarStyle() -> some View {
        self
            .toolbarBackground(.hidden, for: .tabBar)
    }
}