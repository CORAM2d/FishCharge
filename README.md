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
  <a href="https://github.com/CORAM2d/FishCharge/archive/refs/heads/main.zip"><b>Download</b></a> ·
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

## Installation

The app is compiled from source on your own Mac.

1. Install Apple’s developer tools (only once):
   ```bash
   xcode-select --install
   ```
2. Download the [source archive](https://github.com/CORAM2d/FishCharge/archive/refs/heads/main.zip) and unzip it into Downloads. You get a `FishCharge-main` folder.
3. Run the installer in Terminal, enter your administrator password and allow notifications:
   ```bash
   bash ~/Downloads/FishCharge-main/install.sh
   ```
4. Turn on launch at login in FishCharge settings.
5. In macOS battery settings, set the built-in charge limit to 100% so the two limits don’t conflict.

**Update:** delete the old `FishCharge-main` folder from Downloads, unzip the new archive and repeat step 3.

**Check:** set the limit slightly below the current charge and plug in the cable. The menu should say that charging has stopped.

**Uninstall:** turn off launch at login in FishCharge settings, then run `bash ~/Downloads/FishCharge-main/uninstall.sh`.

## How it works

A helper service running as root checks the charge every 5 seconds and controls the power controller (SMC). The menu bar app handles settings and notifications. The mode is chosen automatically:

- **Normal.** At the limit, charging stops and the Mac runs on mains power. The Mac does not charge while asleep.
- **Adapter.** For firmware that blocks direct charging control. At the limit the Mac switches to battery, and below it returns to mains power, so the battery goes through small cycles. The limit does not work during sleep, and a Mac with its lid closed and an external display may fall asleep.

## Good to know

- FishCharge uses undocumented SMC keys. A macOS update may change them and stop the limit from working.
- macOS 26.4 and later has a [built-in charge limit](https://support.apple.com/102338) from 80 to 100%. If that is enough for you, it is more reliable than third-party apps.
- The app is not affiliated with Apple and comes with no warranty.

## Troubleshooting

Check the service log at `/var/log/fishcharge.log`. Then open an [issue](../../issues) with your Mac model, macOS version and the Terminal output.

## Project structure

```
Sources/App/      menu bar app
Sources/Helper/   service that controls charging
Sources/Shared/   shared settings and battery reading
Resources/        icon, Info.plist, service definition
docs/             images for this page
build.sh          builds FishCharge.app
install.sh        build and install
uninstall.sh      uninstall
```

## License

[MIT](LICENSE) © 2026 CORAM2d
