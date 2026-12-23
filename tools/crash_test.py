"""Abruptly stop our own game test process with an uncommitted DELETE."""
import subprocess
import uuid

cmd = ["godot", "--headless", "-s", "tests/crash.gd", "--", "crash-" + uuid.uuid4().hex]
with subprocess.Popen(cmd + ["write"], stdout=subprocess.PIPE, text=True) as child:
    try:
        for line in child.stdout:
            print(line, end="")
            if "JOURNAL_READY" in line:
                break
        else:
            raise RuntimeError("Missing journal marker")
    finally:
        child.kill()
        child.wait()
subprocess.run(cmd + ["read"], check=True, timeout=60)
