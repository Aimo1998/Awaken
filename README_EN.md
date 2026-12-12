# Awaken

[点击切换到中文](README.md)

> A local-only iOS jailbreak detection app. Three tabs, scan starts automatically on launch, 38 checks in one pass — from classic rootful jailbreaks to RootHide-grade concealment.

**No network requests except the optional version check; nothing is uploaded.**

```
🔵 Level C · Basic signatures      7
🟡 Level B · Rootless & injection 16
🔴 Level A · Deep anti-tamper     15
```

Current version **2.0.1** (build 201), bundle ID `com.awaken.detector`, minimum iOS 16.0.

---

## Features

- **Scan on launch** — full C+B+A run starts automatically, no level picking, no button
- **Single card** — the card shows “Scanning…”, the current check, a progress bar and percentage; when done it becomes 😋 Perfect device! / 😢 Anomalies found
- **The list is the result** — tap the card to open the list, green dot = pass, red dot = fail, expand for rationale, bypass and evidence, plus per-item retest
- **Device card** — model, device name, system, arch, memory, cores, storage, native resolution, region/language, timezone, boot time, image count, mounts, processes, RWX pages, csflags, biometry, App Attest, app version
- **Three escalating levels** — C catches classic jailbreaks fast; B targets rootless (`/var/jb`) and injection frameworks; A fights RootHide-style “per-process isolation + hook camouflage”
- **API cross-validation** — the same fact is queried through `libc` and a raw `syscall`; disagreement exposes a hook
- **Timing attack** — `mach_absolute_time` sampling; return values can be faked, latency cannot
- **IMP attribution** — key selector IMPs are resolved with `dladdr` to see whether they were redirected into a jailbreak dylib
- **Image origin whitelist** — every loaded image must live under system paths, preboot or the app container; a dylib in a writable directory stands out even after renaming
- **Mach-O self-check** — parses `__TEXT` protection and `LC_MAIN` directly, bypassing the dyld API
- **Zero third-party dependencies** — SwiftUI + Darwin + DeviceCheck only
- **Report export** — plain text / JSON / summary, copied to the clipboard and pushed to the share sheet
- **Bilingual** — all 38 names, rationales and bypass notes exist in Chinese and English, switchable at runtime
- **System info page** — dumps the raw sysctl / csops / lstat-vs-syscall / mount / process values behind every verdict
- **All low-level calls in a C shim** — `fork`, `ptrace`, `_dyld_*`, `getfsstat` are unavailable or hard to sign from Swift, so they live in `AwakenShim.c`

---

## Detection Matrix

### 🔵 Level C · Basic signatures (7)

| ID | Check | Implementation |
|---|---|---|
| C1 | Filesystem blocklist | `lstat` + `FileManager` over 48 signature paths (Cydia, Sileo, ssh, apt, Substrate, `/var/jb`, …) |
| C2 | URL scheme probe | `canOpenURL` against cydia / sileo / filza / zbra / trollstore and 4 more |
| C3 | Sandbox escape & fork | Write probes into `/private`, `/var/jb`, `/usr/lib`; `syscall(SYS_fork)` a child process |
| C4 | Environment audit | 8 variables incl. `DYLD_INSERT_LIBRARIES` / `DYLD_FRAMEWORK_PATH`, flagged when pointing outside system paths |
| C5 | Simulator & hardware | `TARGET_OS_SIMULATOR` + `hw.machine` + biometry hardware presence |
| C6 | Region consistency | Region code validity, contradictory region/language pairs, timezone mismatch |
| C7 | Parent process chain | `getppid()` should be launchd; debugserver / jailbreakd / frida as parent is a hit |

### 🟡 Level B · Rootless & injection (16)

