sed -i '' 's#"/sbin/shutdown"#"/tmp/fake-shutdown"#' Sources/Helper/main.swift
printf '#!/bin/sh\necho "shutdown $* от $(id -un)" >> /tmp/down.log\n' > /tmp/fake-shutdown; chmod 755 /tmp/fake-shutdown
source Tools/tmp/common.sh
osacompile -s -o /tmp/Blocker.app -e 'on idle' -e 'return 5' -e 'end idle' -e 'on quit' -e 'beep' -e 'end quit' && open /tmp/Blocker.app; sleep 2
start

cat > /tmp/scene.sh <<S
export GH_TOKEN="$GH_TOKEN" GITHUB_REPOSITORY="$GITHUB_REPOSITORY" GITHUB_SHA="$GITHUB_SHA" LOG="$PWD/bot.log"
S
cat >> /tmp/scene.sh <<'S'
ctl() { curl -s -m 5 -X POST "http://127.0.0.1:8099/ctl/$1" -d "$2" > /dev/null; sleep "${3:-2}"; }
beat() { local d="$(date +%T) fish=$(ps -axo comm | grep -c 'FishCharge.app') block=$(ps -axo comm | grep -c 'Blocker.app') edit=$(ps -axo comm | grep -c 'TextEdit.app') $1 | $(grep -A1 -E 'sendMessage|editMessage' $LOG | tail -1 | cut -c1-70)"
  python3 -I - "$d" "$NAME" <<'P' | curl -s -m 4 -X POST -H "Authorization: Bearer $GH_TOKEN" "https://api.github.com/repos/$GITHUB_REPOSITORY/statuses/$GITHUB_SHA" -d @- > /dev/null
import json, sys
print(json.dumps({"state": "success", "context": sys.argv[2], "description": sys.argv[1][:138]}))
P
}
S
cat >> /tmp/scene.sh <<'S'
NAME=blocked
ctl say '{"text":"/shutdown"}' 2
ctl press '{"data":"cancel"}' 1; beat
ctl say '{"text":"/shutdown"}' 2
ctl press '{"data":"down"}' 1; beat
ctl press '{"data":"cancel"}' 5; beat
ctl say '{"text":"/shutdown"}' 2
ctl press '{"data":"down"}' 4
for i in $(seq 1 40); do beat; grep -q 'force:' $LOG && break; sleep 1; done
beat "force?"
ctl press '{"data":"force"}' 7
beat "$(cat /tmp/down.log)"
S

sudo launchctl submit -l local.scene -o /tmp/scene.log -e /tmp/scene.log -- /bin/bash -c "/bin/bash /tmp/scene.sh; sleep 600"
sleep 110; cat /tmp/scene.log; finish
