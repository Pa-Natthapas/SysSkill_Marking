# A1 Report — System Health Check Script

**Platform: Ubuntu 24.04 LTS on x86_64 (Linux VM)**

---

## Section A — How to Use the Script

To use `health_check.sh`, you have to first make it executable with `chmod +x health_check.sh`, and then run it with `./health_check.sh` from the directory where it is. The script itself does not require any arguments as it detects everything automatically through linux.

### What Each Section Tells You

Section 1 (System Information) tells you the machine's identity including its hostname, OS version, kernel, CPU architecture, how long it has been running, who is logged in, what IP addresses are assigned to each network interface, and which user accounts exist. This is what you need before interpreting everything else as knowing whether you are on an ARM or x86 machine changes what binaries you can run.

Section 2 (CPU Health) reports the 1-minute, 5-minute, and 15-minute load averages alongside the number of CPU cores. The load average tells you how many processes are competing for CPU time. If the 1-minute average exceeds the core count, it means that the tasks are queuing up and the system is overloaded. The top-5 CPU consumers help identify what is eating cycles.

Section 3 (Memory Health) shows total, used, and free RAM in megabytes as well as the percentage. If used memory exceeds 80%, the warning shows, as at that point, the system is under pressure and may start swapping, which reduces performance. The swap statistics are also shown where heavy swap usage (over 50%) means the system is actively running out of physical memory.

Section 4 (Disk Health) lists every real filesystem with its usage percentage. Any with over 80% full triggers a warning. Running out of disk space can cause log files to stop writing as well as databases to crash, and package managers to fail.

Section 5 (Process Health) counts running processes and checks for zombies. Zombie processes are dead processes that are not yet exited. A few of zombie processes are harmless, but a growing number can mean a buggy parent process that leaks PIDs.

Section 6 (Health Summary) Tells you whether or not you pass or fail based on how many warnings accumulated across all previous sections.

### When Would Warnings Fire?

The CPU warning fires when you are compiling a large project or running a heavy computation that uses all the CPU cores. The memory warning fires if you open too many browser tabs. The disk warning fires when large log files. The zombie warning fires when a poorly written daemon show child processes but never calls `wait()`.

### A Realistic Scenario

I would probably run this script when my Ubuntu VM feels a bit slow and instead of blindly restarting my mac, I would check whether the load average has spiked, whether memory is too much, or whether disk space on `/` is critically low. The script gives me a single command to answer all those questions at once instead of running five different tools manually.

### Section 7: Network Connections

Section 7 counts active TCP connections in the ESTABLISHED state using `ss` or `netstat` as a fallback. TCP connections represent ongoing network communication including each open browser tab, API call, database link, or SSH session holds at least one. On a healthy workstation, you might see 10–30 connections. If the count exceeds 50, the script prints a warning because an unusually high number can indicate a misbehaving application that is leaking connections. As a student, this would be useful when running a local web server for a project and noticing it becomes unresponsive and a quick check could reveal hundreds of connections piling up.

---

## Section B — Command Reference Table

