Awaken

[切换中文] (README_CN.md)

A purely local iOS jailbreak environment detection app. Three tabs at the bottom; scans automatically on launch, running all 38 checks in one pass, covering everything from traditional rooted jailbreaks to RootHide-level advanced hiding.

Makes no network requests and uploads no data, except for "Check for Updates."

---

Features

· Device info card: model, device name, OS, architecture, memory, cores, storage, resolution, region/language, time zone, boot time, image count, mount points, process count, RWX pages, csflags, biometrics, App Attest, app version
· Three-tier escalation: Level C quickly identifies traditional jailbreaks; Level B targets rootless (/var/jb) and injection frameworks; Level A specifically counters RootHide-style "process-level isolation + hook camouflage"
· API cross-validation: the same semantics go through two paths — libc and raw syscall — and any inconsistent result exposes hooking
· Timing attack detection: samples with mach_absolute_time; return values can be forged, but timing cannot
· IMP provenance validation: takes the IMP of key selectors and reverse-looks it up via dladdr to determine whether the method has been redirected to a dylib under a jailbreak path
· Image origin whitelist: injected libraries must reside in system directories, preboot, or the app container; anything in a writable directory is exposed
· Mach-O segment self-check: directly parses __TEXT permissions and the LC_MAIN entry, bypassing dyld APIs
· Zero third-party dependencies: pure SwiftUI + Darwin + DeviceCheck
· Report export: plain text / JSON / summary formats; tap to copy to clipboard and bring up the system share sheet
· Bilingual Chinese/English: names, principles, and bypass notes for all 38 checks are fully bilingual; switch at runtime without restarting
· System info diagnostics page: lists raw return values from all underlying sources the checks rely on (sysctl / csops / lstat-vs-syscall / mount table / process table)
· All low-level work goes through a C shim: fork / ptrace / _dyld_* / getfsstat are marked unavailable in Swift or have signatures hard to align, so they are uniformly wrapped by AwakenShim.c

---

Detection Matrix

ID Check Implementation Notes
C1 Filesystem blacklist lstat + FileManager double-check 48 characteristic paths (Cydia / Sileo / ssh / apt / Substrate / /var/jb, etc.)
C2 URL Scheme probing canOpenURL checks 9 schemes such as cydia / sileo / filza / zbra / trollstore
C3 Sandbox escape and process creation Writes probes to /private, /var/jb, /usr/lib; creates a child process via syscall(SYS_fork)
C4 Environment variable audit 8 variables including DYLD_INSERT_LIBRARIES / DYLD_FRAMEWORK_PATH, checking for non-system paths
C5 Simulator and hardware fingerprint TARGET_OS_SIMULATOR + hw.machine + biometric hardware presence
C6 Region and system consistency Region code validity, contradictory region/language combinations, time zone matching
C7 Parent process chain validation getppid() should be launchd; parent being debugserver / jailbreakd / frida is anomalous
B1 Rootless path probing Raw SYS_lstat probes 10 rootless mount points + getfsstat mount table scan
B2 Injection framework scan _dyld_image_count traversal matching 16 signatures such as ElleKit / MobileSubstrate / Substitute / libhooker / systemhook / TweakLoader
B3 UI tampering detection Takes IMPs of 8 key selectors such as UIApplication / UIView / UISwitch / UIWindow, and uses dladdr to trace the source image
B4 Debugging and anti-injection sysctl P_TRACED + Frida ports + gum_* symbols; does not call PT_DENY_ATTACH (which would change its own debug state)
B5 RWX memory segments vm_region_64 traversal to pick out W+X pages not belonging to any loaded image
B6 Process chain detection sysctl KERN_PROC_ALL pulls the full process table and matches 19 signatures such as jailbreakd / linjector / frida-server / dropbear
B7 Symbolic link residue lstat (no follow) checks whether /var/jb, /.jbroot, etc. are symbolic links, and readlink reads the target
B8 Permission anomaly detection Takes errno per path, distinguishing "does not exist (ENOENT)" from "exists but denied (EACCES/EPERM)"
B9 Scheme declaration self-check Checks whether LSApplicationQueriesSchemes covers 10 jailbreak schemes, marking C2's blind spots
B10 Binary encryption status Reads cryptid from LC_ENCRYPTION_INFO_64; 1 = App Store distribution, 0 = self-signed / enterprise-signed / TrollStore
B11 Dynamic library count baseline Counts loaded images; >700 indicates bulk injection, <90 indicates a trimmed environment
B12 Local service ports Scans 22 / 1337 / 4444 / 8080 / 9090 / 31337 / 27042-27044
B13 Injection filtering inconsistency Mount table has /var/jb, but dyld has no ellekit/substrate
B14 Bypass tweak signatures Matches 14 signatures such as noJailbreak / Shadow / Choicy / HBIDHook / Liberty / vnodebypass / A-Bypass / FlyJB
B15 Image origin whitelist Loaded images must be in system directories, preboot, or the app container; dylibs under /Library, /var/mobile, /tmp, /var/jb are all suspicious
B16 Jailbreak daemon files Enumerates LaunchDaemons / LaunchAgents and matches filenames such as cydia, substrate, ellekit, dopamine
A1 API cross-validation Compares lstat (libc) vs SYS_lstat (raw syscall) return values / inode / file type, plus a third cross-check with FileManager
A2 Code signing and TrustCache csops(CS_OPS_STATUS) reads csflags; checks whether CS_VALID is set and whether CS_HARD/CS_KILL have been stripped
A3 Kernel state probing kern.bootargs checks amfi_get_out_of_my_way / cs_enforcement_disable; getfsstat checks for anomalous mounts
A4 Timing attack detection mach_absolute_time samples 400 times per path; jailbreak paths taking >6x or <0.10x are flagged suspicious
A5 Anti-tampering and pointer integrity Whether key API function addresses still lie within legitimate images (inline hooking / PAC forgery), cross-validated with dladdr
A6 App Attest integrity DCAppAttestService.generateKey; skipped when entitlement is absent
A7 Mount point depth analysis getfsstat + statfs check root filesystem writability, /System/Library mount flags, and abnormal total mount count
A8 Image path consistency Resolves the same image separately via _dyld_get_image_name and dladdr and compares whether paths diverge
A9 csops integrity Calls csops(CS_OPS_STATUS) 3 times in a row; unstable return values indicate hooking; CS_VALID must be set
A10 Mach-O self-check Bypasses _dyld_* and directly parses LC_LOAD_DYLIB in the main binary's load commands, cross-checking against the dyld view
A11 Entitlements validation SecTask reads application-identifier / get-task-allow / platform-application
A12 Tweak list integrity TweakInject directory exists but zero tweaks are loaded
A13 RootHide path entropy Computes Shannon entropy for mount points containing jb; >4.3 indicates randomized naming
A14 Rootful path residue Parses LC_LOAD_DYLIB of each dylib to find old paths such as /Library/MobileSubstrate
A15 Main binary segment and entry validation Parses __TEXT initprot/maxprot and the LC_MAIN entry offset to detect writable code segments or out-of-range entries

