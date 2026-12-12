//
//  SettingsView.swift
//  Awaken
//
//  设置页：注入库 / 历史 / 红队自测 / 对比
//

import SwiftUI

struct SettingsView: View {

    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    NavigationLink {
                        DylibListView()
                    } label: {
                        row(icon: "square.stack.3d.up.fill",
                            tint: Color(red: 0.45, green: 0.70, blue: 1.0),
                            title: l10n.t("注入库", "Injected Images"),
                            subtitle: l10n.t("已加载动态库清单", "Loaded dylib list"))
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        HistoryView()
                    } label: {
                        row(icon: "clock.arrow.circlepath",
                            tint: Color(red: 0.66, green: 0.52, blue: 1.0),
                            title: l10n.t("历史", "History"),
                            subtitle: l10n.t("扫描记录与变化对比", "Scan history & diff"))
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        RedTeamView()
                    } label: {
                        row(icon: "testtube.2",
                            tint: Color(red: 1.0, green: 0.62, blue: 0.42),
                            title: l10n.t("红队自测", "Red Team"),
                            subtitle: l10n.t("验证检测器灵敏度", "Validate detectors"))
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        CompareView()
                    } label: {
                        row(icon: "rectangle.split.2x1.fill",
                            tint: Color(red: 0.42, green: 0.86, blue: 0.66),
                            title: l10n.t("对比", "Compare"),
                            subtitle: l10n.t("两台设备报告对比", "Compare two reports"))
                    }
                    .buttonStyle(.plain)

                    MadeByFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 110)
            }
            .background(AwakenBackground())
            .navigationTitle(l10n.t("设置", "Settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .awakenTabBarStyle()
    }

    private func row(icon: String, tint: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(tint.opacity(0.14))
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(.white.opacity(0.35))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white.opacity(0.22))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.045))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
    }
}