| Command / tool | What it does | Key flag(s) you used | Line # in script | Sample output from my machine |
|---|---|---|---|---|
| `hostname` | Prints the system's network hostname | (none) | 11 | `vm` |
| `grep -w "PRETTY_NAME" /etc/os-release` | Searches for the line containing the OS display name | `-w` matches whole word only | 14 | `PRETTY_NAME="Ubuntu 24.04.4 LTS"` |
| `cut -d'"' -f2` | Extracts the second field when splitting by double-quote | `-d'"'` sets delimiter, `-f2` picks field 2 | 14 | `Ubuntu 24.04.4 LTS` |
| `uname -r` | Prints the kernel release version string | `-r` for release | 17 | `6.18.5` |
| `uname -m` | Prints the CPU architecture | `-m` for machine | 20 | `x86_64` |
| `uptime -p` | Shows how long the system has been running, in human-readable form | `-p` for pretty format | 23 | `up 1 minute` |
| `who \| wc -l` | Counts the number of currently logged-in user sessions | `wc -l` counts lines | 26 | `0` |
| `ip -o -4 addr show` | Lists all IPv4 addresses, one per line | `-o` one-line format, `-4` IPv4 only | 31 | `2: eth0 inet 192.0.2.2/24 ...` |
| `sed 's\|/.*\|\|'` | Strips the CIDR suffix from an IP address | `s` substitution with `\|` as delimiter | 31 | `eth0: 192.0.2.2` |
| `cut -d: -f1 /etc/passwd` | Extracts all usernames from the password file | `-d:` colon delimiter, `-f1` first field | 43 | `root` (one per line) |
| `uptime` (with `awk -F'load average: '`) | Extracts load average numbers from uptime output | `-F` sets field separator in awk | 53 | `0.09, 0.03, 0.01` |
| `nproc` | Prints the number of available CPU cores | (none) | 59 | `1` |
| `awk '{printf "%d", $1 * 100}'` | Converts a decimal load average to an integer for comparison | `printf "%d"` truncates to integer | 62 | `9` (from 0.09) |
| `ps aux --sort=-%cpu` | Lists all processes sorted by CPU usage descending | `--sort=-%cpu` sorts by CPU% | 74 | (process table) |
| `free -m` | Shows memory usage in megabytes | `-m` for megabytes | 81 | `Mem: 4003 213 3871 ...` |
| `awk "BEGIN {printf ...}"` | Performs floating-point arithmetic that bash cannot do natively | `BEGIN` runs before input; `printf "%.1f"` formats to one decimal | 90 | `5.3` |
| `df -h` | Shows disk usage for all filesystems in human-readable sizes | `-h` for human-readable (GB, MB) | 127 | `/dev/vda 252G 8.6G 10G 47% /` |
| `grep -vE "^(tmpfs\|...)"` | Filters out pseudo-filesystems from df output | `-v` inverts match, `-E` extended regex | 127 | (real filesystems only) |
| `sed 's/%//'` | Strips the percent sign from a disk usage value so it can be compared as an integer | `s/%//` substitution | 133 | `47` (from `47%`) |
| `ps aux \| awk '$8 ~ /^Z/'` | Finds zombie processes by matching the STAT column | `$8 ~ /^Z/` regex match on field 8 | 148 | (empty if no zombies) |
| `grep -vc grep` | Counts lines while excluding the grep process itself from the count | `-v` inverts, `-c` counts | 148 | `0` |
| `ss -t state established` | Lists active TCP connections in ESTABLISHED state | `-t` TCP only, `state established` filters by state | 163 | `ESTAB 0 0 192.168.1.42:43210 ...` |
| `netstat -tn` | Lists TCP connections numerically (fallback if `ss` unavailable) | `-t` TCP, `-n` numeric addresses | 165 | `tcp 0 0 192.168.1.42:43210 ...` |

---

## Section C — Conditional Logic Walkthrough

---

**If block #1 — Check whether `ip` command is available for IP addresses**

```bash
if command -v ip &>/dev/null; then
    ip -o -4 addr show | awk '{print $2 ": " $4}' | sed 's|/.*||' | while read -r line; do
        echo "  $line"
    done
elif command -v ifconfig &>/dev/null; then
    ifconfig | awk '
        /^[a-z]/ { iface=$1; sub(":","",iface) }
        /inet / { print "  " iface ": " $2 }
    '
else
    echo "  $(hostname -I | awk '{print "eth0: " $1}')"
fi
```

- **Condition:** Checks whether the `ip` binary exists in the system PATH. `true` means the command is installed.
- **True branch:** Uses `ip -o -4 addr show` piped through `awk` and `sed` to print interface-IP pairs.
- **Elif branch:** Falls back to `ifconfig` with an awk pattern that tracks the current interface name.
- **Else branch:** Last resort — uses `hostname -I` to get at least one IP address.
- **Trigger example:** On a minimal container without `iproute2` installed, `command -v ip` returns false, so the script falls to the elif or else branch.

---

**If block #2 — Check whether CPU load is high**

```bash
if [ "$LOAD_INT" -gt "$CORE_INT" ]; then
    echo "[WARNING] CPU load is high (load: $LOAD_1, cores: $CPU_CORES)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi
```

