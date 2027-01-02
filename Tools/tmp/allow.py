# allow.py <id> <true|false|show>: запись программы в настройке «Разрешить в строке меню».
import plistlib, os, sys, json
P = os.path.expanduser("~/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences/group.com.apple.controlcenter.plist")
d = plistlib.load(open(P, "rb")); v = d.get("trackedApplications")
kind = type(v).__name__; packed = None
if isinstance(v, bytes):
    try: v = plistlib.loads(v); packed = "plist"
    except Exception: v = json.loads(v); packed = "json"
print("   trackedApplications:", kind, packed, len(v or []))
me, what = sys.argv[1], sys.argv[2]
mine = [e for e in v or [] if isinstance(e, dict) and me in json.dumps(e, default=str)]
print("   mine:", json.dumps(mine, default=str)[:600])
if what == "show":
    print("   sample:", json.dumps((v or [])[:3], default=str)[:900]); sys.exit()
if v is None: v = []
if not mine:
    b = {"bundle": {"_0": me}}; mine = [{"isAllowed": True, "location": b, "menuItemLocations": [b]}]; v.extend(mine)
for e in mine: e["isAllowed"] = what == "true"
d["trackedApplications"] = v if packed is None else plistlib.dumps(v, fmt=plistlib.FMT_BINARY) if packed == "plist" else json.dumps(v).encode()
plistlib.dump(d, open(P, "wb"), fmt=plistlib.FMT_BINARY); print("   set", what)