| ID | Check | Implementation |
|---|---|---|
| B1 | Rootless paths | Raw `SYS_lstat` over 10 rootless mount points + `getfsstat` mount table scan |
| B2 | Injection framework scan | `_dyld_image_count` walk matching ElleKit / MobileSubstrate / Substitute / libhooker / systemhook / TweakLoader and 10 more |
| B3 | UI tampering | Resolve IMPs for 8 key selectors (`UIApplication`, `UIView`, `UISwitch`, `UIWindow`, …) and `dladdr` their origin |
| B4 | Debug & anti-injection | `sysctl P_TRACED` + Frida ports + `gum_*` symbols; deliberately does not call `PT_DENY_ATTACH` |
| B5 | RWX memory | `vm_region_64` walk, W+X pages not owned by any loaded image |
| B6 | Process chain | `sysctl KERN_PROC_ALL`, matching jailbreakd / linjector / frida-server / dropbear and 15 more |
| B7 | Symlink residue | `lstat` without following on `/var/jb`, `/.jbroot`, … then `readlink` the target |
| B8 | Permission anomaly | Per-path `errno`: distinguish ENOENT from EACCES/EPERM |
| B9 | Scheme declaration | Checks `LSApplicationQueriesSchemes` covers the 10 jailbreak schemes, exposing C2 blind spots |
| B10 | Binary encryption | Reads `LC_ENCRYPTION_INFO_64.cryptid`: 1 = App Store, 0 = self-signed / enterprise / TrollStore |
| B11 | Image count baseline | >700 loaded images implies bulk injection, <90 implies a trimmed environment |
| B12 | Local service ports | 22 / 1337 / 4444 / 8080 / 9090 / 31337 / 27042-27044 |
| B13 | Injection inconsistency | Mount table has `/var/jb` but dyld has neither ellekit nor substrate |
| B14 | Bypass tweak signatures | noJailbreak / Shadow / Choicy / HBIDHook / Liberty / vnodebypass / A-Bypass / FlyJB and 6 more |
| B15 | Image origin whitelist | Loaded images must be under system dirs, preboot or the app container; `/Library`, `/var/mobile`, `/tmp`, `/var/jb` dylibs are suspect |
| B16 | Jailbreak daemons | Enumerates LaunchDaemons / LaunchAgents for cydia, substrate, ellekit, dopamine, … |

### 🔴 Level A · Deep anti-tamper (15)

| ID | Check | Implementation |
|---|---|---|
| A1 | API cross-validation | `lstat` (libc) vs `SYS_lstat` (raw syscall) on return value / inode / file type, plus a third `FileManager` pass |
| A2 | Code signing & TrustCache | `csops(CS_OPS_STATUS)`; `CS_VALID` must be set, `CS_HARD`/`CS_KILL` must not be stripped |
| A3 | Kernel state | `kern.bootargs` for `amfi_get_out_of_my_way` / `cs_enforcement_disable`; `getfsstat` for odd mounts |
| A4 | Timing attack | 400 samples per path; jailbreak path >6x or <0.10x of baseline is suspicious |
| A5 | Pointer integrity | Function addresses of key APIs must still belong to a legitimate image (inline hook / PAC forgery) |
| A6 | App Attest | `DCAppAttestService.generateKey`; skipped without the entitlement |
| A7 | Mount analysis | `getfsstat` + `statfs` for root writability, `/System/Library` flags, abnormal mount count |
| A8 | Image path consistency | Same image resolved via `_dyld_get_image_name` and `dladdr`, paths compared |
| A9 | csops stability | 3 consecutive `csops(CS_OPS_STATUS)` calls must agree; `CS_VALID` must be set |
| A10 | Mach-O self-check | Parses `LC_LOAD_DYLIB` from the main binary, bypassing `_dyld_*`, and cross-checks the dyld view |
| A11 | Entitlements | `SecTask` for `application-identifier` / `get-task-allow` / `platform-application` |
| A12 | Tweak list integrity | TweakInject directory exists but zero tweaks loaded |
| A13 | RootHide path entropy | Shannon entropy of `jb`-containing mount names, >4.3 implies randomized naming |
| A14 | Rootful residue | Parses each dylib's `LC_LOAD_DYLIB` for `/Library/MobileSubstrate` and similar legacy paths |
| A15 | Main binary segments & entry | Parses `__TEXT` initprot/maxprot and `LC_MAIN` entry offset; flags writable code pages or out-of-range entry |

---

## Interface

Three tabs — **Detection / Settings / About** — over a purple gradient that fades to black at the top.

### Detection

- Full scan (**38 checks**, C+B+A) starts **automatically** on launch
- The card shows `Scanning…` → current check → progress bar + percentage + `done/38`
- On completion: `😋 Perfect device!` or `😢 Anomalies found`, with pass / fail / duration below
- **Tap the card** for the list: green dots pass, red dots fail; expand any row for rationale, bypass and evidence, or retest that single item
- The device card sits below, with a refresh control

### Settings

