"""Run bench.sh in a fresh Platinum sandbox and print its results (TSV).

    pip install platinum-sdk
    export PT_TOKEN=...            # a Platinum API key with sandboxes scope
    python run.py --cpu 1 --ram-mb 512 > results/$(date -u +%F).tsv

The sandbox is created from the stock pt-base template (Debian 13), runs bench.sh as a managed process, and is
deleted afterwards, also on failure.
"""
import argparse, os, pathlib, sys
from platinum import Platinum

ap = argparse.ArgumentParser()
ap.add_argument("--cpu", type=int, default=1)
ap.add_argument("--ram-mb", type=int, default=512)
ap.add_argument("--api-url", default=os.environ.get("PT_API_URL", "https://api.platinum.dev"))
a = ap.parse_args()

client = Platinum(token=os.environ["PT_TOKEN"], api_url=a.api_url)
bench = (pathlib.Path(__file__).parent / "bench.sh").read_bytes()
sbx = client.sandboxes.create(name="coding-agent-cli-start-times", template="pt-base", cpu=a.cpu, ram_mb=a.ram_mb,
                              disk_gb=10, wait_for_running=True)
try:
    sbx.files.write("/root/bench.sh", bench)
    job = sbx.process.start("bash /root/bench.sh > /root/bench.tsv 2>/root/bench.err")
    job.wait(timeout_ms=1_800_000)
    sys.stdout.write(sbx.files.read("/root/bench.tsv").decode())
finally:
    sbx.delete()
