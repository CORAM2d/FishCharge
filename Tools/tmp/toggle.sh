LANGUAGE=en
source Tools/tmp/common.sh
$D telegramControl -bool false
swiftc Tools/tmp/mouse.swift -o /tmp/mouse
ctl say '{"text":"/lock"}' 0
start
system_profiler SPDisplaysDataType | grep -i resolution
/tmp/mouse click 1137 951; sleep 4; shot on
/tmp/mouse scroll 960 700 -60; sleep 1; shot scrolled
defaults read local.fishcharge.app | grep -i telegram
finish
