# Настоящий код службы с условными SMC, батареей и агентом macOS.
import json, os, signal, subprocess, sys, tempfile, threading, time, traceback
from concurrent.futures import ThreadPoolExecutor
W = tempfile.mkdtemp()
def patch(src, pairs):
    s = open(src, encoding="utf-8").read()
    for a, b in pairs:
        assert s.count(a) == 1, (src, a, s.count(a)); s = s.replace(a, b)
    out = os.path.join(W, "main.swift" if src.endswith("Helper/main.swift") else src.replace("/", "_")); open(out, "w", encoding="utf-8").write(s); return out
files = [
    patch("Sources/Helper/SMC.swift", [("guard service != 0 else { return nil }", "guard service == 12345 else { return }"),
        ("IOConnectCallStructMethod(connection, 2, &input, 80, &output, &size)", "Fake.call(connection, 2, &input, 80, &output, &size)")]),
    patch("Sources/Helper/main.swift", [("repeating: .seconds(5)", "repeating: .milliseconds(200)"),
        ("dispatchMain()", "signal(SIGUSR1, SIG_IGN); let nap = DispatchSource.makeSignalSource(signal: SIGUSR1, queue: .main); nap.setEventHandler { timer.suspend(); controller.willSleep() }; nap.resume()\nFake.save()\ndispatchMain()")]),
    patch("Sources/Helper/NativeLimit.swift", [("{ PowerUIAgent() }", "{ FakeAgent() }"), ("> 15 {", "> 5 {"), ("? 600 : 30", "? 2.5 : 0.6")]),
    patch("Sources/Shared/Shared.swift", [('"/Library/Application Support/FishCharge"', "Fake.dir"),
        ("static func read() -> BatteryState? {", 'static func read() -> BatteryState? { if let t = try? String(contentsOfFile: Fake.dir + "/battery", encoding: .utf8) { let n = t.split(separator: " ").compactMap { Int($0) }; if n.count == 3 { return BatteryState(percent: n[0], onAC: true, charging: n[1] == 1, pluggedIn: n[2] == 1) } }; return nil\n}\nstatic func realRead() -> BatteryState? {')]),
    "Tools/tmp/fake.swift"]
B = os.path.join(W, "helper")
t0 = time.time()
subprocess.run(["xcrun", "swiftc", os.environ.get("OPT", "-O"), "-swift-version", "5", "-target", os.uname().machine + "-apple-macos13.0", *files, "-o", B], check=True)
print(f"compiled in {time.time() - t0:.0f} s", flush=True)
OLD = "CH0B:1:rw,CH0C:1:rw,CH0I:1:rw"; NEW = "CHTE:4:rw,CHIE:1:rw"
GATED = "CH0B:0:rw,CH0C:0:rw,CHTE:0:rw,CH0I:0:rw,CH0J:1:no,bfF0:1:no,bfD0:1:no,bfE0:1:no,CHIE:1:rw"

