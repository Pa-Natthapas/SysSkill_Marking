# A1 Report - System Health Check

**Platform**: macOS (Apple M4, macOS 26.4.1)
**Author**: Adarsh Raj
**Date**: May 15, 2026

## Section A: Script Overview

This bash script monitors six critical system areas on macOS:

1. **System Overview** - Hostname, OS version, kernel, uptime
2. **CPU & Load** - Processor model, core count, load averages
3. **Memory Health** - RAM total/used/free, swap status with warnings at >90%
4. **Disk Health** - Filesystem usage with warnings at >80% capacity
5. **Network Check** - IP address and internet connectivity test
6. **Process Check** - Top 5 CPU and memory consuming processes

The script uses macOS-specific commands (`scutil`, `sw_vers`, `sysctl`) and returns exit code 0 when all systems are healthy, or 1 if any threshold is exceeded.

## Section B: Command Reference (≥10 rows)

| Line(s) | Command | What it does | Why this way? |
|---------|---------|--------------|----------------|
| 14 | `scutil --get ComputerName` | Gets Mac's computer name | Official macOS API |
| 16 | `sw_vers -productName -productVersion` | Shows macOS version | Reliable, parseable output |
| 18 | `uname -r` | Shows kernel version | Universal Unix command |
| 21 | `uptime \| awk -F 'up ' '{print $2}'` | Extracts uptime | Avoids `-p` flag issues on some Macs |
| 29 | `sysctl -n machdep.cpu.brand_string` | Gets CPU model | Direct hardware query |
| 31 | `sysctl -n hw.ncpu` | Counts CPU cores | Works on all Macs |
| 34 | `sysctl -n vm.loadavg` | Gets load averages | Accurate system metrics |
| 40 | `top -l 1 \| grep "PhysMem"` | Shows physical memory | Simple, human-readable |
| 43 | `system_profiler SPHardwareDataType` | Gets total RAM | Most accurate RAM total |
| 60 | `sysctl vm.swapusage` | Checks swap usage | Official macOS swap command |
| 71 | `df -h \| grep -v` pipeline | Shows disk usage | Filters virtual filesystems |
| 90 | `ifconfig en0/en1` loop | Gets IP address | Falls back to multiple interfaces |
| 96 | `ping -c 2 -t 2 8.8.8.8` | Tests connectivity | Standard network test |
| 106 | `ps -ax -o %cpu,comm -r` | Shows CPU processes | Sorted by CPU usage |
| 109 | `ps -ax -o %mem,comm -m` | Shows memory processes | Sorted by memory usage |

## Section C: Conditional Logic

### 1. Memory Warning Check (Lines 53-57)
```bash
if [ $MEM_PERCENT -gt 90 ]; then
    echo "[WARNING] Memory usage is at ${MEM_PERCENT}%"
    EXIT_CODE=1
fi
