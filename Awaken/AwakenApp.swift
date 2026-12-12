//
//  AwakenApp.swift
//  Awaken
//
//  应用入口：配置透明 TabBar，让紫色渐变透上来
//

import SwiftUI
import UIKit

@main
struct AwakenApp: App {

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        appearance.backgroundColor = UIColor(red: 0.05, green: 0.02, blue: 0.10, alpha: 0.55)

        let item = appearance.stackedLayoutAppearance
        let idle = UIColor.white.withAlphaComponent(0.35)
        let active = UIColor(red: 0.70, green: 0.52, blue: 1.0, alpha: 1.0)

        item.normal.iconColor = idle
        item.normal.titleTextAttributes = [.foregroundColor: idle]
        item.selected.iconColor = active
        item.selected.titleTextAttributes = [.foregroundColor: active]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}