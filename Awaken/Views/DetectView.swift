//
//  DetectView.swift
//  Awaken
//
//  检测页：单个圆角卡片承载全部 34 项检测，完成后点击进入名单
//

import SwiftUI

struct DetectView: View {

    @ObservedObject var engine: ScanEngine
    @ObservedObject private var l10n = L10n.shared

    @State private var didAutoScan = false
    @State private var showList = false
    @State private var summary: DeviceSummary?

    private var total: Int { DetectionLevel.a.checks(cascade: true).count }

    private var completedCount: Int {
        min(total, Int((engine.progress * Double(total)).rounded()))
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    scanCard
                    deviceCard
                    footerNote
                    MadeByFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 110)
            }
            .background(AwakenBackground())
            .navigationTitle(l10n.t("检测", "Detect"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showList) {
                ResultListView(engine: engine)
            }
            .onAppear {
                autoScanIfNeeded()
                if summary == nil { summary = DeviceSummary.current() }
            }
        }
        .awakenTabBarStyle()
    }

    // MARK: - 方形检测卡片

    private var scanCard: some View {
        Button {
            guard engine.report != nil, !engine.isScanning else { return }
            showList = true
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.11), Color.white.opacity(0.025)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .stroke(AwakenTheme.purpleSoft.opacity(0.35), lineWidth: 1.2)
                    )
                    .shadow(color: AwakenTheme.purple.opacity(0.28), radius: 26, x: 0, y: 10)

                cardContent
                    .padding(.horizontal, 22)
                    .padding(.vertical, 26)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 322)
        }
        .buttonStyle(.plain)
        .disabled(engine.isScanning || engine.report == nil)
    }

    @ViewBuilder
    private var cardContent: some View {
        if engine.isScanning {
            scanningContent
        } else if let report = engine.report {
            doneContent(report)
        } else {
            idleContent
        }
    }

    private var scanningContent: some View {
        VStack(spacing: 18) {
            Text(l10n.t("检测中…", "Scanning…"))
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text(engine.currentCheck.isEmpty ? l10n.t("准备中…", "Preparing…") : engine.currentCheck)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .animation(.easeInOut(duration: 0.2), value: engine.currentCheck)

            VStack(spacing: 9) {
                HStack {
                    Text(l10n.t("进度", "Progress"))
                        .font(.system(size: 11.5, design: .rounded))
                        .foregroundStyle(.white.opacity(0.4))
                    Spacer()
                    Text("\(Int(engine.progress * 100))%")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(AwakenTheme.purpleSoft)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.10))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [AwakenTheme.purple, AwakenTheme.purpleSoft],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(0, min(geo.size.width, geo.size.width * CGFloat(engine.progress))))
                            .animation(.easeInOut(duration: 0.25), value: engine.progress)
                    }
                }
                .frame(height: 8)

                HStack {
                    Text(l10n.t("共 \(total) 项 · C+B+A 全量", "\(total) items · C+B+A"))
                    Spacer()
                    Text("\(completedCount)/\(total)")
                }
                .font(.system(size: 10.5, design: .rounded))
                .foregroundStyle(.white.opacity(0.3))
            }
        }
    }

    private func doneContent(_ report: ScanReport) -> some View {
        VStack(spacing: 12) {
            Text(report.isJailbroken ? "😢" : "😋")
                .font(.system(size: 72))
                .shadow(
                    color: (report.isJailbroken ? AwakenTheme.red : AwakenTheme.green).opacity(0.45),
                    radius: 20, x: 0, y: 6
                )

            Text(report.isJailbroken
                 ? l10n.t("发现异常", "Anomalies found")
                 : l10n.t("完美的设备！", "Spotless device!"))
                .font(.system(size: 25, weight: .bold, design: .rounded))
                .foregroundStyle(report.isJailbroken ? AwakenTheme.red : Color.white)

            HStack(spacing: 8) {
                pill("\(report.passedCount) " + l10n.t("通过", "passed"), AwakenTheme.green)
                pill("\(report.triggeredCount) " + l10n.t("异常", "failed"), AwakenTheme.red)
                pill(String(format: "%.1fs", report.duration), .white.opacity(0.55))
            }

            Text(l10n.t("点击查看检测名单", "Tap to view all checks"))
                .font(.system(size: 11.5, design: .rounded))
                .foregroundStyle(.white.opacity(0.35))
                .padding(.top, 2)
        }
    }

    private var idleContent: some View {
        VStack(spacing: 12) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(AwakenTheme.purpleSoft)
            Text(l10n.t("准备开始检测", "Preparing to scan"))
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))
        }
    }

    private func pill(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(.system(size: 10.5, weight: .semibold, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.14)))
    }

    // MARK: - 设备信息

    private var deviceCard: some View {
        AwakenCard(padding: 16) {
            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 8) {
                    Image(systemName: "iphone")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AwakenTheme.purpleSoft)
                    Text(l10n.t("设备信息", "Device"))
                        .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.72))
                    Spacer()
                    Button {
                        summary = DeviceSummary.current()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.35))
                    }
                    .buttonStyle(.plain)
                }

                if let s = summary {
                    ForEach(s.rows.indices, id: \.self) { i in
                        let row = s.rows[i]
                        HStack(alignment: .top, spacing: 10) {
                            Text(row.key)
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.38))
                                .frame(width: 96, alignment: .leading)
                            Text(row.value)
                                .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.86))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                } else {
                    ProgressView()
                        .padding(.vertical, 10)
                }
            }
        }
    }

    private var footerNote: some View {
        Text(l10n.t("检测全程本地执行，不联网、不上传任何数据",
                    "Runs fully offline. No network, no upload."))
            .font(.system(size: 11.5, design: .rounded))
            .foregroundStyle(.white.opacity(0.28))
            .multilineTextAlignment(.center)
    }

    // MARK: - 自动检测

    private func autoScanIfNeeded() {
        guard !didAutoScan else { return }
        didAutoScan = true
        guard engine.report == nil, !engine.isScanning else { return }
        engine.scan(level: .a, cascade: true)
    }
}