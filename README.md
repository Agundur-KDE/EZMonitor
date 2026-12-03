<div align="center">
  <img src="icons/sc-apps-ezmonitor.svg" width="96" alt="EZMonitor icon">
  <h1>EZMonitor</h1>
  <a href="https://kde.org/de/">
    <img src="https://img.shields.io/badge/KDE_Plasma-6.1+-blue?style=flat&logo=kde" alt="KDE Plasma">
  </a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.html">
    <img src="https://img.shields.io/badge/License-GPLv3-blue.svg" alt="License: GPLv3">
  </a>
  <a href="https://build.opensuse.org/package/show/home:Agundur/EZMonitor">
    <img src="https://build.opensuse.org/projects/home:Agundur/packages/EZMonitor/badge.svg?type=default" alt="OBS build result">
  </a>
  <a href="https://paypal.me/agundur">
    <img src="https://img.shields.io/badge/donate-PayPal-%2337a556" alt="Donate via PayPal">
  </a>
</div>

## Description

EZMonitor is a lightweight KDE Plasma 6 widget that displays real-time data
from your solar inverter.

EZMonitor connects to the local JSON API of an APsystems EZ1 microinverter.

- A live gauge shows total output in watts, with separate readings for both
  panels. Power readings refresh every 10 seconds.
- The widget shows today's energy yield in kWh.
- A 24-hour power chart shows 5-minute averages.

The widget stores 5-minute power averages for both panels in a local SQLite
database, keyed by inverter address and port. The chart shows the latest
24 hours. Older averages remain in the database across restarts without automatic
deletion. Recording runs while the widget is active and the inverter is reachable.
For each local calendar day, the database also keeps the latest positive daily
yield reported by the inverter. Zero readings and failed requests leave the
stored daily yield intact. In the widget settings, open **Data** to export
daily yields to CSV, with one row per day and inverter. You can also clear the
local power history and daily yields there after confirmation.
The SQLite file may retain freed space to reuse for future measurements.

Installations from a `.plasmoid` also need Qt Quick Local Storage and the Qt
SQLite driver. CSV export also uses Plasma 5 Support. On openSUSE the SQLite dependencies are `qt6-declarative-imports` and
`qt6-sql-sqlite`. On Debian they are `qml6-module-qtquick-localstorage` and
`libqt6sql6-sqlite`.

## Features

- Built with pure QML – no C++ or Python dependencies
- Compatible with Plasma 6
- Uses standard HTTP API (see: [APsystems EZ1 API Manual](https://forum.iobroker.net/assets/uploads/files/1701255814508-apsystems-ez1-local-api-user-manual.pdf))
- Clean UI for live monitoring

## Screenshots

### Live power and 24-hour history

![EZMonitor showing 672 W total output, both panel readings, daily yield, and a 24-hour power chart](ezmonitor-power-history.png)

The widget screenshot uses simulated solar readings.

### Data settings

![EZMonitor Data settings with buttons to export daily yields as CSV and delete local history](ezmonitor-data-settings.png)

## Install

Easiest: **"Get New Widgets"** in System Settings, or grab the `.plasmoid`
from the [latest release](https://github.com/Agundur-KDE/EZMonitor/releases/latest)
and:
```bash
kpackagetool6 --type Plasma/Applet --install ezmonitor-*.plasmoid
```

Also available as a proper package, if you'd rather have `zypper`/`apt`
manage updates:

Choose the repository for your installed distribution. Add it only once; the same repository provides the other Agundur packages too.

**openSUSE Tumbleweed:**

```bash
sudo zypper ar -f https://download.opensuse.org/repositories/home:/Agundur/openSUSE_Tumbleweed/home:Agundur.repo
sudo zypper --gpg-auto-import-keys ref
sudo zypper in ezmonitor
```

**openSUSE Leap 16.1:**

```bash
sudo zypper ar -f https://download.opensuse.org/repositories/home:/Agundur/16.1/home:Agundur.repo
sudo zypper --gpg-auto-import-keys ref
sudo zypper in ezmonitor
```

**openSUSE Leap 16.0:**

```bash
sudo zypper ar -f https://download.opensuse.org/repositories/home:/Agundur/16.0/home:Agundur.repo
sudo zypper --gpg-auto-import-keys ref
sudo zypper in ezmonitor
```

**openSUSE Slowroll (x86_64):**

```bash
sudo zypper ar -f https://download.opensuse.org/repositories/home:/Agundur/openSUSE_Slowroll/home:Agundur.repo
sudo zypper --gpg-auto-import-keys ref
sudo zypper in ezmonitor
```

For Debian/Ubuntu, download the `.deb` from the latest release above.

Or straight from source, no build step needed:
```bash
git clone https://github.com/Agundur-KDE/EZMonitor.git
kpackagetool6 --type Plasma/Applet --install EZMonitor/package/
```

## Usage

Enable the local API of your APsystems EZ1-M, then add the plasmoid to
your desktop and enjoy.

## Tested Hardware

EZMonitor has been tested successfully with the APSystems EZ1-M Micro
Inverter, and has been used in daily production environments.

Using the link above helps support further development of EZMonitor, at
no additional cost to you.

## Support

Open an issue: [EZMonitor Issues](https://github.com/Agundur-KDE/EZMonitor/issues)

## Contributing

Fork and adapt freely.

## License

GPL-3.0-or-later
