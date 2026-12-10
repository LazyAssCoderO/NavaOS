# LunariaGlass OS (Phoenix Edition — Wine + Browser + Liquid UI)

Full bootable Debian 12 Live OS featuring the **LunariaGlass 60 FPS Liquid UI**, **Wine (`wine64` + `wine32`)** for running Windows `.exe` apps, **Firefox ESR** for web browsing & downloads, **NetworkManager (`nmtui`)** for Wi-Fi/Ethernet, **PCManFM** file manager, and the **Spotify Liquid Player** widget.

## Included Dock Apps
- **Apps (`◈`)**: Full-screen glass app grid
- **Browser (`🌐`)**: Launches Firefox ESR (downloads save to `/root/Downloads`)
- **Wine .EXE (`🍷`)**: Scans `/root/Downloads` for `.exe` files and launches them with Wine
- **Files (`📁`)**: Opens PCManFM file manager
- **Terminal (`>_`)**: Built-in Lunaria Terminal (or launch `xterm` for full CLI)
- **Wi-Fi (`📶`)**: Opens `nmtui` to connect to wireless networks
- **Spotify (`♫`)**: Liquid Player queue + live top-right widget
- **Settings (`⚙`)**: System overview

## Note on GitHub Upload
When uploading to GitHub via the web interface, hidden folders starting with `.` (`.github/workflows/build-iso.yml`) are skipped by drag-and-drop. Create `.github/workflows/build-iso.yml` via **Add file > Create new file** if it does not appear automatically.
