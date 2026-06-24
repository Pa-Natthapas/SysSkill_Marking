# A1 Report

**Platform: Arch Linux (kernel 7.0.5-arch1-1, x86_64) - bare metal**

---

## Section A - How to Use the Script

Download or copy `health_check.sh` into any directory. Then run

```bash
chmod +x health_check.sh
./health_check.sh
```

`chmod +x` sets the executable bit on the file. Without it, bash will refuse to run the script directly and return a "Permission denied" error. You can also run it as `bash health_check.sh` without the chmod step. However, `chmod` is generally what people do.

**Section 1 - System Information** gives you a snapshot of the machine itself e.g. its name, OS, kernel version, CPU architecture, how long it has been running, how many users are logged in, what IP addresses each network interface holds, and every user account on the system. This is the first thing to check when you log into a new computer/server to familize yourself with it.

**Section 2 - CPU Health** shows the load averages at 1, 5, and 15 minutes alongside the core count. Load average is the average number of runnable (or waiting) processes over that time window. If the 1-minute average exceeds the number of cores, tasks are queuing up and the machine cannot keep up with demand. The top-5 CPU table shows you which specific processes are responsible.

**Section 3 - Memory Health** shows total, used, and free RAM in MB, the usage as a percentage, and swap totals. High memory usage forces the kernel to move data to swap, which is much slower than RAM. The top-5 memory table identifies which processes are the biggest consumers.

**Section 4 - Disk Health** lists all real filesystems with their sizes and fill percentages. Running out of disk space is a common cause of hard-to-diagnose failures - log writes stop, databases crash, and builds fail in confusing ways. A per-filesystem warning fires at 80% full.

**Section 5 - Process Health** reports the total process count and looks for zombie processes. Zombies are processes that have exited but whose parent never collected their exit code. A growing zombie count points to a bug in the parent process.

**Section 6 - Network Connections (Bonus)** counts active established TCP connections. A sudden spike can mean a connection leak, a DDoS attempt, or an application that is not closing sockets cleanly.

**Section 7 - Health Summary** counts how many warnings fired and prints a single pass/fail line. If you run this script on a schedule, the summary line is the only one you need to check first.

### What Each Warning Means in Practice

- **CPU load is high** - the machine is overloaded right now. There could be some security issues if it persists while being idle, i.e. no active compilation.
- **Memory usage is high** - over 80% of RAM is in use. The kernel will start using the swap memory, which degrades performance noticeably.
- **Swap usage is high** - more than half of swap is used. The system will sync overflowed memory to disk, which further degrades performance again (like the previous) point.
- **Disk space low** - a real filesystem is over 80% full. You may need to delete some files since it could be full as a lot of programs probably write to `/tmp` or update its own config.
- **Zombie processes detected** - one or more processes exited but their parent did not call wait(). If the count is growing across repeated runs, the parent process has a bug.
- **High number of TCP connections** - more than 50 established TCP connections. This could indicate a connection leak in a server application, a large number of concurrent users, or unusual network activity.

### A Concrete Use Case

I did a fine-tuning session on an LLM with a 1xH100 node. So to familarize myself after SSH'ing into the cluster, I need to check toolchains e.g. Python and CUDA.
If it's not installed then I can do `sudo apt install python cuda-toolkit`.

---

## Section B - Command Reference Table

| Command / tool | What it does | Key flag(s) you used | Line # in script | Sample output from your machine |
|---|---|---|---|---|
| `uname -n` | Prints the network node hostname | `-n` prints the hostname only | 7 | `alcxpr` |
| `uname -r` | Prints the kernel release string | `-r` prints kernel version only | 9 | `7.0.5-arch1-1` |
| `uname -m` | Prints the CPU architecture | `-m` prints machine hardware name | 10 | `x86_64` |
| `grep '^PRETTY_NAME'` | Searches /etc/os-release for the human-readable OS name line | `^` anchors to start of line to avoid partial matches | 8 | `PRETTY_NAME="Arch Linux"` |
| `cut -d= -f2` | Splits a line on `=` and returns the second field | `-d=` sets delimiter, `-f2` selects field 2 | 8 | `"Arch Linux"` |
| `tr -d '"'` | Deletes all double-quote characters from stdin | `-d` deletes characters in the given set | 8 | `Arch Linux` |
| `uptime -p` | Prints human-readable uptime | `-p` formats output as "up X hours, Y minutes" | 11 | `up 1 hour, 19 minutes` |
| `who \| wc -l` | Counts currently logged-in users | `wc -l` counts lines; each line from `who` is one session | 12 | `1` |
| `ip -o -4 addr` | Lists all IPv4 addresses, one per line | `-o` forces one-line output; `-4` restricts to IPv4 | 22 | `3: wlp8s0    inet 172.20.10.8/28 ...` |
| `nproc` | Prints the number of available logical CPU cores | (no flags used) | 36 | `12` |
| `uptime \| awk -F'load average: '` | Extracts the load average portion of uptime output | `-F` sets the field separator to the literal string | 32 | `2.34, 2.35, 2.20` |
| `free -m` | Displays RAM and swap usage in megabytes | `-m` forces output in MB | 59 | `Mem: 15708 5914 5201 ...` |
| `ps aux --sort=-%cpu` | Lists all processes sorted by CPU usage descending | `--sort=-%cpu` sorts by the %CPU column, `-` means descending | 54 | (full process table) |
| `ps aux --sort=-%mem` | Lists all processes sorted by memory usage descending | `--sort=-%mem` sorts by the %MEM column descending | 97 | (full process table) |
| `df -h -x tmpfs -x devtmpfs` | Reports disk usage for real filesystems in human-readable sizes | `-h` human-readable; `-x` excludes pseudo-filesystem types | 102 | `/dev/nvme0n1p5  118G  85G  27G  77%  /` |
| `ss -t state established` | Lists established TCP connections | `-t` TCP only; `state established` filters by connection state | 134 | (one line per connection) |

