source Tools/tmp/common.sh
beat() { curl -s -m 4 -X POST -H "Authorization: Bearer $GH_TOKEN" "https://api.github.com/repos/$GITHUB_REPOSITORY/statuses/$GITHUB_SHA" \
  -d "{\"state\":\"success\",\"context\":\"real\",\"description\":\"$(date +%T) $1\"}" > /dev/null; }
start
ctl say '{"text":"/shutdown"}' 2
beat "asked $(grep -c 'down:' bot.log)"
ctl press '{"data":"down"}' 3
for i in $(seq 1 40); do beat "alive: $(ps -axo comm | grep -c -E 'FishCharge.app') now: $(grep -c 'Выключаю' bot.log)"; sleep 0.5; done
finish; beat "MAC STAYED ON"
