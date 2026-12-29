# Поддельный Telegram для проверок. /ctl/... управляет им, всё, что прислала программа, печатается в журнал.
import json, sys, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
CHAT = 777
lock = threading.Condition()
queue, state = [], {"id": 100, "msg": 0, "last": {}}
def log(*a): print(time.strftime("%H:%M:%S"), *a, flush=True)
def add(kind, body):
    with lock:
        state["id"] += 1
        queue.append({"update_id": state["id"], kind: body}); lock.notify_all()
class H(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, *a): pass
    def reply(self, value, code=200):
        data = json.dumps(value).encode()
        self.send_response(code); self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data))); self.end_headers(); self.wfile.write(data)
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers.get("Content-Length") or 0)) or b"{}")
        method = self.path.split("/")[-1]
        if self.path.startswith("/ctl/"):
            if method == "say":
                state["msg"] += 1
                add("message", {"message_id": state["msg"], "date": int(time.time()) - body.get("age", 0), "text": body["text"],
                    "chat": {"id": body.get("chat", CHAT), "type": "private"}, "from": {"id": body.get("chat", CHAT)}})
            else:   # press: кнопка последнего сообщения с кнопками, выбранная по началу данных
                mid, keys = state["last"]["id"], state["last"]["keys"]
                data = body.get("raw") or next(k["callback_data"] for row in keys for k in row if k["callback_data"].startswith(body["data"]))
                who = body.get("chat", CHAT)
                add("callback_query", {"id": "p%d" % state["id"], "from": {"id": who}, "data": data,
                    "message": {"message_id": mid, "date": 0, "chat": {"id": CHAT, "type": "private"}}})
            log(">>>", method, body); return self.reply({})
        if method == "getUpdates":
            if body["offset"] < 0:
                with lock: del queue[:max(0, len(queue) + body["offset"])]
                return self.reply({"ok": True, "result": list(queue)})
            end = time.time() + min(body["timeout"], 25)
            with lock:
                queue[:] = [u for u in queue if u["update_id"] >= body["offset"]]
                while not queue and time.time() < end: lock.wait(end - time.time())
                found = list(queue)
            try: return self.reply({"ok": True, "result": found})
            except OSError: return
        result = True
        if method in ("sendMessage", "editMessageText"):
            keys = body.get("reply_markup", {}).get("inline_keyboard")
            if method == "sendMessage":
                state["msg"] += 1; mid = state["msg"]
            else: mid = body["message_id"]
            if keys: state["last"] = {"id": mid, "keys": keys}
            result = {"message_id": mid}
            log("<<<", method, mid, "\n" + body["text"]); 
            if keys is not None: log("    кнопки:", json.dumps(keys, ensure_ascii=False))
            elif "keyboard" in body.get("reply_markup", {}): log("    клавиатура:", len(body["reply_markup"]["keyboard"]), "рядов")
            else: log("    ", body.get("reply_markup"))
        else: log("<<<", method, json.dumps(body, ensure_ascii=False)[:900])
        self.reply({"ok": True, "result": result})
ThreadingHTTPServer(("127.0.0.1", 8099), H).serve_forever()