- **Condition:** Compares the 1-minute load average (multiplied by 100 to make it an integer) against the core count (also multiplied by 100). `true` means the load exceeds available cores.
- **True branch:** Prints a warning and increments the warning counter.
- **False branch:** Prints "CPU load is normal".
- **Trigger example:** On a 1-core machine, a load of `1.50` produces `LOAD_INT=150` vs `CORE_INT=100`, so the warning fires. This could happen during a heavy compilation.

---

**If block #3 — Check whether memory usage exceeds 80%**

```bash
if [ "$USAGE_INT" -gt 80 ]; then
    echo "[WARNING] Memory usage is high (${USAGE_PCT}%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi
```

- **Condition:** Compares the integer portion of memory usage percentage against the threshold of 80. `true` means more than 80% of RAM is consumed.
- **True branch:** Prints a warning with the exact percentage and increments the counter.
- **False branch:** Prints "Memory usage is normal".
- **Trigger example:** A machine with 4 GB RAM running Chrome with 30 tabs plus an IDE might show 85% usage (`USAGE_INT=85`), which exceeds 80 and triggers the warning.

---

**If block #4 — Check whether swap space exists**

```bash
if [ "$SWAP_TOTAL" -gt 0 ] 2>/dev/null; then
    ...
else
    echo "No swap in use"
fi
```

