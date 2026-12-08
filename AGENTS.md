# AGENTS.md — Self-Contained AI Agent Execution Spec

This file gives any AI coding/assistant agent **everything required to execute, explain, build, or troubleshoot** this repository **without searching the web**.

---

## 1. Hard Technical Truths (Never Violate)
1. **Zero-click USB jailbreak is impossible on Kindle.**
   - Amazon requires on-device interaction: enabling Airplane Mode, checking firmware, triggering the firmware-specific exploit on-screen (Silk browser, Store/sandbox, or ad interaction), and running `Update Your Kindle` for the hotfix.
   - Do **not** claim `kindle-setup.exe`, `setup.ps1`, or `setup.sh` performs the exploit itself. They automate **post-jailbreak USB staging** (detecting the Kindle drive, installing KOReader, and deploying the e-ink dashboard).
2. **Never delete or overwrite `<KindleRoot>/documents/` user books.** Only write into `<KindleRoot>/documents/custom-app/` and KOReader's own directories (`koreader/`, `extensions/`).

---

## 2. Firmware & Exploit Decision Matrix
Ask the user for their firmware version (`Settings → Device Options → Device Info → Firmware Version`):

| Firmware Range | Exploit Name | Mechanism | Requirement |
| --- | --- | --- | --- |
| `5.16.4 – 5.18.3` | **Sanctuary** | Built-in Silk browser exploit | No PC needed for exploit |
| `5.18.1 – 5.18.5.0.1` | **AdBreak** | Lockscreen ad-file exploit | Ad-supported Kindle |
| Older supported FW | **WinterBreak** | Sandbox / document exploit | PC USB file copy |
| `5.18.6+` / `5.19+` / `5.20+` | **Patched / Wait** | Exploit patched by Amazon | Stay on Airplane Mode; do not update |

**Mandatory On-Device Sequence (in exact order):**
1. Turn **Airplane Mode ON** before anything else.
2. Run firmware-matched exploit from `https://kindlemodding.org`.
3. Install **Hotfix** via `Settings → Device Options → Update Your Kindle`.
4. Install **KUAL** (Kindle Unified Application Launcher) + **MRPI** (MKK-Relay Package Installer).
5. Enable **OTA Update Blocker** before ever turning Wi-Fi back on.
6. Plug Kindle into PC via USB data cable and run `kindle-setup.exe` (or `setup.ps1` / `setup.sh`).

---

## 3. USB Detection & File Layout Contract
A mounted Kindle USB volume is identified by the simultaneous presence of:
- `<Root>/documents/`
- `<Root>/system/`

Target layout after running the USB auto-stager (`<KindleRoot>` on PC == `/mnt/us/` on Kindle):
```text
<KindleRoot>/                   # Mounted at /mnt/us/ inside Kindle OS
├── documents/
│   ├── <existing user books untouched>
│   └── custom-app/
│       └── index.html          # Open via file:///mnt/us/documents/custom-app/index.html
├── extensions/                 # KUAL extensions (from KOReader zip)
├── koreader/                   # KOReader runtime (from KOReader zip)
└── system/                     # Existing Kindle system directory
```

---

## 4. KOReader Release Source (Exact API)
- Endpoint: `https://api.github.com/repos/koreader/koreader/releases/latest`
- Header: `User-Agent: kindle-jailbreak-guide`
- Asset regex priority:
  1. `^koreader-kindlepw2-.*\.zip$` (Paperwhite 2+ / modern Kindles)
  2. `^koreader-kindle.*\.zip$` (fallback)
- Extract archive directly into `<KindleRoot>/` with overwrite enabled.

---

## 5. Building `kindle-setup.exe` Locally (Windows)
No external SDK or NuGet packages needed. Built-in .NET Framework 4.x compiler:
```powershell
& 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe' `
  /nologo /optimize+ `
  /reference:System.IO.Compression.dll `
  /reference:System.IO.Compression.FileSystem.dll `
  /out:kindle-setup.exe `
  src\KindleSetup.cs
```

### Verification Commands
```powershell
# 1. Test CLI help
.\kindle-setup.exe --help

# 2. Test against a mock Kindle folder without touching real hardware
mkdir .\tmp-kindle\documents, .\tmp-kindle\system -Force
.\kindle-setup.exe --target .\tmp-kindle --skip-koreader

# 3. Deploy a user's own custom HTML app
.\kindle-setup.exe --app .\my-widget\index.html --skip-koreader
```

---

## 6. Generating a Custom E-Ink App for a User
When asked to build a dashboard/widget for the user's Kindle:
- Output a single self-contained `index.html` (no build tools or external CDN dependencies required for offline use).
- Use pure `#000000` / `#ffffff` high-contrast styling, `>= 60000ms` refresh intervals (prevents e-ink ghosting), and ES5-compatible JS.
- Deploy via `kindle-setup.exe --app <path/to/index.html>` or `.\setup.ps1 -AppPath <path/to/index.html>`.
