source Tools/tmp/common.sh
start
ctl say '{"text":"/shutdown"}' 2
ctl press '{"data":"down"}' 6
tail -4 bot.log
for i in $(seq 1 40); do date +%T; pgrep -lx FishCharge; sleep 1; done
finish; echo "MAC НЕ ВЫКЛЮЧИЛСЯ"
