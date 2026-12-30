#!/usr/bin/env python3
"""Create an agent from an explicit spec or by matching a task to roster roles.

Never touches a live OpenBot instance directly: writes an agent bundle into --out
plus an install manifest that install.sh applies through OpenBot's local tools.
"""
import argparse, json, random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

def load_roster():
    return json.loads((ROOT / "agents/roster.json").read_text())

def pick_for_task(task: str, team=None, seed=None):
    roles = {"judge": ["review", "audit", "test", "check", "verify"],
             "researcher": ["research", "study", "analyse", "analyze", "find"],
             "designer": ["ui", "design", "icon", "avatar", "page", "visual"],
             "builder": ["build", "code", "implement", "fix", "extract"],
             "deliverer": ["report", "summary", "export", "write"]}
    text = task.lower()
    scores = {r: sum(1 for kw in kws if kw in text) for r, kws in roles.items()}
    best = max(scores.values())
    target_roles = [r for r, s in scores.items() if s == best and s > 0] or list(roles)
    pool = [a for a in load_roster() if any(r in a["roles"] for r in target_roles)
            and (team is None or a["team"] == team)]
    if not pool:
        pool = load_roster()
    return random.Random(seed).choice(pool)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--name")
    ap.add_argument("--role", default="builder")
    ap.add_argument("--task")
    ap.add_argument("--seed", type=int, default=None)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()
    roster = load_roster()
    if args.task:
        entry = pick_for_task(args.task, seed=args.seed)
    else:
        matches = [a for a in roster if args.role in a["roles"]]
        entry = random.Random(args.seed).choice(matches or roster)
        if args.name:
            entry = dict(entry, id=args.name)
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    persona_src = ROOT / entry["persona"]
    (out / "AGENTS.md").write_text(persona_src.read_text() if persona_src.exists() else f"# {entry['id']}\n")
    bundle = {"agent_id": entry["id"], "role": args.role, "task": args.task,
              "avatar_png": str(ROOT / entry["avatar_png"]),
              "motion_dir": str(ROOT / entry["motion_dir"]),
              "motion_script": str(out / "motion-script.json")}
    (out / "bundle.json").write_text(json.dumps(bundle, indent=2) + "\n")
    import subprocess, sys
    subprocess.run([sys.executable, str(ROOT / "tools/motion-script-factory/generate.py"),
                    "--spec", str(ROOT / entry["motion_spec"]),
                    "--agent-id", bundle["agent_id"], "--task", args.task or "",
                    "--out", bundle["motion_script"]], check=True)
    print(json.dumps(bundle))

if __name__ == "__main__":
    main()
