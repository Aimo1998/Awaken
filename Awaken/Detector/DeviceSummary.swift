//
//  DeviceSummary.swift
//  Awaken
//
//  检测页下方的设备信息摘要
//

import Foundation
import UIKit
import Darwin
import LocalAuthentication
import DeviceCheck

struct DeviceSummary {

    let machine: String
    let marketingName: String
    let deviceName: String
    let systemVersion: String
    let build: String
    let memory: String
    let cores: String
    let storage: String
    let screen: String
    let locale: String
    let timezone: String
    let bootTime: String
    let imageCount: Int
    let mountCount: Int
    let processCount: Int
    let rwxPages: Int
    let csflags: String
    let biometry: String
    let appAttest: Bool
    let appVersion: String

    var rows: [(key: String, value: String)] {
        [
            (L10n.shared.t("机型", "Model"), "\(marketingName) (\(machine))"),
            (L10n.shared.t("设备名称", "Name"), deviceName),
            (L10n.shared.t("系统", "System"), "iOS \(systemVersion) (\(build))"),
            (L10n.shared.t("架构", "Arch"), machine),
            (L10n.shared.t("内存", "Memory"), memory),
            (L10n.shared.t("核心", "Cores"), cores),
            (L10n.shared.t("存储", "Storage"), storage),
            (L10n.shared.t("分辨率", "Screen"), screen),
            (L10n.shared.t("区域 / 语言", "Region / Lang"), locale),
            (L10n.shared.t("时区", "Time zone"), timezone),
            (L10n.shared.t("启动时间", "Booted"), bootTime),
            (L10n.shared.t("已加载映像", "Images"), "\(imageCount)"),
            (L10n.shared.t("挂载点", "Mounts"), "\(mountCount)"),
            (L10n.shared.t("进程数", "Processes"), "\(processCount)"),
            (L10n.shared.t("RWX 页", "RWX pages"), "\(rwxPages)"),
            ("csflags", csflags),
            (L10n.shared.t("生物识别", "Biometry"), biometry),
            ("App Attest", appAttest ? L10n.shared.t("支持", "Supported") : L10n.shared.t("不支持", "Unsupported")),
            (L10n.shared.t("App 版本", "App version"), appVersion)
        ]
    }

    static func current() -> DeviceSummary {
        let machine = deviceSysctlString("hw.machine") ?? "—"
        let build = deviceSysctlString("kern.osversion") ?? "—"
        let cores = deviceSysctlString("hw.ncpu") ?? "—"

        var memoryText = "—"
        if let mem = deviceSysctlInt("hw.memsize"), mem > 0 {
            memoryText = ByteCountFormatter.string(fromByteCount: mem, countStyle: .memory)
        }

        var flags: UInt32 = 0
        let ret = withUnsafeMutablePointer(to: &flags) { p -> Int32 in
            awaken_csops(UInt32(getpid()), 0, UnsafeMutableRawPointer(p), 4)
        }
        let cs = ret == 0
            ? "0x" + String(flags, radix: 16).uppercased()
            : L10n.shared.t("读取失败", "unavailable")

        let ctx = LAContext()
        _ = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        let bio: String
        switch ctx.biometryType {
        case .faceID:  bio = "Face ID"
        case .touchID: bio = "Touch ID"
        case .none:    bio = L10n.shared.t("无", "None")
        @unknown default: bio = L10n.shared.t("未知", "Unknown")
        }

        let locale = Locale.current
        let region = locale.regionCode ?? "—"
        let lang = locale.languageCode ?? "—"

        let screen = UIScreen.main
        let screenText = "\(Int(screen.nativeBounds.width))×\(Int(screen.nativeBounds.height)) @\(String(format: "%.0f", screen.scale))x"

        var storageText = "—"
        if let attrs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()),
           let total = (attrs[.systemSize] as? NSNumber)?.int64Value,
           let free = (attrs[.systemFreeSize] as? NSNumber)?.int64Value {
            let t = ByteCountFormatter.string(fromByteCount: total, countStyle: .file)
            let f = ByteCountFormatter.string(fromByteCount: free, countStyle: .file)
            storageText = "\(f) / \(t)"
        }

