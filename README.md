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
- **Telegram:** a copy of every notification through your own bot, and [control of the Mac](#telegram-control): status, charge limit, Low Power Mode, lock, screen and shutdown.
- **Low Power Mode** can be switched from the icon’s menu. At 50% charge, FishCharge asks whether to turn it on.
- **Updates from GitHub:** automatically at every start and once a day, or manually, with a button. Choose the mode in settings.
- **Energy use:** how much energy the whole Mac has used today or in any period.
- **Replaces the macOS battery icon** if you want: see [below](#replace-battery).
- **Launch at login.**
- **Interface languages:** English, Polish, Spanish, Japanese and Russian.

## Icon

| Look | Low Power Mode | Power |
|:---:|---|---|
| | **With fish** | |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-green-battery.png" width="66" alt="Green battery, black fish"> | off | on battery |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-green-charging.png" width="66" alt="Green battery, red fish"> | off | charger connected |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-yellow-battery.png" width="66" alt="Yellow battery, black fish"> | on | on battery |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-yellow-charging.png" width="66" alt="Yellow battery, red fish"> | on | charger connected |
| | **Classic** | |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-classic-battery.png" width="66" alt="Classic black battery without fish"> | off | on battery |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-classic-charging.png" width="66" alt="Classic battery with a bolt"> | off | charger connected |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-classic-hold.png" width="66" alt="Classic battery with a green bolt"> | off | charger connected, limit reached |
| <img src="docs/icon-classic-yellow-battery.png" width="66" alt="Classic yellow battery without fish"> | on | on battery |
| <img src="docs/icon-classic-yellow-charging.png" width="66" alt="Classic yellow battery with a bolt"> | on | charger connected |
| <img src="docs/icon-classic-yellow-hold.png" width="66" alt="Classic yellow battery with a green bolt"> | on | charger connected, limit reached |

The classic icon has no fish and follows macOS: white or black normally, yellow in Low Power Mode, red when macOS reports a low battery. While the charger is connected, it shows a bolt. Unlike macOS, the bolt turns green when the battery reaches the limit. Turn the classic icon on in settings.

<p align="center">
  <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/menu-en.png" alt="FishCharge menu with sample battery data">
</p>

<p align="center">
  <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/settings-en.png" width="440" alt="FishCharge settings with sample battery data">
</p>

<a id="replace-battery"></a>
### Instead of the macOS battery icon

Turn on **Replace the macOS battery icon** in settings. macOS hides its own battery icon, and the FishCharge icon moves right next to Control Center. No password is needed.

- When you quit FishCharge or turn the setting off, the macOS icon comes back. On macOS 26 it also stays if the FishCharge icon is switched off in **System Settings → Menu Bar**.
- You can still move the icon with ⌘ and the mouse. At the next start it returns to Control Center.
- Nothing can stand to the right of Control Center and the clock: macOS keeps that place for itself. On macOS 15 the Spotlight icon can also stay between FishCharge and Control Center.
- If the macOS icon does not come back, turn it on in **System Settings → Menu Bar** (**Control Center** before macOS 26).

## Installation

1. **Check whether you need Xcode.** For the ready-made app you need neither Xcode nor Terminal: go to step 2. Only if you want to build FishCharge from source code, first install Apple’s developer tools with `xcode-select --install` and follow [Build from source](#build-from-source).
2. Download `FishCharge-….zip` from [Releases](../../releases/latest) and double-click it to unzip. Do not choose “Source code”: it does not contain the ready-made app.
3. Open `FishCharge.app`.
4. The first time, macOS will block the app because it is not signed with a paid Apple Developer certificate. Click **Done**, not “Move to Trash”.
5. Open **System Settings → Privacy & Security**, scroll down to **Security** and click **Open Anyway**. Enter your password and confirm. The button is shown for about an hour after you try to open the app.
6. FishCharge will offer to install itself. Click **Install** and enter your administrator password in the system window. The app copies itself to Applications, installs the charging service, restarts and opens its settings. On macOS 27 the password window also warns that Apple could not verify the app: the reason is the same as in step 4. Then allow notifications.
7. Turn on launch at login in FishCharge settings, and set the built-in limit in macOS battery settings to 100% so the two limits don’t conflict.

Steps 4 and 5 follow [Apple’s instructions](https://support.apple.com/guide/mac-help/mh40616/mac). Do this only for apps you trust: the full source code of FishCharge is in this repository.

**No icon in the menu bar?** Open FishCharge again and its settings window will appear. The icon may be hidden behind the camera notch or, on macOS 26 and later, switched off in **System Settings → Menu Bar**.

**Update:** FishCharge 1.6 and later finds new versions itself. In automatic mode it checks at every start and once a day and installs them; in manual mode choose **Check for Updates…**. macOS asks for the password only when the charging service has changed. From 1.5 or earlier, quit FishCharge, download the new version as in step 2, open it and click **Install**.

**Check:** set the limit slightly below the current charge and plug in the cable. The menu should say that charging has stopped.

**Uninstall:** choose **Uninstall FishCharge…** in settings. It removes both the service and the app.

<a id="build-from-source"></a>
<details>
<summary><b>Build from source</b></summary>

Install Apple’s developer tools with `xcode-select --install`, download the source code and run in its folder:

```bash
bash install.sh
```
</details>

## Telegram notifications

1. Open [@BotFather](https://t.me/BotFather) in Telegram, send `/newbot` and copy the bot token.
2. In FishCharge settings, paste the token in the **Telegram** section and click **Connect**.
3. Telegram opens your bot. Press **Start** within 5 minutes.

Use **Send a Test Message** to check it. The token is kept in the macOS Keychain on your Mac. Do not share it: anyone who has it can control the bot. After an app update macOS may ask to allow access to the Keychain.

<a id="telegram-control"></a>
## Control from Telegram

It is off until you turn it on: connect the bot as above, then switch on **Control this Mac from Telegram** in settings. Buttons appear under the message field in Telegram, and the same commands are in the bot menu.

| Button | Command | What it does |
|---|---|---|
| Status | `/status` | charge and time left, power source and screen and for how long, lock, power draw and energy today, battery health, processor, memory, disk, heat, what prevents sleep, the heaviest programs |
| Low Power On, Low Power Off | `/lowpower_on`, `/lowpower_off` | switches Low Power Mode |
| Charge Limit | `/limit` | sets the limit or charges to 100% once |
| Lock | `/lock` | locks the screen |
| Screen Off, Screen On | `/screen_off`, `/screen_on` | turns the display off or on. After Screen Off the Mac stays awake for another hour so it can receive commands |
| Shut Down Mac | `/shutdown` | asks for confirmation and gives 30 seconds to cancel. If a program does not close, the bot offers to shut down without saving |

- **Security.** The bot obeys only the chat you connected. Anyone who can open your Telegram can use it too. The status, including the names of open programs, passes through Telegram’s servers.
- **Sleep.** A sleeping Mac does not answer, and with the lid closed it usually sleeps. Commands that arrive more than 2 minutes late are not carried out, and the bot says so. **Stay awake while the charger is connected** keeps the Mac reachable with the lid open.
- **Screen On** does not unlock the Mac: the password has to be entered on it.
- **After a shutdown** the Mac cannot be turned on from Telegram. The bot answers again after you log in, if FishCharge opens at login.
- **Updates** are not installed automatically while control is on: after an update macOS may ask for access to the bot token, and the bot stays silent until you answer on the Mac. FishCharge tells you when a new version is ready.
- **Several Macs** need a separate bot each.
- Lock uses an internal macOS function, because Apple offers no public one. A macOS update may break it.

## Energy use

FishCharge records how much energy the whole Mac uses. In settings, open **Energy Use** and choose one day or several days in the calendar. **Show in the menu** adds the total to the icon menu.

- **Measured** by the Mac’s power sensor while FishCharge is running, on battery and on the charger.
- **Estimated:** sleep on battery, from the charge used.
- **Not included:** sleep on the charger, adapter losses and battery charging.

The records stay on your Mac in `~/Library/Application Support/FishCharge/energy.json` and are removed when you uninstall the app from settings.

## How it works

A helper service running as root checks the charge every 5 seconds and controls the power controller (SMC). The menu bar app handles settings and notifications. The mode is chosen automatically:

- **Normal.** At the limit, charging stops and the Mac runs on mains power. The Mac does not charge while asleep.
- **Built-in macOS limit.** For firmware that blocks direct charging control, on macOS 26.4 or later and for limits of 80% or more. FishCharge passes your limit to macOS: the Mac stays on mains power, and the limit also works during sleep. If the charge is above the limit, macOS first lowers it, and the Mac may run on battery meanwhile. Charging resumes when the charge drops by more than 5%.
- **Adapter.** For such firmware with a limit below 80%, or when macOS does not accept the limit. At the limit the Mac switches to battery, and below it returns to mains power, so the battery goes through small cycles. During sleep the limit does not work, but macOS 26.4 or later stops charging at 80%. A Mac with its lid closed and an external display may fall asleep.

## Good to know

- FishCharge uses undocumented SMC keys and a private macOS interface for the built-in limit. A macOS update may change them and stop the limit from working.
- While FishCharge uses the built-in limit, it also changes the charge limit in the macOS battery settings. When you turn the limit off or remove the app, your earlier setting comes back.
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
