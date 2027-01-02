# What’s new

## 1.21.2
- FishCharge can replace the macOS battery icon. Turn on **Replace the macOS battery icon** in settings, in the General section: it is off by default.
- macOS hides its own battery icon, and the FishCharge icon moves right next to Control Center. It returns to that place at every start.
- When you quit FishCharge or turn the setting off, the macOS icon comes back. On macOS 26 it also stays if the FishCharge icon is switched off in System Settings → Menu Bar.
- Not yet confirmed on a real MacBook: it was tested on GitHub’s Macs with macOS 15, 26 and 27 and a simulated battery.

## 1.21.1
- On Macs whose firmware no longer lets apps stop charging, the Mac now stays on mains power at the limit. Before, it switched to battery with the charger connected and charged again at about 75%.
- For this, FishCharge uses the built-in macOS limit: macOS 26.4 or later, limits from 80 to 100%. It also works during sleep.
- If the charge is above the limit, macOS first lowers it to the limit, and the Mac may run on battery meanwhile.
- With a limit below 80%, such Macs still switch to battery, because macOS does not accept a lower limit. Settings explain this. During sleep, charging now stops at 80%.
- When you turn the limit off or remove FishCharge, your earlier charge limit in the macOS settings comes back.
- Other Macs work as before.
- The charging service has changed, so macOS will ask for the administrator password once during this update.
- Not yet confirmed on a real MacBook: the built-in limit with a real battery.

## 1.20.1
- Control the Mac from Telegram through your own bot. Turn it on in settings, in the Telegram section: it is off by default.
- Commands: computer status, Low Power Mode on and off, charge limit, one-time charge to 100%, lock, screen off and on, shutdown.
- Shutdown asks for confirmation and gives 30 seconds to cancel. If a program does not close because of an unsaved document, the bot offers to shut down without saving.
- Commands sent while the Mac was asleep are not carried out if they are more than 2 minutes late.
- After the command to turn the screen off, the Mac stays awake for another hour. A separate setting keeps it awake while the charger is connected.
- While control is on, new versions wait for you to install them: after an update macOS may ask for access to the bot token, and the bot stays silent until you answer.
- The charging service has changed, so macOS will ask for the administrator password once during this update.
- Not yet confirmed on a real MacBook: the commands with a real battery and a real Telegram bot.

## 1.19.1
- Opening FishCharge by hand always shows a window: the offer to install it, or settings. Before, when the icon was not visible in the menu bar, it looked as if the app had not started.
- The first start no longer waits for the macOS icon service. When that service did not respond, neither a window nor the icon appeared.
- The installation window stays on the screen while macOS asks for the password, and you can try again if you cancel.
- When there is no room for the icon in the menu bar, or it is switched off in macOS 26 settings, FishCharge settings explain what to do.
- In automatic mode FishCharge also checks for updates at every start, not only once a day. Installation waits while the settings window is open.
- ⌘V, ⌘C, ⌘A and ⌘W now work in settings, so you can paste the Telegram token from the keyboard.
- Not yet confirmed on a real MacBook: the first start and the hint about the icon.

## 1.18.3
- Classic icon: a bolt instead of the plug. It is shown while the charger is connected and turns green when the battery reaches your limit, or 100% if the limit is off.
- Not yet confirmed on a real MacBook: the green bolt.

## 1.18.2
- New “Energy Use” section in settings: FishCharge records how much energy the whole Mac uses. Choose one day or several days in the calendar; today is the default.
- The total for the chosen period can be shown in the menu, under the charging status.
- Counted while FishCharge is running, on battery and on the charger. Sleep on battery is estimated from the charge used. Sleep on the charger, adapter losses and battery charging are not included.
- Not yet confirmed on a real MacBook: the power sensor readings and the sleep estimate.

## 1.18.1
- Notifications in Telegram through your own bot, set up in settings. The bot token is kept in the macOS Keychain.
- The classic icon now follows the macOS colors: white or black normally, yellow in Low Power Mode, red when macOS reports a low battery. While the charger is connected but charging is stopped, it shows a plug instead of the bolt.
- On battery, the menu shows the charge limit instead of “Charging to 80%”.
- The fish on the app icon now smiles.
- Not yet confirmed on a real MacBook: Telegram messages, the red color and the plug.

## 1.6
- Updates from GitHub: automatically once a day, or manually with a button. Choose the mode in settings. The downloaded archive is verified before installation, and the password is needed only when the charging service has changed.
- “Settings…” is now at the bottom of the icon menu, right above “Quit”.
- Classic icon without the fish, a switch in settings: digits only on battery, digits and a bolt when the charger is connected, colors as in macOS.
- The digits now sit on the same pixel line as on the macOS battery and have the same weight; the empty part of the battery is brighter.
- Charge limit tested on a real MacBook: charging stopped at 80%, also with the built-in macOS limit set to 85%.
- Automatic update without a password tested on a GitHub build Mac. Not yet confirmed: an update that needs the password, and any update on a real MacBook.

## 1.5
- Installation without Terminal: the app installs and updates its charging service itself, and macOS asks for the password in its own window.
- Uninstall from settings.
- Tested on a real MacBook: 1.5 runs, and the charge limit worked in earlier versions.

## 1.4
- The menu bar icon now matches the size, corners and font of the macOS battery and has no outline. The fish and the digits are centered.

## 1.3
- Interface language in settings: English, Polish, Spanish, Japanese or Russian. Until you choose one, the system language is used, or English if it is not on the list.
- The install and uninstall scripts print messages in Russian if that is the system language, otherwise in English.

## 1.2
- The menu bar icon has a constant size. The charge is shown as a number without the % sign.
- The fish is red when the charger is connected and black on battery.

## 1.1
- New icon: an upright fish and the charge inside the battery. The battery is yellow when Low Power Mode is on and green when it is off.
- Version number in settings.

## 1.0
- First version: charge limit, notifications, Low Power Mode and launch at login.
