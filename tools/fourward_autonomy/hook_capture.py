"""Claude Code hook: append a compact, secret-free record of the hook input to a JSONL file.

Invoked as: python -I hook_capture.py <output.jsonl>   (stdin = hook input JSON)
Records only the fields the supervisor needs to verify model/effort/context.
"""
import json
import sys


def main() -> int:
    out = sys.argv[1] if len(sys.argv) > 1 else None
    try:
        data = json.loads(sys.stdin.read() or "{}")
    except ValueError:
        data = {}
    rec = {
        "hook_event_name": data.get("hook_event_name"),
        "session_id": data.get("session_id"),
        "model": data.get("model"),
        "effort": data.get("effort"),
        "context_window": data.get("context_window"),
        "permission_mode": data.get("permission_mode"),
        "source": data.get("source"),
        "trigger": data.get("trigger"),
    }
    if out:
        with open(out, "a", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps({"input": rec}) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