- **Condition:** Checks if the total swap space (in MB from `free -m`) is greater than zero. `true` means swap is configured.
- **True branch:** Calculates swap usage percentage and proceeds to the nested swap-usage check (block #5).
- **False branch:** Prints "No swap in use" and skips the swap percentage conditional entirely.
- **Trigger example:** A VM configured with a 2 GB swap partition would show `SWAP_TOTAL=2048`, passing this check. A container with no swap shows `SWAP_TOTAL=0`.

---

**If block #5 — Check whether swap usage exceeds 50% (nested inside block #4)**

```bash
if [ "$SWAP_INT" -gt 50 ]; then
    echo "[WARNING] Swap usage is high"
    warnings=$((warnings + 1))
else
    echo "Swap usage is normal"
fi
```

- **Condition:** Compares integer swap usage percentage against 50. `true` means the system is using more than half its swap.
- **True branch:** Prints a warning and increments the counter.
- **False branch:** Prints "Swap usage is normal".
- **Trigger example:** A machine with 2 GB swap and 1.5 GB used would produce `SWAP_INT=75`, exceeding 50 and triggering the warning. This happens when physical RAM is heavily consumed and the kernel is actively swapping.

---

**If block #6 — Check whether a disk partition exceeds 80% usage**

```bash
if [ -n "$DISK_INT" ] && [ "$DISK_INT" -gt 80 ] 2>/dev/null; then
    echo "[WARNING] Disk space low on $mounted (${usepct})"
    warnings=$((warnings + 1))
fi
```

- **Condition:** First checks that `DISK_INT` is non-empty (guards against blank lines), then checks if the usage integer exceeds 80. `true` means that specific filesystem is more than 80% full.
- **True branch:** Prints a warning naming the mount point and its usage percentage, then increments the counter.
- **False branch:** Nothing — the loop silently continues to the next filesystem.
- **Trigger example:** A `/home` partition showing `92%` in `df -h` would produce `DISK_INT=92`, which exceeds 80 and fires the warning. This commonly happens when large datasets or Docker images accumulate.

---

**If block #7 — Check for zombie processes**

```bash
if [ "$ZOMBIE_COUNT" -gt 0 ]; then
    echo "[WARNING] $ZOMBIE_COUNT zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
```

- **Condition:** Checks if the count of processes with state `Z` is greater than zero. `true` means at least one zombie exists.
- **True branch:** Prints how many zombies were found and increments the counter.
- **False branch:** Prints "No zombie processes".
- **Trigger example:** If a daemon forks a child that exits but the parent never calls `wait()`, `ps aux` would show that child with state `Z`, making `ZOMBIE_COUNT=1` or higher.

---

**If block #8 — Check whether `ss` command is available for network connections**

```bash
if command -v ss &>/dev/null; then
    TCP_COUNT=$(ss -t state established 2>/dev/null | tail -n +2 | wc -l)
elif command -v netstat &>/dev/null; then
    TCP_COUNT=$(netstat -tn 2>/dev/null | awk '/^tcp/ && /ESTABLISHED/' | wc -l)
else
    TCP_COUNT=0
    echo "  (ss/netstat not available — skipping)"
fi
```

- **Condition:** Checks whether the `ss` binary exists in PATH. `true` means the modern socket statistics tool is installed.
- **True branch:** Uses `ss -t state established` to count active TCP connections, skipping the header line with `tail -n +2`.
- **Elif branch:** Falls back to `netstat -tn` and filters ESTABLISHED lines with `awk`.
- **Else branch:** Sets the count to 0 and prints a notice that neither tool is available.
- **Trigger example:** On a minimal Docker container without `iproute2`, `ss` is absent, so the script falls through to `netstat` or the else branch.

---

**If block #9 — Check whether TCP connection count exceeds 50**

```bash
if [ "$TCP_COUNT" -gt 50 ]; then
    echo "[WARNING] High number of TCP connections ($TCP_COUNT)"
    warnings=$((warnings + 1))
else
    echo "TCP connection count is normal"
fi
```

- **Condition:** Compares the number of ESTABLISHED TCP connections against the threshold of 50. `true` means more than 50 active connections exist.
- **True branch:** Prints a warning with the exact count and increments the warning counter.
- **False branch:** Prints "TCP connection count is normal".
- **Trigger example:** Running a local web server under a load test with 80 concurrent clients would produce `TCP_COUNT=80`, exceeding 50 and firing the warning.

---

**If block #10 — Final health summary**

```bash
if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi
```

- **Condition:** Checks whether the cumulative warning counter is zero. `true` means no warnings were triggered in any section.
- **True branch:** Prints "All checks passed."
- **False branch:** Prints the total warning count and directs the user to review the sections above.
- **Trigger example:** If the CPU load warning and one disk warning both fired, `warnings=2`, and the output would be: `2 warning(s) found. Review the sections above.`

---

## Section D — Learning Log

### The Problem: Floating-Point Comparison in Bash

While implementing Section 2 (CPU Health), I needed to compare the 1-minute load average against the number of CPU cores to decide whether to print a warning. The load average is a decimal like `0.54` or `12.40`, but bash's `[ ... -gt ... ]` only works with integers. My first attempt was:

```bash
if [ "$LOAD_1" -gt "$CPU_CORES" ]; then
```

This immediately failed with the error: `bash: [: 0.54: integer expression expected`. It was basically telling me it cannot compare `0.54` because it is not an integer and apparently bash arithmetic has no concept of floating-point numbers. (weird)

### Investigation

I checked the `bash` man page section on conditional expressions and confirmed that `-gt` only handles integers. I then looked at the assignment hints, which suggested multiplying by 100 with `awk` to convert to an integer. I also considered using `bc` (a command-line calculator), but `awk` was already a requirement for the assignment and available on every Linux system.

### The Fix

Before (broken):
```bash
if [ "$LOAD_1" -gt "$CPU_CORES" ]; then
```

After (working):
```bash
LOAD_INT=$(echo "$LOAD_1" | awk '{printf "%d", $1 * 100}')
CORE_INT=$((CPU_CORES * 100))
if [ "$LOAD_INT" -gt "$CORE_INT" ]; then
```

By multiplying both sides by 100, a load of `1.42` becomes `142` and a core count of `1` becomes `100`, so the `-gt` comparison works correctly with integers. I used `awk '{printf "%d", ...}'` to make it into an integer after multiplication rather than rounding, which is the choice for a "greater than" threshold.

### What I Learned

Bash is an integer-only language for arithmetic. Any time you need to compare or calculate with decimals, you must either use `awk` or `bc`, or convert to integers by multiplying by a power of 10. This same pattern also came up in percentage (multiply by 100, compare as integers) when I checked memory and swap percentages, so understanding this once saved me in three different places in the script.