| Entry | Content |
|---|---|
| Loaded images | Every loaded dylib grouped into 6 origins; jailbreak injections in red on top |
| History | Auto-archived per scan (60 max), diff against the previous record of the same level |
| Red team | Rewrites its own IMPs to prove B3 sensitivity; reports injection visibility |
| Compare | Paste two device summaries and diff their exclusive failures |

### About

Large icon → name → language → author GitHub → version (tap to check for updates) → license (MIT) → Admin.

The Admin row **only appears after activation**. Activation lives in **Settings → Compare**: device A takes `Yesadminpassword=`, device B takes the activation key, then run the compare. Deactivate by changing device A to `Noadminpassword=`.

---

## Installation

### Option 1: deb (jailbroken device, recommended)

```bash
dpkg -i Awaken.deb
```

`postinst` runs:

```bash
ldid -S /var/jb/Applications/Awaken.app/Awaken
chown -R root:wheel /var/jb/Applications/Awaken.app
uicache -p /var/jb/Applications/Awaken.app
```

Uninstall:

```bash
dpkg -r com.awaken.detector
```

### Option 2: ipa (TrollStore / self-signing)

```bash
unzip -o Awaken.ipa -d /tmp/awaken
cp -R /tmp/awaken/Payload/Awaken.app /var/jb/Applications/
chown -R root:wheel /var/jb/Applications/Awaken.app
ldid -S /var/jb/Applications/Awaken.app/Awaken
uicache -p /var/jb/Applications/Awaken.app
```

Or hand the ipa straight to TrollStore.

> Installing an unsigned ipa with the system installer fails by design — iOS only accepts signed apps.

---

## Build

### GitHub Actions (recommended)

Pushing to `main` triggers `.github/workflows/build-ipa.yml`:

- runner `macos-15` (`macos-12` is retired; queued runs are cancelled after 24h)
- XcodeGen → unsigned Release `xcodebuild` → bundle validation → IPA → artifact upload
- artifact `Awaken-unsigned-ipa` (30 days) plus dSYM

### Codemagic

The `awaken-unsigned-ipa` workflow in `codemagic.yaml` produces `Awaken.ipa` and `Awaken.deb`; the DEB step is `ignore_failure` so the IPA always lands.

### Local

```bash
brew install xcodegen
./build.sh          # Awaken.xcodeproj → Release → Awaken.ipa
```

---

## Report export

Three buttons at the bottom of the list; each **writes the clipboard immediately** and opens the share sheet:

| Format | Content |
|---|---|
| Full report | Time / device / system / level / risk score / per-item ID, name, weight, evidence, rationale, bypass |
| JSON | Structured items array, one object per check |
| Summary | Failures and evidence only, chat-friendly |

```
Awaken · 🔴 Level A · Deep anti-tamper · 23/100 Low risk
iPhone X (iPhone10,3) / iOS 16.7.8
Passed 35 / Failed 3

❌ B1 Rootless paths
   /var/jb, /var/jb/usr, /var/jb/usr/lib
❌ B10 Binary encryption
   Mach-O not encrypted (cryptid=0, non-App-Store distribution)
```

The JSON `version` field comes from `CFBundleShortVersionString`, so it can never drift from the app version.

---

## Single-item retest

Expand any ❌ row and tap “Retest this item”. Only that check reruns, the report and risk score update in place — no second full pass.

Useful after changing the environment (killing Frida, removing a tweak) when you don't want to wait for all 38 checks.

---

## Risk scoring

All 38 checks carry weights (**552 total**); hits are scaled to a 0–100 risk score:

| Score | Level | Meaning |
|---|---|---|
| 0 | Safe | No hits |
| 1–25 | Low | Only basic signatures, e.g. leftover paths |
| 26–50 | Medium | Injection or debugging traces present |
| 51–75 | High | Several deep checks hit at once |
| 76–100 | Critical | Widespread low-level inconsistency, typical RootHide |

| ID | Weight | ID | Weight | ID | Weight |
|---|---|---|---|---|---|
| C1 | 8 | B1 | 12 | A1 | 25 |
| C2 | 6 | B2 | 15 | A2 | 20 |
| C3 | 15 | B3 | 18 | A3 | 15 |
| C4 | 10 | B4 | 12 | A4 | 22 |
| C5 | 5 | B5 | 15 | A5 | 25 |
| C6 | 6 | B6 | 10 | A6 | 10 |
| C7 | 8 | B7 | 12 | A7 | 20 |
| — | — | B8 | 15 | A8 | 22 |
| — | — | B9 | 1 | A9 | 18 |
| — | — | B10 | 1 | A10 | 24 |
| — | — | B11 | 8 | A11 | 22 |
| — | — | B12 | 10 | A12 | 20 |
| — | — | B13 | 14 | A13 | 24 |
| — | — | B14 | 12 | A14 | 22 |
| — | — | B15 | 18 | A15 | 20 |
| — | — | B16 | 12 | — | — |

