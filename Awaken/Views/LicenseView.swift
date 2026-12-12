//
//  LicenseView.swift
//  Awaken
//
//  开源协议：MIT License 全文
//

import SwiftUI

struct LicenseView: View {

    @ObservedObject private var l10n = L10n.shared
    @Environment(\.dismiss) private var dismiss

    private let mit = """
    MIT License

    Copyright (c) 2026 Aimo1998

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.
    """

    var body: some View {
        NavigationStack {
            ZStack {
                AwakenBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(AwakenTheme.green)
                            Text("MIT License")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.85))
                            Spacer()
                        }

                        Text(mit)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.72))
                            .lineSpacing(3.5)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Text("https://github.com/Aimo1998/Awaken")
                            .font(.system(size: 10.5, design: .monospaced))
                            .foregroundStyle(AwakenTheme.purpleSoft.opacity(0.7))
                    }
                    .padding(20)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle(l10n.t("开源协议", "License"))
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
}