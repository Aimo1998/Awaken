//
//  ResultListView.swift
//  Awaken
//
//  检测名单：绿点通过 / 红点异常，点击展开详情与重测
//

import SwiftUI

struct ResultListView: View {

    @ObservedObject var engine: ScanEngine
    @ObservedObject private var l10n = L10n.shared

    @Environment(\.dismiss) private var dismiss
    @State private var expanded: Set<String> = []
    @State private var rerunningID: String?

    var body: some View {
        ScrollView(showsIndicators: false) {
            if let report = engine.report {
                VStack(spacing: 10) {
                    summaryCard(report)

                    ForEach(sorted(report.results)) { item in
                        row(item)
                    }

                    rescanButton
                    MadeByFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 120)
            } else {
                Text(l10n.t("没有可显示的检测结果", "No report available"))
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(.top, 80)
            }
        }
        .background(AwakenBackground())
        .navigationTitle(l10n.t("检测名单", "All checks"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
    }

    // MARK: - 汇总

    private func summaryCard(_ report: ScanReport) -> some View {
        HStack(spacing: 0) {
            cell("\(report.passedCount)", l10n.t("通过", "Passed"), AwakenTheme.green)
            divider
            cell("\(report.triggeredCount)", l10n.t("异常", "Failed"),
                 report.triggeredCount > 0 ? AwakenTheme.red : AwakenTheme.green)
            divider
            cell(String(format: "%.1fs", report.duration), l10n.t("耗时", "Time"), .white.opacity(0.75))
        }
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.07), lineWidth: 1)
                )
        )
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.08))
            .frame(width: 1, height: 26)
    }

    private func cell(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 21, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 单行

    private func row(_ item: CheckResult) -> some View {
        let isOpen = expanded.contains(item.id)

        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if isOpen {
                        expanded.remove(item.id)
                    } else {
                        expanded.insert(item.id)
                    }
                }
            } label: {
                HStack(alignment: .top, spacing: 11) {
                    Circle()
                        .fill(item.triggered ? AwakenTheme.red : AwakenTheme.green)
                        .frame(width: 8, height: 8)
                        .padding(.top, 6)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.localizedName)
                            .font(.system(size: 14.5, weight: .medium, design: .rounded))
                            .foregroundStyle(item.triggered
                                             ? Color(red: 1.0, green: 0.62, blue: 0.58)
                                             : Color.white.opacity(0.9))
                            .multilineTextAlignment(.leading)

                        if item.triggered, let ev = item.evidence, !isOpen {
                            Text(ev)
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.36))
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                    }

                    Spacer(minLength: 4)

                    Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.22))
                        .padding(.top, 3)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isOpen {
                VStack(alignment: .leading, spacing: 9) {
                    Text(item.localizedDetail)
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(.white.opacity(0.52))
                        .fixedSize(horizontal: false, vertical: true)

                    if !item.localizedBypass.isEmpty {
                        HStack(alignment: .top, spacing: 6) {
                            Text(l10n.t("绕过", "Bypass"))
                                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.35))
                            Text(item.localizedBypass)
                                .font(.system(size: 11.5, design: .rounded))
                                .foregroundStyle(Color(red: 0.62, green: 0.78, blue: 1.0).opacity(0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    if let ev = item.evidence {
                        HStack(alignment: .top, spacing: 6) {
                            Text(l10n.t("证据", "Evidence"))
                                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.35))
                            Text(ev)
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundStyle(AwakenTheme.amber)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    Button {
                        rerunningID = item.id
                        engine.rerun(id: item.id)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                            rerunningID = nil
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: rerunningID == item.id
                                  ? "arrow.triangle.2.circlepath" : "arrow.clockwise")
                                .font(.system(size: 11, weight: .semibold))
                            Text(rerunningID == item.id
                                 ? l10n.t("重测中…", "Testing…")
                                 : l10n.t("重测此项", "Re-test"))
                                .font(.system(size: 11.5, weight: .medium, design: .rounded))
                        }
                        .foregroundStyle(AwakenTheme.purpleSoft)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(AwakenTheme.purpleSoft.opacity(0.12)))
                    }
                    .buttonStyle(.plain)
                    .disabled(rerunningID != nil)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 13)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(item.triggered ? 0.065 : 0.035))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(item.triggered
                                ? AwakenTheme.red.opacity(0.28)
                                : Color.white.opacity(0.05),
                                lineWidth: 1)
                )
        )
    }

    // MARK: - 重扫

    private var rescanButton: some View {
        Button {
            engine.scan(level: .a, cascade: true)
            dismiss()
        } label: {
            HStack(spacing: 9) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 15, weight: .semibold))
                Text(l10n.t("重新检测", "Rescan"))
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
    }

    private func sorted(_ items: [CheckResult]) -> [CheckResult] {
        items.enumerated()
            .sorted { a, b in
                if a.element.triggered != b.element.triggered {
                    return a.element.triggered
                }
                return a.offset < b.offset
            }
            .map { $0.element }
    }
}