> The verdict is still “any hit = 😢”; the score only expresses severity.

---

## Bypass hints

Every ❌ row also shows a **bypass** line, describing what it takes to fool that class of check:

```
❌ API cross-validation failed
   Rationale  The same path is queried via lstat and SYS_lstat, comparing return value / inode / type…
   Bypass     Requires hooking both libc and the raw syscall with identical results — easy to break
   Evidence   /var/jb: lstat=0 raw=0, inode/type mismatch
```

That makes the result informative at a glance: which checks are hard (A5 needs a full forged pointer chain) and which are soft (C2 disappears when the tool app is removed).

---

## Known limitations

1. **A6 App Attest** needs `com.apple.developer.devicecheck.appattest-environment` from a paid account; under free signing the check is skipped
2. **C2 URL schemes** must be declared in `LSApplicationQueriesSchemes`, otherwise `canOpenURL` is always false
3. **A4 timing** is load-sensitive; thresholds 6x / 0.10x may need tuning for heavily loaded devices
4. **C7 parent process** fires under Xcode debugging (parent is debugserver) — expected
5. **B15 whitelist** flags enterprise frameworks living under `/Library`, which is the intended writable-directory verdict
6. **B10 encryption** only reflects distribution: TrollStore / self-signed installs are always `cryptid=0`, hence weight 1
7. Results are indicative; **a single anomaly does not prove compromise** — judge by the overall hit count

---

## Project structure

```
Awaken/
├── project.yml                      # XcodeGen definition
├── build.sh                         # local one-shot build
├── codemagic.yaml                   # Codemagic CI (deb + ipa)
├── .github/workflows/build-ipa.yml  # GitHub Actions
├── LICENSE                          # MIT
└── Awaken/
    ├── AwakenApp.swift              # entry point + transparent tab bar
    ├── Info.plist                   # includes LSApplicationQueriesSchemes
    ├── AwakenShim.h / .c            # syscall / ptrace / dyld / process table / Mach-O
    ├── Awaken-Bridging-Header.h
    ├── Assets.xcassets/
    │   ├── AppIcon.appiconset/      # 1024 purple-A icon
    │   └── AppIconImage.imageset/   # large icon on the About page
    ├── Detector/
    │   ├── Models.swift             # model + aggregation + risk score
    │   ├── LevelC.swift             # 🔵 7 checks
    │   ├── LevelB.swift             # 🟡 16 checks
    │   ├── LevelA.swift             # 🔴 15 checks
    │   ├── ScanEngine.swift         # scheduling (full / single retest)
    │   ├── DylibScanner.swift       # loaded image enumeration and grouping
    │   ├── HistoryStore.swift       # history + weights/bypass metadata
    │   ├── RedTeam.swift            # self-tamper and injection visibility
    │   ├── ReportExport.swift       # text / JSON / summary export
    │   ├── DeviceSummary.swift      # device card data
    │   ├── L10n.swift               # bilingual strings
    │   └── DetectorTextEN.swift     # English rationales and bypasses
    └── Views/
        ├── ContentView.swift        # three-tab container
        ├── DetectView.swift         # single card + progress + device card
        ├── ResultListView.swift     # result list (dots + expansion)
        ├── SettingsView.swift       # images / history / red team / compare
        ├── AboutView.swift          # icon / language / update / Admin
        ├── LicenseView.swift        # full MIT text
        ├── DylibListView.swift
        ├── HistoryView.swift
        ├── RedTeamView.swift
        ├── SystemInfoView.swift
        ├── CompareView.swift        # compare + Admin activation
        ├── AwakenTheme.swift        # gradients and card styling
        └── SharedFooter.swift
```

---

## Requirements

- iOS **16.0+**
- Build: Xcode 16+ / XcodeGen 2.4x+
- CI: GitHub Actions `macos-15` or Codemagic `mac_mini_m2`
- Tested on Dopamine3 arm64

---

## Disclaimer

For **security research and checking devices you own**. Results are not a security verdict; do not audit devices without permission.

---

## License

MIT — see [LICENSE](LICENSE).