---

## Section C - Conditional Logic Walkthrough

---

**If block #1**

```bash
load1_int=$(echo "$load1" | awk '{printf "%d", $1 * 100}')  # convert float to integer by scaling x100
cores_int=$((cores * 100))                                  # scale cores by same factor for fair comparison

if [ "$load1_int" -gt "$cores_int" ]; then
    echo "[WARNING] CPU load is high (load: $load1, cores: $cores)"  # print original float for readability
    warnings=$((warnings + 1))                                       # increment the global warning counter
else
    echo "CPU load is normal"
fi
```

- **Condition:** `$load1_int` (the 1-minute load average multiplied by 100, as an integer) is greater than `$cores_int` (the CPU core count multiplied by 100). Both sides are scaled the same way because bash arithmetic only handles integers - you cannot compare `2.34` with `-gt`. Multiplying by 100 converts `2.34` to `234` and `12` to `1200`, which bash can compare correctly. The condition is true when more work is queued than the CPU can handle.
- **True branch:** Prints a `[WARNING]` line showing the actual float load and core count, and increments `warnings`.
- **False branch:** Prints `CPU load is normal`.
- **Trigger example:** On a 4-core machine with a 1-minute load average of `5.20`, `load1_int` would be `520` and `cores_int` would be `400`. `520 -gt 400` is true, so the warning fires.

---

**If block #2**

```bash
if [ "$usage_int" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($usage_pct%)"  # print the formatted percentage with one decimal
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi
```

- **Condition:** `$usage_int` (used MB / total MB * 100, truncated to an integer by `printf "%d"`) is greater than `80`. The float version `$usage_pct` is kept for display, but the integer version is needed for `-gt` comparison. The condition is true when more than 80% of physical RAM is consumed.
- **True branch:** Prints a `[WARNING]` line with the decimal percentage and increments `warnings`.
- **False branch:** Prints `Memory usage is normal`.
- **Trigger example:** A machine with 8192 MB total and 7000 MB used gives `usage_int` of `85`. `85 -gt 80` is true.

---

**If block #3**

```bash
if [ "$swap_total" -gt 0 ]; then
    swap_pct=$(awk "BEGIN {printf \"%.1f\", $swap_used / $swap_total * 100}")      # percentage with one decimal
    swap_pct_int=$(awk "BEGIN {printf \"%d\", $swap_used / $swap_total * 100}")    # integer for comparison
    echo "Swap:   total = $swap_total MB, used = $swap_used MB ($swap_pct%)"
    if [ "$swap_pct_int" -gt 50 ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
else
    echo "No swap in use"
fi
```

