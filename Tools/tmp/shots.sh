# Сборка и снимки для GitHub, как в build.yml, и текст релиза.
A=$(uname -m); sed -i '' "s/arm64-apple/$A-apple/" build.sh Tools/screenshots.sh; V=$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)
echo BEGIN; echo "$A $(sw_vers -productVersion) $V"
for s in *.sh Resources/*.sh Tools/*.sh; do bash -n "$s" || echo "BAD $s"; done; plutil -lint Resources/*.plist
bash build.sh build 2>&1 | grep -E "warning|error"; mkdir -p dist; ditto -c -k --keepParent build/FishCharge.app "dist/FishCharge-$V.zip"
bash Tools/screenshots.sh dist; echo "exit $?"; ls -l dist; cat build/FishCharge.app/Contents/Resources/service-version
python3 Tools/release_notes.py "$V" "dist/FishCharge-$V.zip" dist > notes.md; echo "exit $?"; head -60 notes.md
echo END
for f in dist/*.png; do n=$(basename $f .png); sips -s format jpeg -s formatOptions 60 -Z 900 $f --out /tmp/$n.jpg >/dev/null; base64 -i /tmp/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done