        let version = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "?"

        return DeviceSummary(
            machine: machine,
            marketingName: marketingName(for: machine),
            deviceName: UIDevice.current.name,
            systemVersion: UIDevice.current.systemVersion,
            build: build,
            memory: memoryText,
            cores: cores,
            storage: storageText,
            screen: screenText,
            locale: "\(region) / \(lang)",
            timezone: TimeZone.current.identifier,
            bootTime: bootTimeText(),
            imageCount: Int(awaken_dyld_image_count()),
            mountCount: awakenFetchMounts()?.count ?? 0,
            processCount: awakenFetchProcesses()?.count ?? 0,
            rwxPages: Int(awaken_count_rwx_regions()),
            csflags: cs,
            biometry: bio,
            appAttest: DCAppAttestService.shared.isSupported,
            appVersion: version
        )
    }

    // MARK: - 私有

    private static func deviceSysctlString(_ name: String) -> String? {
        var size = 0
        guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else { return nil }
        var buf = [CChar](repeating: 0, count: size)
        guard sysctlbyname(name, &buf, &size, nil, 0) == 0 else { return nil }
        let s = String(cString: buf)
        return s.isEmpty ? nil : s
    }

    private static func deviceSysctlInt(_ name: String) -> Int64? {
        var value: Int64 = 0
        var size = MemoryLayout<Int64>.size
        guard sysctlbyname(name, &value, &size, nil, 0) == 0 else { return nil }
        return value
    }

    private static func bootTimeText() -> String {
        var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
        var tv = timeval()
        var len = MemoryLayout<timeval>.size
        guard sysctl(&mib, 2, &tv, &len, nil, 0) == 0, tv.tv_sec > 0 else { return "—" }

        let date = Date(timeIntervalSince1970: TimeInterval(tv.tv_sec))
        let f = DateFormatter()
        f.dateFormat = "MM-dd HH:mm"
        return f.string(from: date)
    }

    private static func marketingName(for identifier: String) -> String {
        let map: [String: String] = [
            "iPhone10,3": "iPhone X", "iPhone10,6": "iPhone X",
            "iPhone11,2": "iPhone XS", "iPhone11,4": "iPhone XS Max",
            "iPhone11,6": "iPhone XS Max", "iPhone11,8": "iPhone XR",
            "iPhone12,1": "iPhone 11", "iPhone12,3": "iPhone 11 Pro",
            "iPhone12,5": "iPhone 11 Pro Max", "iPhone12,8": "iPhone SE 2",
            "iPhone13,1": "iPhone 12 mini", "iPhone13,2": "iPhone 12",
            "iPhone13,3": "iPhone 12 Pro", "iPhone13,4": "iPhone 12 Pro Max",
            "iPhone14,2": "iPhone 13 Pro", "iPhone14,3": "iPhone 13 Pro Max",
            "iPhone14,4": "iPhone 13 mini", "iPhone14,5": "iPhone 13",
            "iPhone14,6": "iPhone SE 3", "iPhone14,7": "iPhone 14",
            "iPhone14,8": "iPhone 14 Plus", "iPhone15,2": "iPhone 14 Pro",
            "iPhone15,3": "iPhone 14 Pro Max", "iPhone15,4": "iPhone 15",
            "iPhone15,5": "iPhone 15 Plus", "iPhone16,1": "iPhone 15 Pro",
            "iPhone16,2": "iPhone 15 Pro Max", "iPhone17,1": "iPhone 16 Pro",
            "iPhone17,2": "iPhone 16 Pro Max", "iPhone17,3": "iPhone 16",
            "iPhone17,4": "iPhone 16 Plus", "iPhone17,5": "iPhone 16e"
        ]
        if let name = map[identifier] { return name }
        if identifier.hasPrefix("iPad") { return "iPad" }
        return identifier
    }
}