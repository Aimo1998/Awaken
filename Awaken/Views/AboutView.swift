//
//  AboutView.swift
//  Awaken
//
//  关于页：图标、语言、作者、版本检查、Admin 入口
//

import SwiftUI
import UIKit

struct AboutView: View {

    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var vault = PrefsVault.shared

    @State private var showAdmin = false
    @State private var showLicense = false
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var checking = false

    private var version: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "?"
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    appIcon
                    appTitle
                    infoCard
                    if vault.active {
                        adminRow
                    }
                    MadeByFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 110)
            }
            .background(AwakenBackground())
            .navigationTitle(l10n.t("关于", "About"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .awakenTabBarStyle()
        .sheet(isPresented: $showLicense) {
            LicenseView()
        }
        .sheet(isPresented: $showAdmin) {
            NavigationStack {
                PrefsPanel()
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button(l10n.t("完成", "Done")) { showAdmin = false }
                        }
                    }
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 图标与名称

    private var appIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.62, green: 0.40, blue: 1.0),
                            Color(red: 0.34, green: 0.16, blue: 0.72)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 124, height: 124)
                .shadow(color: AwakenTheme.purple.opacity(0.5), radius: 24, x: 0, y: 10)

            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 58, weight: .semibold))
                .foregroundStyle(.white)
        }
        .padding(.top, 6)
    }

    private var appTitle: some View {
        VStack(spacing: 5) {
            Text("Awaken")
                .font(.system(size: 31, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(l10n.t("越狱环境检测", "Jailbreak Detection"))
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.45))
                .kerning(1.6)
        }
    }

    // MARK: - 信息列表

    private var infoCard: some View {
        VStack(spacing: 0) {
            Button {
                L10n.shared.lang = l10n.lang == .zh ? .en : .zh
            } label: {
                infoRow(icon: "globe",
                        title: l10n.t("语言", "Language"),
                        value: l10n.lang.title,
                        valueColor: AwakenTheme.purpleSoft)
            }
            .buttonStyle(.plain)

            separator

            Button {
                openAuthorGitHub()
            } label: {
                infoRow(icon: "link",
                        title: l10n.t("作者 GitHub", "Author GitHub"),
                        value: "@Aimo1998",
                        valueColor: AwakenTheme.purpleSoft,
                        showsChevron: true)
            }
            .buttonStyle(.plain)

            separator

            Button {
                checkVersion()
            } label: {
                infoRow(icon: "app.badge",
                        title: l10n.t("当前版本", "Version"),
                        value: checking ? l10n.t("检查中…", "Checking…") : version,
                        valueColor: .white.opacity(0.55),
                        showsChevron: !checking)
            }
            .buttonStyle(.plain)
            .disabled(checking)

            separator

            Button {
                showLicense = true
            } label: {
                infoRow(icon: "doc.text",
                        title: l10n.t("开源协议", "License"),
                        value: "MIT",
                        valueColor: .white.opacity(0.55),
                        showsChevron: true)
            }
            .buttonStyle(.plain)
        }
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.07), lineWidth: 1)
                )
        )
    }

    private var separator: some View {
        Rectangle()
            .fill(Color.white.opacity(0.06))
            .frame(height: 1)
            .padding(.leading, 46)
    }

    private func infoRow(icon: String,
                          title: String,
                          value: String,
                          valueColor: Color,
                          showsChevron: Bool = false) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
                .frame(width: 22)

            Text(title)
                .font(.system(size: 14.5, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))

            Spacer()

            Text(value)
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundStyle(valueColor)

            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.2))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }

    // MARK: - Admin

    private var adminRow: some View {
        Button {
            showAdmin = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "lock.open.fill")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AwakenTheme.green)

                Text("Admin")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))

                Spacer()

                Text(l10n.t("已激活", "Active"))
                    .font(.system(size: 10.5, design: .rounded))
                    .foregroundStyle(AwakenTheme.green.opacity(0.8))

                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.15))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.03))
            )
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
    }

    // MARK: - 动作

    private func openAuthorGitHub() {
        let candidates = ["github://Aimo1998", "github://"]
        for candidate in candidates {
            guard let url = URL(string: candidate),
                  UIApplication.shared.canOpenURL(url) else { continue }
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
            return
        }
        if let webURL = URL(string: "https://github.com/Aimo1998") {
            UIApplication.shared.open(webURL, options: [:], completionHandler: nil)
        }
    }

    private func checkVersion() {
        guard !checking else { return }
        checking = true

        let current = version
        guard let url = URL(string: "https://api.github.com/repos/Aimo1998/Aegis/releases/latest") else {
            checking = false
            return
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 12
        request.setValue("Awaken", forHTTPHeaderField: "User-Agent")

        URLSession.shared.dataTask(with: request) { data, _, error in
            var title = ""
            var message = ""

            if let data = data,
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let tag = obj["tag_name"] as? String {
                let remote = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
                if isNewer(remote, than: current) {
                    title = L10n.shared.t("发现新版本", "Update available")
                    message = L10n.shared.t("最新版本 \(remote)，当前 \(current)。",
                                            "Latest \(remote), current \(current).")
                } else {
                    title = L10n.shared.t("已是最新版本", "Up to date")
                    message = L10n.shared.t("当前 \(current) 已是最新。",
                                            "You are on the latest version \(current).")
                }
            } else {
                title = L10n.shared.t("检查失败", "Check failed")
                message = error?.localizedDescription
                    ?? L10n.shared.t("无法获取版本信息，请检查网络。", "Could not reach GitHub.")
            }

            DispatchQueue.main.async {
                checking = false
                alertTitle = title
                alertMessage = message
                showAlert = true
            }
        }.resume()
    }

    private func isNewer(_ remote: String, than local: String) -> Bool {
        let a = remote.split(separator: ".").map { Int($0) ?? 0 }
        let b = local.split(separator: ".").map { Int($0) ?? 0 }
        for i in 0..<max(a.count, b.count) {
            let x = i < a.count ? a[i] : 0
            let y = i < b.count ? b[i] : 0
            if x != y { return x > y }
        }
        return false
    }
}
