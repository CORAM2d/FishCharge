# Настоящий код службы с условным SMC и условной батареей: наборы ключей разных процессоров и прошивок.
import json, os, signal, subprocess, sys, tempfile, time
W = tempfile.mkdtemp()
def patch(src, pairs):
    s = open(src, encoding="utf-8").read()
    for a, b in pairs:
        assert s.count(a) == 1, (src, a, s.count(a)); s = s.replace(a, b)
    out = os.path.join(W, src.replace("/", "_") if not src.endswith("Helper/main.swift") else "main.swift"); open(out, "w", encoding="utf-8").write(s); return out
files = [
    patch("Sources/Helper/SMC.swift", [("guard service != 0 else { return nil }", "guard service == 12345 else { return }"),
        ("IOConnectCallStructMethod(connection, 2, &input, 80, &output, &size)", "Fake.call(connection, 2, &input, 80, &output, &size)")]),
    patch("Sources/Helper/main.swift", [("repeating: .seconds(5)", "repeating: .milliseconds(300)"),
        ("dispatchMain()", "signal(SIGUSR1, SIG_IGN); let nap = DispatchSource.makeSignalSource(signal: SIGUSR1, queue: .main); nap.setEventHandler { timer.suspend(); controller.willSleep() }; nap.resume()\nFake.save()\ndispatchMain()")]),
    patch("Sources/Shared/Shared.swift", [('"/Library/Application Support/FishCharge"', "Fake.dir"),
        ("static func read() -> BatteryState? {", 'static func read() -> BatteryState? { if let t = try? String(contentsOfFile: Fake.dir + "/battery", encoding: .utf8), let p = Int(t) { return BatteryState(percent: p, onAC: true, charging: true, pluggedIn: true) }; return nil\n}\nstatic func realRead() -> BatteryState? {')]),
    "Tools/tmp/fake.swift"]
B = os.path.join(W, "helper")
subprocess.run(["xcrun", "swiftc", "-O", "-swift-version", "5", "-target", os.uname().machine + "-apple-macos13.0", *files, "-o", B], check=True)
OLD = "CH0B:1:rw,CH0C:1:rw,CH0I:1:rw"; NEW = "CHTE:4:rw,CHIE:1:rw"
cases = [  # название, ключи, ожидаемый режим, ключи при удержании, при разрешённой зарядке
    ("older firmware (CH0B+CH0C)", OLD, "charge", "CH0B=02 CH0C=02 CH0I=00", "CH0B=00 CH0C=00 CH0I=00"),
    ("macOS 26 firmware (CHTE)", NEW, "charge", "CHIE=00 CHTE=01000000", "CHIE=00 CHTE=00000000"),
    ("both sets", OLD + "," + NEW, "charge", "CH0B=00 CH0C=00 CH0I=00 CHIE=00 CHTE=01000000", "CH0B=00 CH0C=00 CH0I=00 CHIE=00 CHTE=00000000"),
    ("26.7 / 27 firmware (empty keys, CHIE only)", "CH0B:0:rw,CH0C:0:rw,CHTE:0:rw,CH0I:0:rw,CH0J:1:no,bfF0:1:no,bfD0:1:no,bfE0:1:no,CHIE:1:rw", "adapter", "CHIE=08", "CHIE=00"),
    ("CHTE is read only", "CHTE:4:ro,CHIE:1:rw", "adapter", "CHIE=08 CHTE=00000000", "CHIE=00 CHTE=00000000"),
    ("CH0B is read only, CH0I", "CH0B:1:ro,CH0C:1:ro,CH0I:1:rw", "adapter", "CH0B=00 CH0C=00 CH0I=01", "CH0B=00 CH0C=00 CH0I=00"),
    ("no keys at all", "PSTR:4:ro", "none", None, None)]
bad = 0
for name, keys, mode, held, free in cases:
    print("== " + name); d = tempfile.mkdtemp(); wr = lambda f, t: open(os.path.join(d, f), "w").write(t)
    rd = lambda f: open(os.path.join(d, f)).read()
    wr("config.json", '{"enabled":true,"limit":80,"resumeGap":5}'); wr("battery", "60")
    p = subprocess.Popen([B], env={**os.environ, "FAKE": keys, "FAKE_DIR": d})
    def check(what, want_keys, want_hold=None, asleep=False):
        global bad
        time.sleep(1.2); got = rd("keys").strip(); show = [x for x in got.split() if not x.startswith("bf") and not x.startswith("CH0J")]; got = " ".join(show)
        st = json.loads(rd("status.json")) if os.path.exists(os.path.join(d, "status.json")) else {}
        ok = p.poll() is None or asleep
        if want_keys is not None: ok = ok and got == want_keys
        if want_hold is not None: ok = ok and st.get("mode") == real and st.get("holding") == want_hold and st.get("error") == (None if mode != "none" else "unsupported")
        bad += not ok; print(f"   {'ok  ' if ok else 'FAIL'} {what}: {got} | {({k: v for k, v in st.items() if k != 'updated'})}")
    real = mode
    # Отказ в записи виден только при первом удержании, до него режим ещё "charge".
    late = "read only" in name
    if late: real = "charge"
    check("60%, charging", free, False)
    real = mode
    for pct, hold in ((79, False), (80, True), (77, True), (75, False), (78, False), (81, True)):
        if late and pct == 79: continue
        wr("battery", str(pct)); check(f"{pct}%", held if hold else free, hold if mode != "none" else False)
    wr("config.json", '{"enabled":false,"limit":80,"resumeGap":5}'); check("limit switched off at 81%", free, None)
    wr("config.json", '{"enabled":true,"limit":80,"resumeGap":5}'); check("limit on again", held, True if mode != "none" else False)
    if mode == "charge": p.send_signal(signal.SIGUSR1); check("sleep: charging stays forbidden", held)
    elif mode == "adapter": p.send_signal(signal.SIGUSR1); check("sleep: adapter is back", free)
    p.send_signal(signal.SIGTERM)
    try: code = p.wait(5)
    except subprocess.TimeoutExpired: p.kill(); code = "hung"
    bad += code != 0; check(f"service stopped (exit {code})", free, None, True)
print("SIMULATION:", "all ok" if not bad else f"{bad} FAILED"); sys.exit(bool(bad))
