source Tools/tmp/common.sh
ctl say '{"text":"🔒 Заблокировать","age":4000}' 0
ctl say '{"text":"просто текст","age":4000}' 0
start
ctl say '{"text":"/status","chat":666}' 1
ctl press '{"raw":"limit:60","data":""}' 1 2>/dev/null
ctl say '{"text":"📊 Состояние"}' 9
ctl say '{"text":"🔋 Лимит заряда"}' 2
ctl press '{"data":"limit:60"}' 2; cat "/Library/Application Support/FishCharge/config.json"; echo
ctl press '{"data":"full"}' 2; cat "/Library/Application Support/FishCharge/config.json"; echo
cat "/Library/Application Support/FishCharge/status.json"; echo
ctl say '{"text":"/lowpower_on"}' 14
ctl say '{"text":"🌙 Выключить экран"}' 5; pmset -g assertions | grep -i fishcharge
ctl say '{"text":"/status"}' 8
ctl say '{"text":"/screen_on"}' 4; pmset -g assertions | grep -i fishcharge || echo "запрет сна снят"
ctl say '{"text":"/lock"}' 7; shot lock
ctl say '{"text":"/status"}' 8
ctl say '{"text":"Status"}' 2
finish
pmset -g log | grep -E 'Display is turned|Using (AC|Batt|BATT)' | tail -5
/usr/bin/top -l 2 -s 1 -stats pid,cpu,power,command | grep -A6 '^PID' | tail -7
