<div align="center">

# Kindle — JailBreak

**Unlock your Kindle, install KOReader, and run your own zero-glare e-ink web apps.**

[![Download kindle-setup.exe](https://img.shields.io/badge/Download-kindle--setup.exe-ffffff?style=for-the-badge&logo=windows&logoColor=000000)](https://github.com/IntellectDaksh/Kindle-JailBreak/releases/latest/download/kindle-setup.exe)
[![Release](https://img.shields.io/github/v/release/IntellectDaksh/Kindle-JailBreak?style=for-the-badge&color=111111&labelColor=222222)](https://github.com/IntellectDaksh/Kindle-JailBreak/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-111111?style=for-the-badge&labelColor=222222)](LICENSE)
[![Instagram @uideasofficial](https://img.shields.io/badge/uideas-@uideasofficial-111111?style=for-the-badge&logo=instagram&logoColor=ffffff&labelColor=222222)](https://www.instagram.com/uideasofficial/)

[Architecture](#how-it-works) · [Firmware Matrix](#1-pre-flight--firmware-check) · [USB Auto-Stager](#4-run-the-usb-auto-stager) · [Build Your App](#6-build--link-your-own-e-ink-app) · [AI Agent Spec](AGENTS.md)

</div>

---

> [!TIP]
> **Using an AI Agent?** Point it directly to [`AGENTS.md`](AGENTS.md) — self-contained spec with exact `/mnt/us/` paths, firmware matrix, GitHub API endpoints, and build commands. **Zero web searches required.**

> [!WARNING]
> **Turn Airplane Mode ON before anything else.** Amazon silently pushes OTA updates (`5.18.6+` / `5.19+`) that patch jailbreak exploits.

---

## How It Works

```mermaid
flowchart LR
    A["1. Airplane Mode ON<br/>Check Firmware"] --> B["2. On-Device Exploit<br/>Sanctuary / AdBreak / WinterBreak"]
    B --> C["3. Hotfix + KUAL + MRPI<br/>;log mrpi"]
    C --> D["4. Plug USB into PC<br/>Run kindle-setup.exe"]
    D --> E["5. Launch on Kindle<br/>KOReader or Custom App"]
```

> [!NOTE]
> Amazon does not allow zero-click USB jailbreaks. **Steps 1–3** are tapped on the Kindle screen; **Step 4** (`kindle-setup.exe`) automates everything over USB once jailbroken.

---

## 1. Pre-Flight & Firmware Check

Open **Settings → Device Options → Device Info → Firmware Version** on your Kindle:

| Firmware Version | Exploit | How It Runs |
| :--- | :--- | :--- |
| `5.16.4 – 5.18.3` | **Sanctuary** | Silk browser exploit on Kindle (no PC needed) |
| `5.18.1 – 5.18.5.0.1` | **AdBreak** | Lockscreen ad-file exploit (ad-supported Kindles) |
| Older supported FW | **WinterBreak** | USB file-copy exploit |
| `5.18.6+` / `5.19+` / `5.20+` | **Patched** | Keep Airplane Mode ON and wait |

---

## 2. On-Device Jailbreak & Hotfix

1. Follow the matching exploit guide at **[kindlemodding.org](https://kindlemodding.org)** (`Sanctuary`, `AdBreak`, or `WinterBreak`).
2. Immediately install the **Hotfix**: `Settings` → `Device Options` → `Update Your Kindle`.
3. Enable the **OTA Update Blocker** before ever turning Wi-Fi back on.

---

## 3. Install MRPI & KUAL

1. Download **MRPI** and **KUAL** from **[kindlemodding.org](https://kindlemodding.org)**.
2. Copy `extensions/` and `mrpackages/` to your Kindle USB root, and place the KUAL `.bin` inside `mrpackages/`.
3. Eject Kindle, tap the **Kindle Search Bar**, type `;log mrpi`, and press **Enter**.

---

## 4. Run the USB Auto-Stager

Plug your Kindle into your PC with a **data USB cable**:

| Platform | Command / Download |
| :--- | :--- |
| **Windows (`.exe`)** | Run **[`kindle-setup.exe`](https://github.com/IntellectDaksh/Kindle-JailBreak/releases/latest/download/kindle-setup.exe)** |
| **Windows (PowerShell)** | `powershell -ExecutionPolicy Bypass -File .\setup.ps1` |
| **macOS / Linux** | `chmod +x setup.sh && ./setup.sh` |

**What it automates over USB:**
- Auto-detects your mounted Kindle drive (`documents/` + `system/`)
- Downloads & extracts the latest **KOReader** Kindle build without touching your books
- Installs the blank e-ink starter [`template/index.html`](template/index.html) (or your own `--app`)

<details>
<summary><strong>View Repository & Kindle Drive Structure</strong></summary>

```text
Kindle-JailBreak/                      <Kindle USB Drive>  (== /mnt/us/ on Kindle)
├── AGENTS.md                          ├── documents/
├── README.md                          │   ├── <your existing books>   # Untouched
├── LICENSE                            │   └── custom-app/
├── setup.ps1                          │       └── index.html          # Your e-ink app
├── setup.sh                           ├── extensions/                 # KUAL extensions
├── src/KindleSetup.cs                 ├── koreader/                   # KOReader runtime
└── template/index.html                └── system/                     # Kindle OS
```

</details>

---

## 5. Launch Your App on Kindle

Kindle's book library hides `.html` files. To open your local e-ink app:

1. Open the Kindle **Web Browser** (Silk / Experimental Browser).
2. Navigate to:
   ```text
   file:///mnt/us/documents/custom-app/index.html
   ```
3. **Bookmark it** for 1-tap access.
4. For books, PDFs, and manga, open **KUAL → KOReader**.

---

## 6. Build & Link Your Own E-Ink App

This repo ships 3 neutral starters in `template/` — **not** a locked-in personal dashboard — so you can build anything (Pomodoro timer, habit tracker, weather display, API monitor):

- **Browser HTML (`template/index.html`)** — easiest, zero compile, opens via `file:///mnt/us/documents/custom-app/index.html`
- **KUAL Extension (`template/kual-extension/menu.json`)** — run native shell scripts from KUAL
- **KOReader Plugin (`template/koreader-plugin/main.lua`)** — native Lua UI inside KOReader

- **E-Ink Rules:** pure `#000000` / `#ffffff` contrast, zero CSS animations, `>= 60000ms` refresh intervals.
- **Deploy over USB in one command:**

```powershell
# Windows (.exe)
.\kindle-setup.exe --app .\my-app\index.html --skip-koreader

# Windows (PowerShell)
.\setup.ps1 -AppPath .\my-app\index.html -SkipKOReader

# macOS / Linux
./setup.sh --skip-koreader ./my-app/index.html
```

---

<details>
<summary><strong>Troubleshooting FAQ</strong></summary>

- **PC doesn't detect Kindle:** Swap to a **data USB cable** (not charge-only) and unlock the Kindle screen.
- **`;log mrpi` does nothing:** Verify `mrpackages/` contains the `.bin` file and `extensions/MRInstaller` exists.
- **KUAL missing after `;log mrpi`:** Wait 1–2 minutes for reboot, or verify you used the Coplate/booklet KUAL build for your firmware.
- **Browser shows "Page not found":** Check exact URL: `file:///mnt/us/documents/custom-app/index.html` (three slashes after `file:`).

</details>

---

<div align="center">
Maintained by <a href="https://www.instagram.com/uideasofficial/"><strong>Daksh (@uideasofficial)</strong></a> · Community tools by <a href="https://kindlemodding.org">kindlemodding.org</a> & <a href="https://koreader.rocks">koreader.rocks</a>
</div>
