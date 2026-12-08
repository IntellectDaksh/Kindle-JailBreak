# Kindle - JailBreak

![License: MIT](https://img.shields.io/badge/License-MIT-black.svg)
![Platform](https://img.shields.io/badge/Platform-Windows%20(.exe)%20%7C%20macOS%20%7C%20Linux-black.svg)
![Release](https://img.shields.io/github/v/release/IntellectDaksh/Kindle---JailBreak?color=black)

Complete guide + USB auto-stager to unlock your Kindle, install **KOReader**, and run your own **zero-glare e-ink web app / desk dashboard**.

### ⬇️ Download Windows Auto-Stager (`.exe`)
**[Download `kindle-setup.exe` (Latest Release)](https://github.com/IntellectDaksh/Kindle---JailBreak/releases/latest/download/kindle-setup.exe)**

> **Using an AI Agent?** Point your agent to [`AGENTS.md`](AGENTS.md) — it contains the full self-contained spec, exact `/mnt/us/` paths, firmware matrix, and build commands with **zero web search required**.

---

## How It All Works (Visual Flow)

```text
[PHASE 1: LOCK UPDATES]   Airplane Mode ON -> Check Firmware (Device Info)
                                  │
[PHASE 2: JAILBREAK]      Run firmware exploit (Sanctuary / AdBreak / WinterBreak)
                          -> Install Hotfix ("Update Your Kindle")
                                  │
[PHASE 3: LAUNCHERS]      Copy MRPI + KUAL -> Type ";log mrpi" in Kindle search bar
                                  │
[PHASE 4: USB AUTO-STAGE] Plug USB into PC -> Run kindle-setup.exe (or setup.ps1/sh)
                          ├─► Detects Kindle USB drive (documents/ + system/)
                          ├─► Downloads & installs latest KOReader
                          └─► Installs template/index.html (or your --app)
                                  │
[PHASE 5: LAUNCH ON KINDLE]
  • Reader:  Open KUAL -> KOReader
  • Web App: Open Kindle Browser -> file:///mnt/us/documents/custom-app/index.html
```

> **Honest Note:** Amazon does not allow zero-click USB jailbreaks. Phases 1–3 must be tapped on the Kindle screen; Phase 4 (`kindle-setup.exe`) automates everything over USB once your Kindle is jailbroken.

---

## Phase 1: Pre-Flight (Do This First)

1. **Turn Airplane Mode ON** immediately (Settings → Airplane Mode). Amazon silently pushes OTA updates (`5.18.6+` / `5.19+`) that patch exploits.
2. **Check your Firmware Version:**
   `Settings` → `Device Options` → `Device Info` → `Firmware Version`.

| Your Firmware | Exploit to Use | How It Runs |
| --- | --- | --- |
| `5.16.4 – 5.18.3` | **Sanctuary** | Runs directly in Kindle's built-in Silk browser (no PC needed for exploit) |
| `5.18.1 – 5.18.5.0.1` | **AdBreak** | Uses lockscreen ads on ad-supported Kindles |
| Older supported FW | **WinterBreak** | Copies exploit files over USB |
| `5.18.6+` / `5.19+` / `5.20+` | **Patched** | Keep Airplane Mode ON and wait for community exploit |

---

## Phase 2: On-Device Jailbreak & Hotfix

1. Open **[kindlemodding.org](https://kindlemodding.org)** on your PC/phone and follow the exact steps for your exploit (**Sanctuary**, **AdBreak**, or **WinterBreak**).
2. **Install the Hotfix** immediately after the exploit finishes:
   `Settings` → `Device Options` → `Update Your Kindle` (keeps your jailbreak alive across reboots).
3. **Enable the OTA Update Blocker** from the KindleModding guide before ever turning Wi-Fi back on.

---

## Phase 3: Install MRPI & KUAL (App Launcher)

1. Download **MRPI** (MobileRead Package Installer) and **KUAL** (Kindle Unified Application Launcher) from **[kindlemodding.org](https://kindlemodding.org)**.
2. Copy the `extensions/` and `mrpackages/` folders to your Kindle USB root.
3. Put the KUAL `.bin` file inside `mrpackages/`.
4. Safely eject your Kindle, tap the **Kindle Search Bar**, type:
   ```text
   ;log mrpi
   ```
   and press **Enter**. Your Kindle will install KUAL and reboot.

---

## Phase 4: Run the USB Auto-Stager

Plug your Kindle into your PC with a **data USB cable**, then run one of the following:

- **Windows (`.exe` — Easiest):**
  Run **[`kindle-setup.exe`](https://github.com/IntellectDaksh/Kindle---JailBreak/releases/latest/download/kindle-setup.exe)**. It waits for your Kindle, downloads the latest **KOReader**, and installs `template/index.html` into `documents/custom-app/index.html`.
- **Windows (PowerShell):**
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\setup.ps1
  ```
- **macOS / Linux:**
  ```bash
  chmod +x setup.sh && ./setup.sh
  ```

### Kindle USB Drive Structure (After Setup)
On your PC, your Kindle mounts as a drive. On the Kindle itself, that exact same folder is `/mnt/us/`:
```text
<Kindle USB Drive>  (== /mnt/us/ on Kindle)
├── documents/
│   ├── <your existing books>          # Untouched
│   └── custom-app/
│       └── index.html                 # Starter template or your custom app
├── extensions/                        # KUAL extensions (KOReader, etc.)
├── koreader/                          # KOReader runtime
├── mrpackages/                        # Used by ;log mrpi
└── system/                            # Kindle OS system folder
```

---

## Phase 5: Launch Your App on Kindle

Kindle's book library does **not** list `.html` files. To open your local e-ink app:
1. Open the Kindle **Web Browser** (Experimental Browser / Silk).
2. Type this exact local URL into the address bar:
   ```text
   file:///mnt/us/documents/custom-app/index.html
   ```
3. **Bookmark it** inside the browser so it opens in 1 tap next time.
4. For reading books/PDFs/manga, open **KUAL** from your library → tap **KOReader**.

---

## Phase 6: Build & Link Your Own Custom E-Ink App

This repo ships a neutral [`template/index.html`](template/index.html) starter — **not** a locked-in personal dashboard — so you can build anything (Pomodoro timer, weather station, habit tracker, API status monitor, notes board).

1. **Copy & edit [`template/index.html`](template/index.html)** (or tell an AI agent: *"Read `AGENTS.md` and build me a custom e-ink Pomodoro + habit tracker `index.html`"*).
2. **Follow E-Ink rules:** pure `#000000` / `#ffffff` contrast, zero CSS animations, and `>= 60000ms` refresh intervals to avoid ghosting.
3. **Deploy your custom app over USB in one command:**
   ```powershell
   # Windows (.exe)
   .\kindle-setup.exe --app .\my-app\index.html --skip-koreader

   # Windows (PowerShell)
   .\setup.ps1 -AppPath .\my-app\index.html -SkipKOReader

   # macOS / Linux
   ./setup.sh --skip-koreader ./my-app/index.html
   ```

---

## Troubleshooting

- **PC doesn't detect Kindle:** You are using a charge-only USB cable. Swap to a **data cable** and unlock the Kindle screen.
- **`;log mrpi` does nothing:** Make sure `mrpackages/` has the `.bin` file and `extensions/MRInstaller` is in `extensions/`.
- **KUAL book missing after `;log mrpi`:** Wait 1–2 minutes for reboot, or check your firmware is supported by KUAL (Coplate/booklet version).
- **Browser shows "Page not found":** Check exact spelling: `file:///mnt/us/documents/custom-app/index.html` (three slashes after `file:`).

---

## Credits
Maintained by **Daksh** ([@uideasofficial](https://www.instagram.com/uideasofficial/)). Exploits, hotfixes, KUAL, MRPI, and KOReader are built by the open-source Kindle modding community ([kindlemodding.org](https://kindlemodding.org), [koreader.rocks](https://koreader.rocks)).
