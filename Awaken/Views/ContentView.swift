//
//  ContentView.swift
//  Awaken
//
//  主界面：底部三栏（检测 / 设置 / 关于），紫色渐变背景
//

import SwiftUI

struct ContentView: View {

    @StateObject private var engine = ScanEngine()
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        ZStack {
            AwakenBackground()

            TabView {
                DetectView(engine: engine)
                    .tabItem {
                        Label(l10n.t("检测", "Detect"), systemImage: "shield.lefthalf.filled")
                    }

                SettingsView()
                    .tabItem {
                        Label(l10n.t("设置", "Settings"), systemImage: "gearshape.fill")
                    }

                AboutView()
                    .tabItem {
                        Label(l10n.t("关于", "About"), systemImage: "info.circle.fill")
                    }
            }
            .tint(AwakenTheme.purpleSoft)
        }
        .preferredColorScheme(.dark)
    }
}