- **Condition:** `$swap_total` is greater than `0`. If no swap partition or swap file exists, `free -m` reports `Swap: 0 0 0` and dividing used by total would be a division-by-zero error. This outer guard prevents that.
- **True branch:** Calculates swap percentages and then runs the inner conditional (if block #4 below).
- **False branch:** Prints `No swap in use` and skips all swap calculations.
- **Trigger example:** Any machine with a swap partition or swap file will have a non-zero `swap_total`. On this machine `swap_total` is `4095`, so the true branch runs.

---

**If block #4**

```bash
    if [ "$swap_pct_int" -gt 50 ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
```

- **Condition:** `$swap_pct_int` is greater than `50`. Swap usage above 50% means the system is heavily relying on disk as a RAM overflow, which causes noticeable slowdowns and lags.
- **True branch:** Prints `[WARNING] Swap usage is high` and increments `warnings`.
- **False branch:** Prints `Swap usage is normal`.
- **Trigger example:** 2560 MB used out of 4095 MB total gives `swap_pct_int` of `62`. `62 -gt 50` is true.

---

**If block #5**

```bash
    if echo "$use_pct" | grep -qE '^[0-9]+$'; then   # guard: skip header row and blank lines
        if [ "$use_pct" -gt 80 ]; then
            echo "[WARNING] Disk space low on $mountpoint ($use_pct%)"
            warnings=$((warnings + 1))
        fi
    fi
```

- **Condition:** The value extracted from column 5 of each `df` line matches the regex `^[0-9]+$` - that is, it consists entirely of digits. The `grep -qE` runs silently (no output) and exits 0 if it matches, non-zero otherwise. This guard is needed because the header line of `df` contains `Use%` in column 5, otherwise you
get type mismatched error (integer).
- **True branch:** Proceeds to the inner disk-usage comparison; this goes to if block #6.
- **False branch:** Skips the line silently.
- **Trigger example:** For the line `/dev/nvme0n1p5  118G  85G  27G  77%  /`, `awk '{print $5}'` returns `77%` and `sed 's/%//'` strips it to `77`. The regex matches `77`, so the inner check runs.

---

**If block #6**

```bash
        if [ "$use_pct" -gt 80 ]; then
            echo "[WARNING] Disk space low on $mountpoint ($use_pct%)"
            warnings=$((warnings + 1))
        fi
```

- **Condition:** `$use_pct` is greater than `80`.
- **True branch:** Prints a `[WARNING]` line naming the specific mountpoint and its current fill percentage, and increments `warnings`.
- **False branch:** Nothing is printed for that filesystem; silence is OK.
- **Trigger example:** On this laptop `/dev/nvme0n1p5` is at `77%`, which does not fire. If it were at `92%`, `use_pct` would be `92` and `92 -gt 80` would be true, printing `[WARNING] Disk space low on / (92%)`.

---

**If block #7**

```bash
if [ "$zombie_count" -gt 0 ]; then
    echo "[WARNING] $zombie_count zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
```

- **Condition:** `$zombie_count` (the count of processes with a `Z` STAT field, computed by awk over `ps aux` output) is greater than `0`.
- **True branch:** Prints a `[WARNING]` with the exact count and increments `warnings`.
- **False branch:** Prints `No zombie processes`.
- **Trigger example:** If a Python script spawns subprocesses and then exits without calling `wait()`, those children become zombies. If three such processes accumulated, `zombie_count` would be `3` and the warning would fire.

---

**If block #8 - check whether the TCP connection count exceeds 50**

```bash
if [ "$tcp_count" -gt 50 ]; then
    echo "[WARNING] High number of TCP connections ($tcp_count)"
    warnings=$((warnings + 1))
else
    echo "TCP connection count is normal"
fi
```

- **Condition:** `$tcp_count` (the number of lines returned by `ss -t state established`, minus the header) is greater than `50`.
- **True branch:** Prints a `[WARNING]` with the connection count and increments `warnings`.
- **False branch:** Prints `TCP connection count is normal`.
- **Trigger example:** A Node.js HTTP server that is not closing keep-alive connections could accumulate 70+ established connections under moderate traffic. `70 -gt 50` is true.

---

**If block #9 - print the final health summary**

```bash
if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi
```

- **Condition:** `$warnings` is exactly equal to `0`. This counter was incremented once for every `[WARNING]` line printed throughout the script.
- **True branch:** Prints `All checks passed.`
- **False branch:** Prints the warning count followed by `warning(s) found. Review the sections above.`
- **Trigger example:** If the CPU load and one disk both triggered warnings, `warnings` would be `2` and the script would print `2 warning(s) found. Review the sections above.`

---

## Section D - Learning Log

### The Problem

While writing the disk section, I wanted to loop over each filesystem line from `df`, check the usage percentage, print a warning if it exceeded 80%, and also increment the global `warnings` counter. My first attempt used the natural-looking pipe pattern:

```bash
df -h -x tmpfs | while read -r line; do
    use_pct=$(echo "$line" | awk '{print $5}' | sed 's/%//')
    if [ "$use_pct" -gt 80 ]; then
        warnings=$((warnings + 1))
    fi
done
```

The loop ran, but at the end of the script `$warnings` was always `0`. No increments from inside the disk loop survived.

### What Went Wrong

I added a `echo "inside loop: $warnings"` debug line inside the loop and a matching one after it. The inside-loop line showed `1` (the counter had incremented), but the line after the loop showed `0`. The counter was being modified somewhere that was invisible to the rest of the script. Apparently, bash runs each side of the pipe in a separate subshell when you use pipe (see `man bash`). The `while read` loop was running in a child process that inherited a copy of `$warnings`. Any changes to that copy died the moment the subshell exited

### The Fix

The fix is to avoid putting the `while read` loop on the right side of a pipe. Instead, capture the `df` output into a variable first, then feed it into the loop using a here-string (`<<<`).

Before:
```bash
df -h -x tmpfs | while read -r line; do
    warnings=$((warnings + 1))
done
```

After:
```bash
df_output=$(df -h -x tmpfs -x devtmpfs -x efivarfs -x squashfs)
while read -r line; do
    warnings=$((warnings + 1))
done <<< "$(echo "$df_output" | tail -n +2)"
```

After this change the counter updated correctly across all sections.

### What I Learned

Pipes make producer and consumer of commands easier to read.

---

## Bonus - Section 7: Network Connections

The script counts active established TCP connections using `ss -t state established`. The `ss` command is the modern replacement for `netstat` on Linux and reads directly from kernel socket tables, making it fast even with thousands of connections. See `man ss` for details.

---

Note: I am having issues with `gh` profile switching. I had to upload this through the GitHub file upload system. Apologies if this isn't what you expect.