Settings

Entry Content
Injected Libraries Enumerates all loaded dylibs, classifies them into 6 categories by origin, with jailbreak injections highlighted in red at the top
History Automatically archives each scan (up to 60), can compare with the previous record of the same level, marking newly failed / recovered items
Red Team Self-Test Actively replaces its own IMP to verify B3 sensitivity; counts injected library visibility
Compare Paste reports from two devices and compare item by item to find each one's unique failures

---

Installation

Method 1: deb (jailbroken devices, recommended)

```bash
dpkg -i Awaken.deb
```

postinst automatically performs:

```bash
ldid -S /var/jb/Applications/Awaken.app/Awaken   # ad-hoc signing
chown -R root:wheel /var/jb/Applications/Awaken.app
uicache -p /var/jb/Applications/Awaken.app      # refresh icon
```

Uninstall:

```bash
dpkg -r com.awaken.detector
```

Method 2: ipa (TrollStore / self-signing)

```bash
unzip -o Awaken.ipa -d /tmp/awaken
cp -R /tmp/awaken/Payload/Awaken.app /var/jb/Applications/
chown -R root:wheel /var/jb/Applications/Awaken.app
ldid -S /var/jb/Applications/Awaken.app/Awaken
uicache -p /var/jb/Applications/Awaken.app
```

Or simply hand the ipa to TrollStore.

An unsigned ipa will fail when tapping "Install" in the system installer — this is normal, as iOS only accepts signed apps.

---

Report Export

There are three buttons at the bottom of the list page; tapping them immediately writes to the clipboard and brings up the system share sheet:

Format Content
Full report Time / device / OS / level / risk score / each item's ID, name, weight, evidence, principle, bypass
JSON Structured data, one entry per check in the items array, suitable for programmatic processing
Summary Condensed version listing only failed items and evidence, suitable for pasting into chat

---

Single-Item Retest

Expand any ❌ item and there is a "Retest this item" button at the bottom. It reruns only the current item, updating the report in place and recalculating the score without a full rescan.

Suitable scenario: after changing the environment (disabling Frida, uninstalling a tweak), you want to confirm the change in a particular item without waiting for all 38 checks to finish.

---

Risk Scoring

The 38 checks each have a weight (totaling 552 points); hit weights are proportionally converted into a 0–100 risk score:

Score Level Meaning
0 Safe No items hit
1–25 Low risk Only basic signatures hit (e.g., residual file paths)
26–50 Medium risk Injection or debugging traces present
51–75 High risk Multiple deep checks hit simultaneously
76–100 Extremely high risk Underlying state comprehensively inconsistent, typical RootHide signatures