RUNS = []
class Run:
    def __init__(self, name, keys, native="none", prior=None):
        self.name, self.out, self.bad = name, [f"== {name} [agent: {native}{', was ' + prior if prior else ''}]"], 0
        self.d = tempfile.mkdtemp(); self.env = {**os.environ, "FAKE": keys, "FAKE_DIR": self.d, "NATIVE": native}
        if prior: self.w("agent", prior)
        self.cfg(80); self.w("battery", "60 1 1"); self.p = subprocess.Popen([B], env=self.env, stdout=open(self.d + "/service.log", "w"), stderr=subprocess.STDOUT); RUNS.append(self)
    def w(self, f, t):
        p = os.path.join(self.d, f); open(p + ".new", "w").write(t); os.replace(p + ".new", p)
    def r(self, f):
        try: return open(os.path.join(self.d, f)).read().strip()
        except FileNotFoundError: return ""
    def cfg(self, limit, on=True, **more): self.w("config.json", json.dumps({"enabled": on, "limit": limit, "resumeGap": 5, **more}))
    def see(self, what, battery=None, wait=6, **want):
        if battery: self.w("battery", battery)
        end = time.time() + wait; settle = time.time() + 0.9
        while True:     # ждёт нужное состояние, затем проверяет, что оно не меняется
            keys = dict(x.split("=") for x in self.r("keys").split()); st = json.loads(self.r("status.json") or "{}")
            got = {"mode": st.get("mode"), "hold": st.get("holding"), "error": st.get("error"), "native": st.get("nativeLimit"), "agent": self.r("agent"), **{k: int(v[:2], 16) for k, v in keys.items()}}
            ok = all(got.get(k) == v for k, v in want.items())
            if (ok and time.time() > settle) or time.time() > end: break
            time.sleep(0.1)
        self.bad += not ok; self.out.append(f"   {'ok  ' if ok else 'FAIL'} {what}: " + ", ".join(f"{k}={got.get(k)}" for k in (want if ok else got)))
    def never(self, text): ok = text not in self.r("log").split("\n"); self.bad += not ok; self.out.append(f"   {'ok  ' if ok else 'FAIL'} never {text}")
    def stop(self, **want):
        self.p.send_signal(signal.SIGTERM)
        try: code = self.p.wait(5)
        except subprocess.TimeoutExpired: self.p.kill(); code = "hung"
        self.bad += code != 0; self.see(f"service stopped (exit {code})", **want)
    def release(self, **want):
        t = time.time(); code = subprocess.run([B, "release"], env=self.env, timeout=30).returncode
        ok = code == 0 and not os.path.exists(self.d + "/native-limit.json"); self.bad += not ok
        self.see(f"{'ok' if ok else 'FAIL'} release, exit {code}, {time.time() - t:.1f} s", **want)
    def end(self):
        if self.p.poll() is None: self.p.kill()
        return self

def charge(name, keys, on, off, native):
    c = Run(name, keys, native)
    c.see("60%", mode="charge", hold=False, **off); c.see("80%", "80 1 1", mode="charge", hold=True, **on); c.see("77%", "77 0 1", hold=True, **on)
    c.see("75%", "75 0 1", hold=False, **off); c.see("81%", "81 1 1", hold=True, **on); c.p.send_signal(signal.SIGUSR1); c.see("sleep", **on)
    c.stop(**off); c.see("macOS limit untouched", agent=""); return c.end()
def adapter(name, keys, native, key="CHIE", val=8, late=False):
    c = Run(name, keys, native)
    c.see("60%", hold=False, **{key: 0}); c.see("80%", "80 1 1", wait=9, mode="adapter", hold=True, **{key: val}); c.see("77%", "77 0 0", hold=True, **{key: val})
    c.see("75%", "75 0 0", mode="adapter", hold=False, **{key: 0}); c.see("81%", "81 1 1", hold=True, **{key: val}); c.p.send_signal(signal.SIGUSR1); c.see("sleep", **{key: 0})
    c.stop(**{key: 0}); return c.end()
def native(name, keys, kind, prior, after):
    c = Run(name, keys, kind, prior); gated = "CHTE:4:ro" not in keys
    if gated: c.see("60%, charging", mode="native", hold=False, CHIE=0, agent="80 1", native=True)
    c.see("80%, macOS still charging", "80 1 1", mode="native", hold=False, CHIE=0, agent="80 1")
    c.see("80%, macOS stopped", "80 0 1", mode="native", hold=True, CHIE=0, agent="80 1"); c.see("77%, still on mains", "77 0 1", hold=True, CHIE=0)
    c.see("74%, charging again", "74 1 1", hold=False, CHIE=0); c.see("79%, no cable", "79 0 0", hold=False, CHIE=0)
    c.cfg(85); c.see("limit 85", "85 0 1", mode="native", hold=True, CHIE=0, agent="85 1"); c.never("CHIE=8")
    c.w("agent", "100 0"); c.see("limit switched off in macOS settings: returned", agent="85 1")
    c.w("agent", "85 2"); c.see("macOS charges to full once: not disturbed", "90 1 1", agent="85 2", hold=False, CHIE=0); c.w("agent", "85 1")
    c.cfg(85, full=time.time()); c.see("FishCharge charges to full once", agent="100 0", hold=False, CHIE=0)
    c.cfg(85); c.see("and back to the limit", agent="85 1", mode="native")
    c.cfg(70); c.see("limit 70 at 75%: adapter, macOS guards 80", "75 1 1", mode="adapter", hold=True, CHIE=8, agent="80 1", native=True)
    c.p.send_signal(signal.SIGUSR1) if kind == "sleep" else None
    c.cfg(80, on=False); c.see("limit off: earlier setting is back", agent=after, hold=False, CHIE=0)
    c.cfg(80); c.see("limit on", "80 0 1", agent="80 1", mode="native", hold=True, CHIE=0)
    c.stop(agent="80 1", CHIE=0); c.release(agent=after); return c.end()
