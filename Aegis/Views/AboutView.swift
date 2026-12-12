//
//  AboutView.swift
//  Aegis
//
//  关于页：图标、语言、作者、版本检查、Admin 入口
//

import SwiftUI
import UIKit

struct AboutView: View {

    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var vault = PrefsVault.shared

    @State private var showLogin = false
    @State private var showAdmin = false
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
                    adminRow
                    MadeByFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 110)
            }
            .background(AegisBackground())
            .navigationTitle(l10n.t("关于", "About"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .aegisTabBarStyle()
        .sheet(isPresented: $showLogin) {
            AdminLoginView()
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
                .shadow(color: AegisTheme.purple.opacity(0.5), radius: 24, x: 0, y: 10)

            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 58, weight: .semibold))
                .foregroundStyle(.white)
        }
        .padding(.top, 6)
    }

    private var appTitle: some View {
        VStack(spacing: 5) {
            Text("Aegis")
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
                        valueColor: AegisTheme.purpleSoft)
            }
            .buttonStyle(.plain)

            separator

            Button {
                openAuthorGitHub()
            } label: {
                infoRow(icon: "link",
                        title: l10n.t("作者 GitHub", "Author GitHub"),
                        value: "@Aimo1998",
                        valueColor: AegisTheme.purpleSoft,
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
            if vault.active {
                showAdmin = true
            } else {
                showLogin = true
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: vault.active ? "lock.open.fill" : "lock.fill")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(vault.active ? AegisTheme.green : .white.opacity(0.22))

                Text("Admin")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(vault.active ? .white.opacity(0.75) : .white.opacity(0.28))

                Spacer()

                Text(vault.active ? l10n.t("已激活", "Active") : l10n.t("未激活", "Inactive"))
                    .font(.system(size: 10.5, design: .rounded))
                    .foregroundStyle(vault.active ? AegisTheme.green.opacity(0.8) : .white.opacity(0.22))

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
        request.setValue("Aegis", forHTTPHeaderField: "User-Agent")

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

// MARK: - Admin 登录

struct AdminLoginView: View {

    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var vault = PrefsVault.shared

    @Environment(\.dismiss) private var dismiss
    @State private var phrase = ""
    @State private var key = ""
    @State private var message: String?

    var body: some View {
        NavigationStack {
            ZStack {
                AegisBackground()

                VStack(alignment: .leading, spacing: 14) {
                    Text(l10n.t("Admin 激活", "Admin activation"))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text(l10n.t("输入激活短语与密钥。", "Enter the activation phrase and key."))
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(.white.opacity(0.4))

                    field(l10n.t("激活短语", "Phrase"), text: $phrase, secure: false)
                    field(l10n.t("密钥", "Key"), text: $key, secure: true)

                    if let message = message {
                        Text(message)
                            .font(.system(size: 12, design: .rounded))
                            .foregroundStyle(AegisTheme.red)
                    }

                    Button {
                        activate()
                    } label: {
                        Text(l10n.t("激活", "Activate"))
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(AegisTheme.purple.opacity(0.7))
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)

                    Spacer()
                }
                .padding(22)
            }
            .navigationTitle("Admin")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l10n.t("关闭", "Close")) { dismiss() }
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func field(_ placeholder: String, text: Binding<String>, secure: Bool) -> some View {
        Group {
            if secure {
                SecureField(placeholder, text: text)
            } else {
                TextField(placeholder, text: text)
            }
        }
        .textFieldStyle(.plain)
        .font(.system(size: 14, design: .monospaced))
        .foregroundStyle(.white)
        .padding(.horizontal, 13)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.09), lineWidth: 1)
                )
        )
        .autocorrectionDisabled(true)
        .textInputAutocapitalization(.never)
    }

    private func activate() {
        switch vault.evaluate(phrase, key) {
        case .opened, .closed:
            dismiss()
        case .badKey:
            message = l10n.t("密钥不正确", "Invalid key")
        case .unknown:
            message = l10n.t("激活短语不正确", "Invalid phrase")
        }
    }
}