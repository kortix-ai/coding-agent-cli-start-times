# coding-agent-cli-start-times

How long four coding-agent CLIs take to install and to start, measured inside one fresh cloud sandbox.

When you run many coding agents in parallel, each one usually gets its own short-lived machine. Two costs repeat for
every agent: installing the CLI and starting it. This repository measures both for Claude Code, Codex CLI, Gemini CLI
and Qwen Code, with one script you can rerun.

## Results (4 December 2026)

One sandbox: 1 vCPU, 512 MB RAM, Debian 13 (`pt-base`), Node.js 20.19.2 from Debian's packages.

| CLI | Version | Install (npm) | First start | Warm start (median of 5) |
|---|---|---|---|---|
| Claude Code | 2.1.336 | 18.8 s | 119 ms | 14 ms |
| Codex CLI | 0.174.0 | 8.9 s | 230 ms | 162 ms |
| Qwen Code | 0.29.4 | 8.9 s | 212 ms | 149 ms |
| Gemini CLI | 0.72.0 | 3.4 s | 4,127 ms | 4,256 ms |

Installing Node.js and npm from Debian's packages took 70.2 s before any CLI was installed.

Raw output: [`results/2026-12-04.tsv`](results/2026-12-04.tsv). In three earlier runs the same day, in the same size of
sandbox, the start times landed within about 5% of these; install times varied more (Qwen Code took between 8.7 s and
25.8 s), because they depend on the download.

## What the numbers mean

- **Start time is `<cli> --version`.** It measures how long the CLI takes to load and exit, not a model call. A real
  session adds authentication and the first model round trip.
- **Install time includes the network download** from the npm registry, so it varies from run to run. Build the CLIs
  into a template or image once, and each new agent skips the install entirely.
- **The sandbox is small** (1 vCPU, 512 MB). Gemini CLI is by far the slowest to start at this size; these runs did not
  test a larger machine, so rerun with `--cpu` and `--ram-mb` for yours.
- **Dropped:** OpenCode (its npm install was killed for memory at 512 MB, and its install script failed) and Amp (that
  day's release failed to start). They are not in the table because no run produced a clean number for them.

## Method

[`bench.sh`](bench.sh) runs inside the sandbox:

1. Installs `nodejs` and `npm` with apt, timed.
2. For each CLI: `npm install -g <package>`, timed; then `<cli> --version` once (first start) and five more times
   (the median is the warm start). Timing uses `date +%s%N` inside the sandbox.

[`run.py`](run.py) creates the sandbox, runs `bench.sh` as a background process, prints its output and deletes the
sandbox.

## Reproduce

The sandboxes are [Platinum](https://www.platinum.dev) microVMs (Cloud Hypervisor); you need a Platinum API key with
the sandboxes scope.

```bash
pip install platinum-sdk
export PT_TOKEN=...                       # Platinum API key
python run.py --cpu 1 --ram-mb 512 > results/$(date -u +%F).tsv
```

`bench.sh` itself is plain bash and runs on any Debian 13 machine with network access. On other providers, wrap it in
their own create, exec and delete calls.

## License

MIT