def rejected(name, kind):
    c = Run(name, GATED, kind, "80 1"); c.see("limit 80", "80 0 1", mode="native" if kind == "ignores" else None or "native", CHIE=0, agent="80 1")
    c.cfg(85); c.see("limit 85 is not accepted: adapter", "85 1 1", wait=12, mode="adapter", hold=True, CHIE=8, agent="80 1")
    c.cfg(80); c.see("limit 80 again", "80 0 1", wait=9, mode="native", hold=True, CHIE=0, agent="80 1"); c.stop(CHIE=0); c.release(agent="80 1"); return c.end()
def nothing():
    c = Run("no keys at all", "PSTR:4:ro", "none"); c.see("80%", "80 1 1", mode="none", hold=False, error="unsupported"); c.stop(); return c.end()
jobs = [
    lambda: charge("older firmware", OLD, dict(CH0B=2, CH0C=2, CH0I=0), dict(CH0B=0, CH0C=0, CH0I=0), "ok"),
    lambda: charge("macOS 26 firmware", NEW, dict(CHTE=1, CHIE=0), dict(CHTE=0, CHIE=0), "ok"),
    lambda: native("closed firmware", GATED, "ok", None, "100 0"), lambda: native("closed firmware", GATED, "ok", "95 1", "95 1"),
    lambda: native("closed firmware, set is ignored", GATED, "prefs", None, "100 0"), lambda: native("CHTE is read only", "CHTE:4:ro,CHIE:1:rw", "ok", None, "100 0"),
    lambda: native("no keys but CHIE absent", "CHIE:1:rw", "ok", "100 0", "100 0"),
    lambda: rejected("closed firmware, only 80 is accepted", "ignores"),
    lambda: adapter("closed firmware, macOS without a limit", GATED, "none"), lambda: adapter("closed firmware, limit is not supported", GATED, "unsupported"),
    lambda: adapter("closed firmware, macOS refuses", GATED, "refuses"), lambda: adapter("closed firmware, macOS does not answer", GATED, "hang"),
    lambda: adapter("CH0B is read only", "CH0B:1:ro,CH0C:1:ro,CH0I:1:rw", "none", "CH0I", 1), nothing]
def show(c): print("\n".join(c.out + ["   log: " + c.r("service.log").replace("\n", " | "), "   writes: " + c.r("log").replace("\n", " ")[-300:]]), flush=True)
def late():
    print("TIME IS UP", flush=True); [show(c) for c in RUNS if c.p.poll() is None]; [c.p.kill() for c in RUNS if c.p.poll() is None]; os._exit(1)
guard = threading.Timer(170, late); guard.daemon = True; guard.start()
def safe(job):
    try: c = job(); print(f"[{time.time() - t0:.0f} s] {c.name}: {c.bad} failed", flush=True); return c
    except Exception: traceback.print_exc(); return None
with ThreadPoolExecutor(len(jobs)) as pool: done = list(pool.map(safe, jobs))
for c in done: c and show(c)
bad = sum(c.bad if c else 1 for c in done); print(f"SIMULATION in {time.time() - t0:.0f} s:", "all ok" if not bad else f"{bad} FAILED", flush=True)
[c.p.kill() for c in RUNS if c.p.poll() is None]; os._exit(bool(bad))
