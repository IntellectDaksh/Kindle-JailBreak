# Kindle Jailbreak & E-Ink Desk Dashboard

![License: MIT](https://img.shields.io/badge/License-MIT-black.svg)
![Platform](https://img.shields.io/badge/Platform-Windows%20(.exe)%20%7C%20macOS%20%7C%20Linux-black.svg)
![Release](https://img.shields.io/github/v/release/IntellectDaksh/kindle-jailbreak-guide?color=black)

Turn your Kindle from a locked-down e-reader into a zero-glare **e-ink personal desk dashboard** + **KOReader** powerhouse.

### ⬇️ Download Windows Auto-Stager (`.exe`)
**[Download `kindle-setup.exe` (Latest Release)](https://github.com/IntellectDaksh/kindle-jailbreak-guide/releases/latest/download/kindle-setup.exe)**

> **Using an AI Agent?** Give your agent this repo — [`AGENTS.md`](AGENTS.md) contains the complete self-contained spec, firmware matrix, API endpoints, and build commands so it needs **zero web searches**.

---

## Visual Flow

```text
[1. KINDLE: Airplane Mode ON]
              │
              ▼
[2. CHECK FIRMWARE] ──► Settings -> Device Options -> Device Info
              │
              ├── 5.16.4 – 5.18.3   ──► Sanctuary (Silk Browser, no PC)
              ├── 5.18.1 – 5.18.5   ──► AdBreak (Ad-supported Kindles)
              ├── Older FW          ──► WinterBreak
              └── 5.18.6+ / 5.19+   ──► Patched (Stay offline & wait)
              │
              ▼
[3. ON-DEVICE HOTFIX + KUAL + OTA BLOCKER]
              │
              ▼
[4. PLUG USB INTO PC] ──► Run kindle-setup.exe / setup.ps1 / setup.sh
              │
              ├─► Auto-detects Kindle drive (documents/ + system/)
              ├─► Downloads latest KOReader Kindle release
              ├─► Extracts KOReader without touching your books
              └─► Installs monochrome E-Ink Desk Dashboard
              │
              ▼
[5. EJECT & LAUNCH] ──► KUAL -> KOReader  OR  documents/dashboard/index.html
```

> **Why Step 2–3 happen on the Kindle screen:** Amazon does not allow zero-click USB jailbreaks. Once you finish the 5-minute on-device exploit + hotfix, plug in USB and `kindle-setup.exe` automates everything else.

---

## Project & Target Kindle Structure

### Repository Layout
```text
kindle-jailbreak-guide/
├── README.md                  # Visual guide & setup instructions
├── AGENTS.md                  # Self-contained AI agent execution runbook
├── LICENSE                    # MIT License
├── src/
│   └── KindleSetup.cs         # Source code for kindle-setup.exe (.NET 4.x)
├── setup.ps1                  # Windows PowerShell USB auto-stager
├── setup.sh                   # macOS / Linux USB auto-stager
└── dashboard/
    └── index.html             # Monochrome e-ink desk dashboard (clock + tasks)
```

### Kindle USB Drive Layout (After Running Auto-Stager)
```text
<Kindle USB Drive>/
├── documents/
│   ├── <your existing books>  # Untouched
│   └── dashboard/
│       └── index.html         # E-Ink Desk Dashboard
├── extensions/                # KUAL extensions (from KOReader)
├── koreader/                  # KOReader runtime
└── system/                    # Kindle system directory
```

---

## Step-by-Step Setup

### 1. Lock Down Updates (Mandatory)
1. Turn **Airplane Mode ON** immediately.
2. Open **Settings → Device Options → Device Info → Firmware Version** and note your version.

### 2. Jailbreak On-Device
Follow the matching guide at **[kindlemodding.org](https://kindlemodding.org)** for your firmware:
1. Run **Sanctuary** (`5.16.4–5.18.3`), **AdBreak** (`5.18.1–5.18.5.0.1`), or **WinterBreak**.
2. Install the **Hotfix** (`Settings → Device Options → Update Your Kindle`).
3. Install **KUAL** + **MRPI** and enable the **OTA Update Blocker**.

### 3. Run USB Auto-Stager
Plug your Kindle into your PC with a **data USB cable**, then pick your method:

- **Windows (Recommended — No coding needed):**
  Run **[`kindle-setup.exe`](https://github.com/IntellectDaksh/kindle-jailbreak-guide/releases/latest/download/kindle-setup.exe)** — it waits for your Kindle, downloads the latest KOReader, and installs the dashboard automatically.
- **Windows (PowerShell):**
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\setup.ps1
  ```
- **macOS / Linux:**
  ```bash
  chmod +x setup.sh && ./setup.sh
  ```

### 4. Launch Desk Dashboard
- **Offline Monochrome Dashboard:** Open `documents/dashboard/index.html` in the Kindle browser (or via KUAL) for a zero-glare clock, date, and persistent daily focus list.
- **Connected Widgets:** Pair with **[ReKindle](https://rekindle.ink)** or **Home Assistant** (`hass-lovelace-kindle-screensaver`).

---

## Credits
Built by **Daksh** ([@uideasofficial](https://www.instagram.com/uideasofficial/)). Jailbreak exploits, hotfixes, and KOReader are maintained by the open-source Kindle modding community ([kindlemodding.org](https://kindlemodding.org), [koreader.rocks](https://koreader.rocks)).
