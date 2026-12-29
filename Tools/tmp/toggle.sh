LANGUAGE=en
source Tools/tmp/common.sh
$D telegramControl -bool false
ctl say '{"text":"/lock"}' 0
start
cat > /tmp/t.applescript <<'A'
on run a
tell application "System Events" to tell process "FishCharge"
  set boxes to {}
  repeat with e in entire contents of window 1
    try
      if role of e is "AXCheckBox" or role of e is "AXSwitch" then set end of boxes to e
    end try
  end repeat
  set n to 0
  repeat with e in boxes
    set n to n + 1
    set d to ""
    try
      set d to (name of e as text) & "|" & (description of e as text) & "|" & (value of e as text)
    end try
    log (n as text) & " " & d
  end repeat
  if (count of a) > 0 then click item ((item 1 of a) as integer) of boxes
end tell
end run
A
osascript /tmp/t.applescript 2>&1 | tail -25
osascript /tmp/t.applescript 10 2>&1 | tail -1; sleep 4; shot on
osascript /tmp/t.applescript 11 2>&1 | tail -14; sleep 2; pmset -g assertions | grep -i fishcharge; shot awake
osascript /tmp/t.applescript 10 2>&1 | tail -1; sleep 4; pmset -g assertions | grep -i fishcharge
defaults read local.fishcharge.app | grep -i telegram
finish
