sw_vers | tail -2; clang -fno-objc-arc -framework Foundation Tools/tmp/probe.m -o /tmp/probe || exit 1
lim() { perl -e 'alarm shift; exec @ARGV' "$@"; }
ps -axo user,pid,comm | grep -iE "powerui|powerd"; ls /System/Library/LaunchDaemons /System/Library/LaunchAgents | grep -iE "powerui|smartcharg"
echo "#### user"; lim 60 /tmp/probe list; echo "exit $?"
echo "#### root"; lim 60 sudo /tmp/probe; echo "exit $?"
echo "#### daemon"; sudo launchctl submit -l local.probe -o /tmp/d.log -e /tmp/d.log -- /bin/sh -c '/tmp/probe; echo "exit $?"; sleep 100'; sleep 12; cat /tmp/d.log
pmset -g battlimit; echo "exit $?"; ps -axo user,pid,comm | grep -iE "powerui"
sudo defaults read com.apple.smartcharging.topoffprotection; defaults read com.apple.smartcharging.topoffprotection
plutil -p /System/Library/LaunchDaemons/com.apple.powerui*.plist /System/Library/LaunchAgents/com.apple.[Pp]ower[Uu][Ii]*.plist 2>/dev/null | head -60
true
