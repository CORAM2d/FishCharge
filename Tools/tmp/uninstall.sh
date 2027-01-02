A=$(uname -m); FISHCHARGE_ARCH=$A bash build.sh build 2>&1 | grep -E "warning|error"; S=build/FishCharge.app/Contents/Resources/service.sh; D="/Library/Application Support/FishCharge"; H=/Library/PrivilegedHelperTools/local.fishcharge.helper
left() { ls -d /Applications/FishCharge.app "$D" $H /Library/LaunchDaemons/local.fishcharge.helper.plist 2>/dev/null; echo "left: end"; }
echo BEGIN; sudo bash $S install "$PWD/build/FishCharge.app" "$USER"; echo "install $?"; echo '{"limit":80,"on":false}' | sudo tee "$D/native-limit.json"
time sudo bash -x $S uninstall 2>&1 | grep -E "release|rm"; left
echo "#### service of 1.20.1, script of 1.21.1"; git fetch -q --depth 1 origin tag v1.20.1; git worktree add -q /tmp/old v1.20.1; ( cd /tmp/old; FISHCHARGE_ARCH=$A bash build.sh build 2>&1 | grep error; sudo bash build/FishCharge.app/Contents/Resources/service.sh install /tmp/old/build/FishCharge.app "$USER"; echo "install $?" )
time sudo bash $S uninstall; echo "uninstall $?"; left; echo END
