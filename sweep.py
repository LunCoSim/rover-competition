#!/usr/bin/env python3
"""Trade study: run one Twin with several battery sizes.

    python3 sweep.py solved 12 13 14 15 16

Set LUNCOSIM_BIN if luncosim is not on PATH. Your Twin is copied, never changed.
"""
import os, re, shutil, subprocess, sys, tempfile

twin, sizes = sys.argv[1], sys.argv[2:] or ["12", "13", "14", "15", "16"]
binary = os.environ.get("LUNCOSIM_BIN", "luncosim")
for size in sizes:
    with tempfile.TemporaryDirectory() as tmp:
        copy = os.path.join(tmp, "twin")
        shutil.copytree(twin, copy)
        scene = os.path.join(copy, "scene.usda")
        with open(scene, encoding="utf-8") as f:
            text = f.read()
        text, n = re.subn(r"(inputs:capacity = )[\d.]+", rf"\g<1>{float(size)}", text)
        if n != 1:
            sys.exit(f"expected one battery capacity in {scene}, found {n}")
        with open(scene, "w", encoding="utf-8") as f:
            f.write(text)
        run = subprocess.run([binary, "test", "--scene", scene, "--max-ticks", "80000"],
                             stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
        end = re.findall(r"\[rim\] END ([^\r\n\x1b]*)", run.stdout)
        verdict = {0: "PASS", 1: "FAIL"}.get(run.returncode, f"NO VERDICT (exit {run.returncode})")
        print(f"{size:>5} Ah  {verdict}  {end[-1] if end else ''}", flush=True)
