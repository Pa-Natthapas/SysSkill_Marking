# A1 Report — health_check.sh

---

## Section A — How to Use the Script

### Making the Script Executable and Running It

Before you can run health_check.sh, you need to grant it execute permission. By default, a newly created shell script has no execute bit set — the operating system will refuse to run it as a program. To fix this, open your terminal, navigate to the folder containing the script, and run:

```bash
chmod +x health_check.sh
```

The `chmod` command changes file permissions. The +x flag adds the execute x permission for the owner. After that, run the script with:

```bash
./health_check.sh
```

The ./ prefix tells your shell to look for the script in the current directory, rather than searching through the system PATH. Without it, the shell would try to find a system-wide command called health_check.sh and fail. You can also redirect the output to a file for later review:

```bash
./health_check.sh > report.txt
```

Or display it page by page if the output is long:

```bash
./health_check.sh | less
```

You should run this script as a regular user for most sections. Some systems may require sudo to access certain process details. 

---

### What Each Section Tells You and Why It Matters

**Section 1: System Information**

This section provides the baseline identity of the machine. It prints the hostname (the machine's network name), the operating system name and version, the kernel version, and the CPU architecture (e.g., arm64 for Apple Silicon, x86_64 for Intel). It also shows the system uptime (how long the machine has been running without a reboot), the number of users currently logged in, every network interface with its IPv4 address, and every user account listed in /etc/passwd.

This section matters because it is the first thing you check when diagnosing an unfamiliar machine or logging into a remote server. If you are running this script on multiple machines, the hostname tells you immediately which machine the report came from. The OS and kernel version tell you what software versions are compatible and whether security patches are up to date. The IP addresses are essential for network connectivity troubleshooting. It is crucial to know what address a machine is listening on before you can connect to it.

**Section 2: CPU Health**

This section displays the 1-minute, 5-minute, and 15-minute load averages, the number of logical CPU cores, a conditional warning if load is too high, and a table of the top five processes consuming CPU.

Load average is a measure of demand on the CPU over time. A value of 1.0 on a single-core machine means the CPU is exactly at capacity — tasks are being processed as fast as they arrive. On a 4-core machine, the threshold is 4.0. If the 1-minute average exceeds the core count, it means more tasks are waiting than the CPU can immediately handle. The 5-minute and 15-minute averages give you context if the 1-minute spike is high but the 15-minute average is low, it is a short burst, not a chronic problem. The top-5 process table tells you who is responsible, so you can take action (close an application, kill a runaway process, or scale resources).

**Section 3: Memory Health**

This section prints total RAM, used RAM, free RAM, a usage percentage, a conditional warning if usage exceeds 80%, swap space details, a conditional warning if swap is over 50% used, and a table of the top five memory-consuming processes.

Memory pressure is one of the most common causes of a slow machine. When RAM fills up, the operating system starts using swap space (disk-based virtual memory), which is orders of magnitude slower than RAM. An alert at 80% gives you time to act before the system starts swapping heavily. The swap warning at 50% is a secondary signal given that if the system is already using significant swap, performance is already degraded. The top-5 memory table tells you which process to look at or restart.

**Section 4: Disk Health**

This section prints a formatted table of all real filesystems, showing size, used space, available space, and percentage used. For any filesystem exceeding 80% usage, a warning line is printed.

A disk that fills up completely can cause major failures such as application crashes, database corruption, and the inability to write log files. Some applications even fail silently when they cannot write to disk. Running out of disk space on / (root) on a Linux server, for example, can prevent new users from logging in. The 80% threshold gives you a buffer to investigate and clean up before things break.

**Section 5: Process Health**

This section prints the total number of running processes and checks for zombie processes (processes in state Z). A zombie process is one that has finished executing but has not been fully cleaned up because its parent process has not called wait() to collect its exit status. Zombies consume a process ID slot but no CPU or memory. A small number is harmless. A large and growing number of zombies indicates a bug in a parent application that is spawning children but never cleaning them up, meaning that eventually, the machine can run out of PID slots and be unable to start new processes at all.

**Section 6: Health Summary**

This section prints either All checks passed. or X warnings found. Depending on how many warnings were triggered throughout the script. It is a single-line conclusion at the bottom that lets you quickly scan the result without reading the entire output. If the warning count is greater than zero, you can scroll up and read the flagged sections in detail.

---

### What Each Warning Means in Practice

**[WARNING] CPU load is high (load: X, cores: Y)**

This warning fires when the 1-minute load average goes above the number of CPU cores you have. So on an 8-core machine, if the load average hits something like 9.2 that means there are more tasks queued up than the CPU can actually handle at once. For me this would most likely happen when running a machine learning training job with n_jobs=-1 while also having Jupyter and a browser open at the same time,  basically everything competing for CPU at once.

**[WARNING] Memory usage is high (X%)**

Fires when used RAM crosses 80% of total. The most common cause I've run into is loading a large dataset into pandas without thinking about how much memory it actually needs, or just having too many things open at once. If this warning shows up alongside the swap warning it usually means the machine is already struggling and things will feel slow.

**[WARNING] Swap usage is high**

This one fires when more than half of swap space is in use. Swap is basically the system using your SSD as extra RAM which is much slower, so when this triggers everyday things like switching between apps or compiling code start feeling sluggish. I actually saw this warning fire on my own machine swap was at 85%,  which turned out to be Safari background tabs and Discord sitting open doing nothing useful.

**[WARNING] Disk space low on \<mountpoint\> (\<use%\>)**

Fires for any filesystem over 80% full. This one is easy to forget about until something breaks. Log files that never get cleaned up, datasets downloaded for assignments, or build folders that accumulate over time are usually the cause. The dangerous part is that some applications just crash silently when they can't write to disk, so you might not immediately know the disk was the problem.

**[WARNING] X zombie process(es) detected**

Fires when any process shows state Z in the process table. A zombie means the process finished but its parent never cleaned it up properly. A couple of them is fine and pretty normal, but if the number keeps growing while the script runs repeatedly it points to a bug in whatever application is spawning those child processes.

---

### A Concrete Scenario Where I Would Use This Script

One time during a machine learning assignment I was training a Random Forest on a huge CSV file, something like 500,000 rows, while also running Jupyter, PostgreSQL, and I had left a pandas profiling job going in the background that I completely forgot about. About half an hour in everything just died — the kernel stopped responding, my terminal was lagging, the training progress bar froze and I just stared at it for a while not knowing what was happening.

I didn't want to reboot because I'd lose the whole training run so I opened a new terminal tab and ran health_check.sh. Memory was at 94%, swap was at 71%, and when I looked at the top-5 memory table the pandas profiling process was sitting there eating 31% of RAM by itself. I genuinely forgot it was still running. The CPU load was also at 11.2 on an 8-core machine because scikit-learn had spawned 8 parallel jobs with n_jobs=-1 and they were all fighting each other on top of everything else.

I killed the profiling process, changed n_jobs to 4, and within about a minute the machine was fine again. If I didn't have the script I would have just rebooted, lost everything, and had no idea what actually went wrong.

---

## Section B — Command Reference Table

| Command / Tool | What It Does | Key Flag(s) Used | Line # in Script | Sample Output from Machine |
|---|---|---|---|---|
| `hostname` | Prints the machine's network name | none | 7 | `penguin.local` |
| `sw_vers -productName` | Prints the macOS product name | `-productName` returns name only | 10 | `macOS` |
| `sw_vers -productVersion` | Prints the macOS version number | `-productVersion` returns version | 11 | `14.4.1` |
| `uname -r` | Prints the kernel release version | `-r` = release version | 14 | `23.4.0` |
| `uname -m` | Prints the CPU hardware architecture | `-m` = machine hardware name | 15 | `arm64` |
| `uptime` | Shows how long the system has been running, plus load averages | none | 17, 40 | `21:23  up 1 day,  6:12, 2 users, load averages: 0.54 0.72 0.90` |
| `who` | Lists users currently logged in with terminal and login time | none | 19 | `songpon   console  May 18 09:04` |
| `wc -l` | Counts the number of lines in input | `-l` = count lines only | 19, 31, 154, 159  | `1` |
| `ifconfig` | Displays network interface configuration including IP addresses | none | 24 | `en0: flags=8863<UP,...>` then `inet 192.168.1.42 ...` |
| `cut -d: -f1` | Splits each line on a delimiter and gets a specific field | `-d:` sets delimiter to colon; `-f1` takes field 1 | 30 | `root` then `daemon` then `nobody` etc. |
| `sysctl -n hw.logicalcpu` | Prints the number of logical CPU cores | `-n` = output value only, no key label | 48 | `8` |
| `sysctl -n vm.pagesize` | Prints the system memory page size in bytes | `-n` = value only | 71 | `16384` |
| `sysctl -n hw.memsize` | Prints total installed RAM in bytes | `-n` = value only | 72 | `17179869184` |
| `sysctl vm.swapusage` | Prints current swap space total, used, and free | none | 99 | `vm.swapusage: total = 2048.00M  used = 256.00M  free = 1792.00M` |
| `vm_stat` | Prints virtual memory statistics as page counts | none | 76,77 | `Pages active: 123456.` |
| `ps aux` | Lists all running processes with user, PID, CPU%, MEM%, and command | `a` = all users; `u` = user-oriented format; `x` = include non-terminal processes | 154, 159 | `USER PID %CPU %MEM VSZ RSS TT STAT STARTED TIME COMMAND` |
| `ps aux -r` | Lists all processes sorted by CPU usage descending (for macOS) | `-r` = sort by CPU descending | 65 | same as ps aux but sorted |
| `ps aux -m` | Lists all processes sorted by memory usage descending (for macOS) | `-m` = sort by memory descending | 120 | same as ps aux but sorted by MEM% |
| `df -h` | Reports disk filesystem usage in human-readable sizes | `-h` = human-readable (KB, MB, GB) | 120 | `/dev/disk3s1  460Gi  198Gi  262Gi  43%  /` |
| `awk` | Pattern scanning and text processing language; used for field extraction and arithmetic | `-F` sets field separator; `NR` = current record number; `$N` = Nth field; `gsub()` = global substitution; `BEGIN` = runs before any input | multiple | varies by use |
| `grep` | Searches input for lines matching a pattern | `-v` inverts match (exclude); `-q` = quiet mode (exit code only); `-c` = count matching lines | multiple | varies |
| `tr` | Translates or deletes characters from input | `-d` = delete specified characters | multiple (I can't count anymore) | strips `%`, spaces, or `M` from numbers |
| `sed` | Stream editor for find and replace on text | `s/pattern/replacement/g` = substitute globally | 17, 33 | transforms comma-separated user list |
| `head` | Outputs the first N lines of input | `-5` or `-n 5` = first 5 lines | 65, 120 | top 5 process rows |
| `sort` | Sorts lines of text | `-rn` = reverse numeric sort | used indirectly via ps flags | sorted process list |

---

## Section C — Conditional Logic Walkthrough

### If Block #1: CPU load vs. core count

```bash
LOAD1_INT=$(echo "$LOAD1" | awk '{printf "%d", $1 * 100}')
CORES_INT=$((CORES * 100))

if [ "$LOAD1_INT" -gt "$CORES_INT" ]; then
    echo "[WARNING] CPU load is high (load: $LOAD1, cores: $CORES)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi
```

**Condition:** `$LOAD1_INT` (the 1-minute load average multiplied by 100, as an integer) is compared against `$CORES_INT` (the number of CPU cores multiplied by 100). Multiplying both by 100 is necessary because bash's `-gt` operator only works with integers — load averages like `1.42` cannot be compared directly. True means the CPU is currently handling more demand than it has capacity for.

**True branch:** Prints `[WARNING] CPU load is high (load: X, cores: Y)` using the original decimal values for readability, and increments the warning counter.

**False branch:** Prints `CPU load is normal`.

**Trigger example:** On a machine with 4 cores, if the 1-minute load average is `5.20`, then `LOAD1_INT = 520` and `CORES_INT = 400`. Since `520 -gt 400` is true, the warning fires. On the test machine (8 cores, load avg `0.54`), `LOAD1_INT = 54` vs `CORES_INT = 800` — condition is false, so it prints normal.

---

### If Block #2: Memory usage percentage

```bash
USAGE_INT=$(awk "BEGIN {printf \"%d\", $USED_MB / $TOTAL_MB * 100}")

if [ "$USAGE_INT" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($USAGE_PCT%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi
```

**Condition:** `$USAGE_INT` (used RAM divided by total RAM, multiplied by 100, truncated to integer) is compared against the hard-coded threshold of `80`. True means more than 80% of physical RAM is actively in use.

**True branch:** Prints `[WARNING] Memory usage is high (X%)` using the decimal percentage for precision, and increments the warning counter.

**False branch:** Prints `Memory usage is normal`.

**Trigger example:** If a machine has 8 GB total RAM and 7 GB in use, `USED_MB = 7168` and `TOTAL_MB = 8192`. Then `USAGE_INT = 87`. Since `87 -gt 80` is true, the warning fires. On my machine at 42.3% usage , `USAGE_INT = 42` condition is false, and hence, it prints memory usage is normal 

---

### If Block #3: Swap availability and swap usage

```bash
if [ -z "$SWAP_TOTAL" ] || [ "$SWAP_TOTAL" = "0.00" ]; then
    echo "No swap in use"
else
    echo "Swap: total = ${SWAP_TOTAL}MB, used = ${SWAP_USED}MB"
    SWAP_TOTAL_INT=$(awk "BEGIN {printf \"%d\", $SWAP_TOTAL}")
    SWAP_USED_INT=$(awk "BEGIN {printf \"%d\", $SWAP_USED}")
    if [ "$SWAP_USED_INT" -gt "$((SWAP_TOTAL_INT / 2))" ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
fi
```

**Condition (outer):** `-z "$SWAP_TOTAL"` checks whether the variable is empty. `|| [ "$SWAP_TOTAL" = "0.00" ]` also matches if the value is literally `0.00`. Either condition means the machine has no swap configured. True means there is no swap to report.

**True branch (outer):** Prints `No swap in use` and skips all swap math.

**False branch (outer — contains an inner if):** Prints swap totals, then checks inner condition.

**Condition (inner):** `$SWAP_USED_INT` (swap used, as integer MB) compared against `$SWAP_TOTAL_INT / 2` (half of total swap). True means more than 50% of swap is consumed.

**True branch (inner):** Prints `[WARNING] Swap usage is high` and increments counter.

**False branch (inner):** Prints `Swap usage is normal`.

**Trigger example (inner):** If swap total is 2048 MB and used is 1200 MB, then `SWAP_USED_INT = 1200` and `SWAP_TOTAL_INT / 2 = 1024`. Since `1200 -gt 1024` is true, the warning fires. 

On my machine, swap total was 6144 MB and used was 5216 MB, so `SWAP_USED_INT = 5216` and `SWAP_TOTAL_INT / 2 = 3072`. 
Since `5216 -gt 3072` is true, the warning fired: `[WARNING] Swap usage is high`. It actually ended up triggering when I ran the script

---

### If Block #4 — Per-filesystem disk usage

```bash
while read -r line; do
    echo "$line" | grep -q '^/dev/' || continue

    MOUNT=$(echo "$line" | awk '{print $6}')
    USE_RAW=$(echo "$line" | awk '{print $5}')
    USE_INT=$(echo "$USE_RAW" | tr -d '%')

    if [ "$USE_INT" -gt 80 ]; then
        echo "[WARNING] Disk space low on $MOUNT ($USE_RAW)"
        warnings=$((warnings + 1))
    fi
done <<< "$DF_OUTPUT"
```

**Condition:** `$USE_INT` (the filesystem usage percentage with the `%` character stripped by `tr -d '%'`) compared against `80`. This runs inside a loop, once per line of `df` output, so it fires independently for each mounted filesystem. True means that specific filesystem is over 80% full.

**True branch:** Prints `[WARNING] Disk space low on <mountpoint> (<use%>)` with the mount point and original percentage string, and increments the counter. Note that `warnings` updates correctly here because the loop uses a here-string `<<< "$DF_OUTPUT"` rather than a pipe — this keeps the loop in the current shell, not a subshell.

**False branch:** No output, if a filesystem is under 80%, the script silently moves on.

**Trigger example:** If `/dev/disk1s1` is mounted on `/` and reports `93%` usage, then after `tr -d '%'`, `USE_INT = 93`. Since `93 -gt 80` is true, the warning fires: `[WARNING] Disk space low on / (93%)`. On the test machine, the root filesystem is at 43%, so no warning fires.

---

### If Block #5: Zombie process detection

```bash
ZOMBIE_COUNT=$(ps aux | awk '$8 ~ /Z/' | grep -v grep | wc -l | tr -d ' ')

if [ "$ZOMBIE_COUNT" -gt 0 ]; then
    echo "[WARNING] $ZOMBIE_COUNT zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
```

**Condition:** `$ZOMBIE_COUNT` (the number of lines in `ps aux` output where field 8, the STAT column, matches the pattern `/Z/`) compared against `0`. True means at least one zombie process exists.

**True branch:** Prints `[WARNING] X zombie process(es) detected` using the actual count, and increments the counter.

**False branch:** Prints `No zombie processes`.

**Trigger example:** If a buggy daemon spawned 3 child processes that exited but were never reaped, `ps aux` would show three lines with `Z` in the STAT column. `ZOMBIE_COUNT = 3`, and since `3 -gt 0` is true, the warning fires: `[WARNING] 3 zombie process(es) detected`. On the test machine, `ZOMBIE_COUNT = 0` i.e. condition is false.

---

### If Block #6 — Final health summary

```bash
if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi
```

**Condition:** `$warnings` (the running total of all warning events accumulated across all previous sections) compared against `0` with the `-eq` (equal) operator. True means no warnings were triggered anywhere in the script.

**True branch:** Prints `All checks passed.`

**False branch:** Prints `X warning(s) found. Review the sections above.`,  where X is the exact count.

**Trigger example:** If the CPU section triggered once and the disk section triggered twice, `warnings = 3`. Since `3 -eq 0` is false, the script prints `3 warning(s) found. Review the sections above.` On a healthy machine with nothing over threshold, `warnings = 0` i.e. condition is true and the script prints `All checks passed.`

---

## Section D — Learning Log

### What I Was Trying to Do

I was writing Section 4 (Disk Health) and wanted to loop over each line of `df -h` output, extract the usage percentage, compare it to 80, and print a warning if exceeded. I also needed the `warnings` variable to increment correctly so that the Section 6 summary would show the right count. My first instinct was to pipe `df -h` directly into a `while read` loop, which looked clean and readable.

### What Went Wrong

I wrote the loop like:

```bash
df -h | grep '^/dev/' | while read -r line; do
    USE_INT=$(echo "$line" | awk '{print $5}' | tr -d '%')
    if [ "$USE_INT" -gt 80 ]; then
        echo "[WARNING] Disk space low"
        warnings=$((warnings + 1))
    fi
done

echo "Total warnings: $warnings"
```

The warning printed correctly to the screen when a filesystem was over 80%. But the final `echo "Total warnings: $warnings"` always printed `0`, even when the warning had clearly fired. The Section 6 summary kept saying `All checks passed.` no matter what.

There was no error message and the script ran without crashing. The wrong output was:

```
[WARNING] Disk space low on / (83%)
Total warnings: 0         ← should have been 1
```

### How I Investigated

I thought I had a typo in the variable name, so I added `echo "Inside loop, warnings=$warnings"` inside the loop body. That showed the correct value mid-loop (`warnings=1`). But outside the loop it dropped back to `0`, which meant that the variable was changing inside and then reverting outside.

I searched for "bash while loop variable not updating" and found an explanation of how pipes create subshells. I read the bash manual section on subshells (`man bash`, search for "pipe") and confirmed that every component of a pipeline runs in a **separate child process**. A child process has its own copy of all variables. Changes to those copies never propagate back to the parent.

I also noticed the assignment details had a specific warning about this exact pattern with the fix included in the hints section (Dumb move, I know)

### The Fix

I captured the `df` output into a variable first, then fed it to the while loop using a **here-string** (`<<<`), which does not create a subshell for the loop body:

```bash
# Before  pretty broken cause loop runs in subshell, warnings changes are lost)
df -h | grep '^/dev/' | while read -r line; do
    warnings=$((warnings + 1))
done

# After (correct since now, loop runs in current shell, warnings updates for real)
DF_OUTPUT=$(df -h | grep '^/dev/')
while read -r line; do
    warnings=$((warnings + 1))
done <<< "$DF_OUTPUT"
```

After this change, `$warnings` held the correct count after the loop finished, and the Section 6 summary printed the right message.

### What I Learned

The most important thing I learned is that **pipes in bash always create subshells**, and subshells get copies of variables, not references to the originals. Any variable modification inside a piped loop is silently discarded when the subshell exits. This is a fundamental bash behavior that is easy to miss because the script runs without any error. The here-string `<<<` is the clean solution: it feeds a string into a command's stdin without creating a subshell for the receiving loop. I also learned to test variable state at multiple points in a script using `echo "DEBUG: var=$var"` lines, rather than assuming that because the script runs without errors, the logic must be correct.
