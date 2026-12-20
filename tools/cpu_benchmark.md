# CPU Opponent Benchmark

Baseline performance of `CpuPlayer` (`scripts/cpu_player.gd`) measured via `tools/sim_cpu.tscn` (`--games=25 --timeout=600`).

## Solo Clear Rates Across BO5 Levels (`5, 8, 11, 14, 17`)

| Round / Level | Difficulty | Clear | Overflow | Timeout | Avg Drops | p95 Clear Drops | Avg Time | Avg Attack |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **R1 — Lvl 5** | **Chill** | 24 (96%) | 1 | 0 | 54.5 | 90 | 140.4s | 7.2 |
| **R1 — Lvl 5** | **Normal** | 25 (100%) | 0 | 0 | 48.7 | 113 | 75.0s | 6.1 |
| **R1 — Lvl 5** | **Hyper** | 25 (100%) | 0 | 0 | 39.3 | 67 | 47.4s | 6.2 |
| **R2 — Lvl 8** | **Chill** | 24 (96%) | 1 | 0 | 99.9 | 184 | 247.3s | 9.6 |
| **R2 — Lvl 8** | **Normal** | 25 (100%) | 0 | 0 | 72.4 | 122 | 110.4s | 9.6 |
| **R2 — Lvl 8** | **Hyper** | 25 (100%) | 0 | 0 | 57.4 | 80 | 69.5s | 10.2 |
| **R3 — Lvl 11** | **Chill** | 17 (68%) | 4 | 4 | 122.1 | 203 | 293.5s | 13.8 |
| **R3 — Lvl 11** | **Normal** | 25 (100%) | 0 | 0 | 97.9 | 146 | 149.7s | 13.0 |
| **R3 — Lvl 11** | **Hyper** | 25 (100%) | 0 | 0 | 76.6 | 116 | 93.7s | 14.6 |
| **R4 — Lvl 14** | **Chill** | 7 (28%) | 11 | 7 | 151.9 | 241 | 367.1s | 11.2 |
| **R4 — Lvl 14** | **Normal** | 23 (92%) | 2 | 0 | 121.8 | 286 | 182.2s | 16.8 |
| **R4 — Lvl 14** | **Hyper** | 24 (96%) | 0 | 1 | 76.0 | 131 | 92.1s | 13.4 |
| **R5 — Lvl 17** | **Chill** | 3 (12%) | 18 | 4 | 116.3 | 145 | 255.7s | 6.8 |
| **R5 — Lvl 17** | **Normal** | 17 (68%) | 5 | 3 | 133.9 | 269 | 194.5s | 15.8 |
| **R5 — Lvl 17** | **Hyper** | 21 (84%) | 1 | 3 | 100.6 | 166 | 120.7s | 15.8 |

## Head-to-Head (`--games=25 --timeout=600`)

- **Hyper vs Normal (Level 14):** `20 - 5` (`draws=0`, `winA=80%`)

## Reproduce (PowerShell Parallel Sweep)

```powershell
$exe = (Resolve-Path ".\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe").Path
$wd = (Get-Location).Path
$jobs = @()
foreach ($lvl in @(5, 8, 11, 14, 17)) {
  foreach ($d in @(0, 1, 2)) {
    $jobs += Start-Job { param($e,$w,$l,$df) Set-Location $w; & $e --headless --path . res://tools/sim_cpu.tscn -- --games=25 --level=$l --diff=$df --timeout=600 2>&1 | Select-String "^(SOLO|VS) " } -ArgumentList $exe,$wd,$lvl,$d
  }
}
$jobs | Wait-Job | Out-Null; $jobs | Receive-Job | ForEach-Object { $_.Line }; $jobs | Remove-Job
```
