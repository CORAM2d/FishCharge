sed -i '' 's#"/sbin/shutdown"#"/tmp/fake-shutdown"#' Sources/Helper/main.swift
printf '#!/bin/sh\necho "shutdown $* от $(id -un)" >> /tmp/down.log\n' > /tmp/fake-shutdown; chmod 755 /tmp/fake-shutdown
source Tools/tmp/common.sh
osacompile -s -o /tmp/Blocker.app -e 'on idle' -e 'return 5' -e 'end idle' -e 'on quit' -e 'beep' -e 'end quit' && open /tmp/Blocker.app; sleep 2
osascript -e 'tell application "TextEdit" to activate' -e 'tell application "TextEdit" to make new document with properties {text:"не сохранено"}' 2>&1 | head -3
start
osascript -e 'tell application "System Events" to set visible of process "FishCharge" to false' 2>/dev/null
ctl say '{"text":"⛔️ Выключить Mac"}' 2
ctl press '{"data":"cancel"}' 2
ctl say '{"text":"/shutdown"}' 2
ctl press '{"data":"down"}' 2
ctl press '{"data":"cancel"}' 5
ctl say '{"text":"/shutdown"}' 2
ctl press '{"data":"down"}' 9
echo "--- после просьбы о выключении"; shot shutdown; cat bot.log | tail -8
for i in $(seq 1 14); do sleep 4; date +%T; ps -axo comm | grep -E "FishCharge.app|TextEdit.app|Blocker.app" ; grep -q "force:" bot.log && break; done
shot blocked; finish
sudo log show --last 2m --predicate 'process == "loginwindow" OR process == "tccd"' --style compact 2>/dev/null | grep -i -E "shut|fishcharge|cancel|logout" | tail -25 | cut -c1-260
echo "--- принудительно"
ctl press '{"data":"force"}' 7; tail -5 bot.log; cat /tmp/down.log
