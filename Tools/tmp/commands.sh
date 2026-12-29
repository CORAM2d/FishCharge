source Tools/tmp/common.sh
ctl say '{"text":"🔒 Заблокировать","age":4000}' 0
ctl say '{"text":"просто текст","age":4000}' 0
start
C="/Library/Application Support/FishCharge/config.json"
ctl say '{"text":"/status"}' 7
ctl say '{"text":"/limit"}' 1
ctl press '{"data":"limit:60","chat":666}' 1; cat "$C"; echo " <- чужое нажатие"
ctl press '{"data":"full"}' 2; cat "$C"; echo
echo "80 1 1 1" > /tmp/battery; sleep 6; cat "/Library/Application Support/FishCharge/status.json"; echo " <- 80%, разовая зарядка"
ctl say '{"text":"/status"}' 7
echo "100 1 0 1" > /tmp/battery; sleep 11; cat "$C"; cat "/Library/Application Support/FishCharge/status.json"; echo " <- 100%"
ctl say '{"text":"🌙 Выключить экран"}' 11; pmset -g assertions | grep -i fishcharge
ctl say '{"text":"/status"}' 8
ctl say '{"text":"/screen_on"}' 5; pmset -g assertions | grep -i fishcharge
ctl say '{"text":"/lock"}' 6
finish
