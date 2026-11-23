"""Keep the Codespace awake while someone is actually playing.

GitHub stops a Codespace after its idle timeout (30 min by default). Playing through the forwarded
port does NOT count as activity, but terminal output does (GitHub docs). So while someone has
sent real game input (keys / mouse) recently, print a short line to the site's terminal every few
minutes. A forgotten open tab sends no input, so it won't keep the Codespace (and your free hours)
running forever.
"""
import os
import threading
import time

PLAYING_WINDOW = 20 * 60     # input within the last 20 min counts as "playing"
EVERY = int(os.environ.get("AWAKE_EVERY", 240))   # print a heartbeat every 4 min while playing

_last_input = 0.0


def mark():
    """Call on real user input (key press, mouse move/click)."""
    global _last_input
    _last_input = time.time()


def _loop():
    while True:
        time.sleep(EVERY)
        idle = time.time() - _last_input
        if idle < PLAYING_WINDOW:
            print(f"[{time.strftime('%H:%M')}] keeping Codespace awake: someone is playing", flush=True)


def start():
    threading.Thread(target=_loop, daemon=True).start()
