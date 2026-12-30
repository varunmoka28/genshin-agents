#!/usr/bin/env python3
"""Generate a per-agent motion script. Delegates to InkHop when INKHOP_MOTION_CMD is set.

INKHOP_MOTION_CMD receives the JSON payload on stdin and writes the motion script JSON to stdout.
Until InkHop's interface lands, a deterministic personality-derived script is written so
every spawned agent still gets a distinct, reproducible behaviour script.
"""
import argparse, hashlib, json, os, subprocess

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--spec", required=True)
    ap.add_argument("--agent-id", required=True)
    ap.add_argument("--task", default="")
    ap.add_argument("--out", required=True)
    args = ap.parse_args()
    spec = json.loads(open(args.spec).read())
    payload = {"spec": spec, "agent_id": args.agent_id, "task": args.task}
    cmd = os.environ.get("INKHOP_MOTION_CMD")
    if cmd:
        res = subprocess.run(cmd, shell=True, input=json.dumps(payload), text=True, capture_output=True, check=True)
        script = json.loads(res.stdout)
        script["backend"] = "inkhop"
    else:
        seed = int(hashlib.sha256((args.agent_id + args.task).encode()).hexdigest()[:8], 16)
        script = {"backend": "fallback-spec", "agent_id": args.agent_id, "character": spec["character"],
                  "seed": seed, "energy": spec.get("energy", "medium"),
                  "pacing": spec.get("pacing", "balanced"),
                  "cadence_ms": 1200 + (seed % 900),
                  "idle_style": spec.get("idle_style", "calm"),
                  "signature_gestures": spec.get("signature_gestures", [])}
    with open(args.out, "w") as f:
        json.dump(script, f, indent=2)
        f.write("\n")

if __name__ == "__main__":
    main()
