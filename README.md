# Kindle Jailbreak & E-Ink Desk Dashboard Setup

![License: MIT](https://img.shields.io/badge/License-MIT-black.svg)
![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS%20%7C%20Linux-black.svg)

Turn your Kindle from a locked-down e-reader into a zero-glare **e-ink personal desk dashboard** + **KOReader** powerhouse.

> **Important Note on USB Automation:**
> A PC script **cannot** zero-click jailbreak a Kindle over USB alone — Amazon requires on-device taps (Airplane Mode, firmware check, and running the exploit + hotfix on the Kindle screen).
> Once you complete the 5-minute on-device jailbreak below, plug your Kindle in via USB and run `setup.ps1` (Windows) or `setup.sh` (macOS/Linux) to **automatically detect your Kindle, download the latest KOReader release, and install the e-ink desk dashboard**.

---

## Step 1: Lock Down Updates (Do This First)

1. Turn **Airplane Mode ON** on your Kindle immediately.
   *(Amazon pushes silent OTA updates like `5.18.6+` / `5.19+` that patch jailbreak exploits.)*
2. Check your firmware version: **Settings → Device Options → Device Info → Firmware Version**.

---

## Step 2: Jailbreak On-Device (Official Community Methods)

Use the official **[KindleModding Wiki](https://kindlemodding.org)** to match your exact firmware:

| Method | Best For | Notes |
| --- | --- | --- |
| **Sanctuary** | Firmware `5.16.4 – 5.18.3` | Browser-only via Silk browser (no PC needed for exploit) |
| **AdBreak** | Firmware `5.18.1 – 5.18.5.0.1` | Works on ad-supported Kindles |
| **WinterBreak** | Older & supported models | Classic reliable exploit chain |

After running the exploit:
1. Install the **Hotfix** package (`Update Your Kindle` in Device Options).
2. Install **KUAL** (Kindle Unified Application Launcher) + **MRPI**.
3. Enable the **OTA Update Blocker** so Amazon never patches your device.

---

## Step 3: Plug In USB & Run Auto-Setup

Connect your Kindle to your PC with a data USB cable, then run the setup script for your OS.

### Windows (PowerShell)
```powershell
git clone https://github.com/IntellectDaksh/kindle-jailbreak-guide.git
cd kindle-jailbreak-guide
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

### macOS / Linux
```bash
git clone https://github.com/IntellectDaksh/kindle-jailbreak-guide.git
cd kindle-jailbreak-guide
chmod +x setup.sh
./setup.sh
```

**What the script automates over USB:**
1. Auto-detects your mounted Kindle drive (waits until you plug it in).
2. Fetches the latest official **KOReader** Kindle build from GitHub Releases.
3. Extracts KOReader onto your Kindle without touching your existing books.
4. Copies the included monochrome **E-Ink Desk Dashboard** (`dashboard/index.html`) to your Kindle.

---

## Step 4: Turn It Into Your Desk Dashboard

You have two easy options after setup:
1. **Included Offline/Local Dashboard:** Open `dashboard/index.html` (or use **KUAL** / Kindle browser) for a crisp, high-contrast monochrome clock, daily tasks, and studio focus board.
2. **Web Dashboards:** Try **[ReKindle](https://rekindle.ink)** or **Home Assistant** (`hass-lovelace-kindle-screensaver`) for smart-home widgets.

---

## Credits & Safety
- All jailbreak exploits, hotfixes, and KOReader are maintained by the open-source Kindle modding community (**[kindlemodding.org](https://kindlemodding.org)**, **[koreader.rocks](https://koreader.rocks)**).
- Always back up your `documents/` folder before modifying system files.
- Built for the `@uideasofficial` community.
