<p align="center"><b>English</b> · <a href="README.pl.md">Polski</a> · <a href="README.ru.md">Русский</a></p>

<p align="center">
  <img src="docs/icon.png" width="128" alt="FishCharge icon">
</p>

<h1 align="center">FishCharge</h1>

<p align="center">
  Caps your MacBook battery charge and shows it with a little fish in the menu bar.<br>
  <b>Apple silicon · macOS 13 or later · Swift</b>
</p>

<p align="center">
  <a href="../../releases/latest"><b>Download</b></a> ·
  <a href="#installation">Installation</a> ·
  <a href="CHANGELOG.md">What’s new</a>
</p>

## Features

- **Charge limit** from 50 to 100%. It works even when the app is closed.
- **Notifications** when the limit is reached and when the battery drops to 20%.
- **Low Power Mode** can be switched from the icon’s menu. At 50% charge, FishCharge asks whether to turn it on.
- **Launch at login.**
- **Interface languages:** English, Polish, Spanish, Japanese and Russian.

## Icon

| Look | Low Power Mode | Power |
|:---:|---|---|
| <img src="docs/status-green-battery.png" width="66" alt="Green battery, black fish"> | off | on battery |
| <img src="docs/status-green-charging.png" width="66" alt="Green battery, red fish"> | off | charger connected |
| <img src="docs/status-yellow-battery.png" width="66" alt="Yellow battery, black fish"> | on | on battery |
| <img src="docs/status-yellow-charging.png" width="66" alt="Yellow battery, red fish"> | on | charger connected |

<p align="center">
  <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/settings-en.png" width="440" alt="FishCharge settings with sample battery data">
</p>

## Installation

Terminal is not needed.

1. Download `FishCharge-….zip` from [Releases](../../releases/latest) and double-click it to unzip.
2. Open `FishCharge.app`.
3. The first time, macOS will block the app because it is not signed with a paid Apple Developer certificate. Click **Done**, not “Move to Trash”.
4. Open **System Settings → Privacy & Security**, scroll down to **Security** and click **Open Anyway**. Enter your password and confirm. The button is shown for about an hour after you try to open the app.
5. FishCharge will offer to install itself. Click **Install** and enter your administrator password in the system window. The app copies itself to Applications, installs the charging service and restarts. Then allow notifications.
6. Turn on launch at login in FishCharge settings, and set the built-in limit in macOS battery settings to 100% so the two limits don’t conflict.

Steps 3 and 4 follow [Apple’s instructions](https://support.apple.com/guide/mac-help/mh40616/mac). Do this only for apps you trust: the full source code of FishCharge is in this repository.

**Update:** quit FishCharge, then download and open the new version and click **Install**. macOS may ask for steps 3 and 4 again.

**Check:** set the limit slightly below the current charge and plug in the cable. The menu should say that charging has stopped.

**Uninstall:** choose **Uninstall FishCharge…** in settings. It removes both the service and the app.

<details>
<summary><b>Build from source</b></summary>

Install Apple’s developer tools with `xcode-select --install`, download the source code and run in its folder:

```bash
bash install.sh
```
</details>

## How it works

A helper service running as root checks the charge every 5 seconds and controls the power controller (SMC). The menu bar app handles settings and notifications. The mode is chosen automatically:

- **Normal.** At the limit, charging stops and the Mac runs on mains power. The Mac does not charge while asleep.
- **Adapter.** For firmware that blocks direct charging control. At the limit the Mac switches to battery, and below it returns to mains power, so the battery goes through small cycles. The limit does not work during sleep, and a Mac with its lid closed and an external display may fall asleep.

## Good to know

- FishCharge uses undocumented SMC keys. A macOS update may change them and stop the limit from working.
- macOS 26.4 and later has a [built-in charge limit](https://support.apple.com/102338) from 80 to 100%. If that is enough for you, it is more reliable than third-party apps.
- The app is not affiliated with Apple and comes with no warranty.

## Troubleshooting

Check the service log at `/var/log/fishcharge.log`. If **Install or Repair…** in settings does not help, open an [issue](../../issues) with your Mac model and macOS version.

## Project structure

```
Sources/App/      menu bar app
Sources/Helper/   service that controls charging
Sources/Shared/   shared settings and battery reading
Resources/        icon, Info.plist, service definition
Tools/            release screenshots and notes
docs/             images for this page
build.sh          build FishCharge.app
install.sh        build and install
uninstall.sh      uninstall
```

## License

[MIT](LICENSE) © 2026 CORAM2d