ID Weight ID Weight ID Weight
C1 8 B1 12 A1 25
C2 6 B2 15 A2 20
C3 15 B3 18 A3 15
C4 10 B4 12 A4 22
C5 5 B5 15 A5 25
C6 6 B6 10 A6 10
C7 8 B7 12 A7 20
— — B8 15 A8 22
— — B9 1 A9 18
— — B10 1 A10 24
— — B11 8 A11 22
— — B12 10 A12 20
— — B13 14 A13 24
— — B14 12 A14 22
— — B15 18 A15 20
— — B16 12 — —

The verdict still follows "any hit = 😢"; scoring is only used to express severity.

---

Bypass Notes

After expanding each ❌ item, in addition to the principle and evidence, a Bypass line is shown — explaining what it usually takes to fool that class of detection:

```
❌ API cross-validation check failed
   Principle  The same path is queried separately via lstat and SYS_lstat, comparing return values / inode / type...
   Bypass     Must hook both libc and the raw syscall with completely consistent results, very easy to expose
   Evidence   /var/jb: lstat=0 raw=0, inode/type mismatch
```

At a glance you can tell which items are "hard checks" (e.g., A5 requires fully forging the pointer chain) and which are merely "soft signatures" (e.g., C2 disappears once the tool app is uninstalled).

---

Known Limitations

1. A6 App Attest requires the com.apple.developer.devicecheck.appattest-environment entitlement from a paid developer account; this item is automatically skipped in free-signing environments
2. C2 URL Scheme must be declared in Info.plist under LSApplicationQueriesSchemes, otherwise canOpenURL is always false
3. A4 Timing attack depends on device load and may produce false positives under high load; the 6x / 0.10x thresholds can be adjusted for the actual environment
4. C7 Parent process is debugserver when debugging in Xcode and will hit; this is expected behavior
5. B15 Image whitelist will hit enterprise frameworks placed under /Library, which is expected for injection into a writable directory
6. B10 Encryption status only reflects the distribution method; TrollStore / self-signed installs always have cryptid=0, so its weight is only 1
7. Detection results are for reference only; a single anomaly does not necessarily mean the environment has been compromised — judge based on the overall number of hits

---

Directory Structure

```
Awaken/
├── project.yml                      # XcodeGen project definition
├── build.sh                         # Local one-click build
├── codemagic.yaml                   # Codemagic CI (produces deb + ipa)
├── .github/workflows/build-ipa.yml  # GitHub Actions
├── LICENSE                          # MIT
└── Awaken/
    ├── AwakenApp.swift              # Entry point + transparent TabBar appearance
    ├── Info.plist                   # Includes LSApplicationQueriesSchemes
    ├── AwakenShim.h / .c            # syscall / ptrace / dyld / process table / Mach-O wrappers
    ├── Awaken-Bridging-Header.h
    ├── Assets.xcassets/
    │   ├── AppIcon.appiconset/      # Purple A icon 1024
    │   └── AppIconImage.imageset/   # Large icon for About page
    ├── Detector/
    │   ├── Models.swift             # Check models + result aggregation + risk scoring
    │   ├── LevelC.swift             # 🔵 7 items
    │   ├── LevelB.swift             # 🟡 16 items
    │   ├── LevelA.swift             # 🔴 15 items
    │   ├── ScanEngine.swift         # Scan scheduling (full / single-item retest)
    │   ├── DylibScanner.swift       # Loaded image enumeration and classification
    │   ├── HistoryStore.swift       # History + weight/bypass metadata
    │   ├── RedTeam.swift            # Self-tampering and injection visibility tests
    │   ├── ReportExport.swift       # Report export (text / JSON / summary)
    │   ├── DeviceSummary.swift      # Device info collection for detection page
    │   ├── L10n.swift               # Chinese/English bilingual
    │   └── DetectorTextEN.swift     # English principles and bypass notes
    └── Views/
        ├── ContentView.swift        # Bottom three-tab container
        ├── DetectView.swift         # Single-card scan + progress + device info
        ├── ResultListView.swift     # Check list (green/red dots + expand)
        ├── SettingsView.swift       # Injected libraries / history / red team / compare
        ├── AboutView.swift          # Icon / language / version check / Admin
        ├── LicenseView.swift        # Full MIT license text
        ├── DylibListView.swift      # Injected library list
        ├── HistoryView.swift        # History and change comparison
        ├── RedTeamView.swift        # Red team self-test
        ├── SystemInfoView.swift     # System info diagnostics
        ├── CompareView.swift        # Two-device report comparison + Admin activation
        ├── AwakenTheme.swift        # Purple gradient / card styles
        └── SharedFooter.swift       # Global attribution
```

---

Requirements

· iOS 16.0+
· Build: Xcode 16+ / XcodeGen 2.4x+
· CI: GitHub Actions macos-15 or Codemagic mac_mini_m2
· Test environment: Dopamine3 arm64

---

Disclaimer

This project is intended solely for security research and detection on owned device environments. Detection results do not constitute any security conclusion; do not use for unauthorized device auditing.

---

License

Awaken is licensed under the [MIT License] (LICENSE)