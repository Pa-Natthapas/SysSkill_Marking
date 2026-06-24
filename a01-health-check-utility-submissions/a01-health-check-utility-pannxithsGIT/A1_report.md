# A1 Report — System Health Check Script

Platform: Ubuntu 24.04.1 LTS in WSL2 on Windows 11 host

---

## Section A — How to Use the Script

**1. How to make the script executable and run it**

Include a shebang line `#!/bin/bash` on the first line so the OS knows to use bash as the language interpreter and also provide the perms `chmod +x health_check.sh` so the bash script has permission to execute and run. Then enter the line `./health_check.sh`. To check for syntax error use `bash -n health_check.sh` and if nothing prints the syntax is clean.

**2. What each of the six output sections tells you and why it matters**

Section 1 - System Information: basic identity of the machine such as hostname, OS, kernel, architecture, uptime, who is logged in, IP address and user accounts.

Section 2 - CPU Health: shows load averages over 1, 5 and 15 minutes compared against the number of CPU cores and can warn if system is overloaded or display top 5 cpu processes to see the cpu usage etc.

Section 3 - Memory Health: displays total RAM, RAM used and free RAM in MB units along with a usage percentage. Can also warn if usage is high and check swap space etc.

Section 4 - Disk Health: shows disk usage for filesystems. Warns if any disk over 80% full which is useful to know before it causes issues.

Section 5 - Process Health: reports total process count and checks for zombie processes which are processes that have exited but the parent never cleaned up.

Section 6 - Health Summary: prints a single line at the end saying either all checks passed or how many warnings fired so you can quickly see the overall result without reading everything.

**3. What each warning means in practice and under what real conditions would it fire**

[WARNING] CPU load is high fires when the 1 minute load average exceeds the number of CPU cores meaning more tasks are queued than the CPU can handle. This would happen during a heavy compile or if a runaway process is hogging CPU.

[WARNING] Memory usage is high fires when RAM usage goes above 80%. This can happen when running large datasets, too many browser tabs or a program with a memory leak.

[WARNING] Swap usage is high fires when more than 50% of swap is being used meaning the system already ran out of RAM and is using the much slower disk as overflow. Performance will noticeably drop.

[WARNING] Disk space low fires per filesystem when usage exceeds 80%. Common causes are log files growing unchecked or large downloads filling the drive.

[WARNING] Zombie process(es) detected fires when any process is stuck in state Z meaning a parent process is not cleaning up after its children properly.

**4. One concrete scenario in which you would actually use this script**

I might for example use this script when my PC is running slow or something feels off during a long running task like an overnight script or a heavy compile. Instead of guessing I can just run health_check.sh and see whether it is a CPU, memory or disk issue and which process is causing it, then fix it from there.

---

## Section B — Command Reference Table

| Command / tool | What it does | Key flag(s) used | Line # | Sample output |
|---|---|---|---|---|
| `hostname` | prints the machine hostname | none | 10 | BGZ |
| `grep` | searches for a pattern in a file or input | none, `-E` extended regex | 11, 118, 123 | PRETTY_NAME="Ubuntu 24.04.1 LTS" |
| `uname` | prints system information | `-r` kernel version, `-m` architecture | 12, 13 | 6.6.114.1-microsoft-standard-WSL2 |
| `uptime` | shows how long the system has been running and load averages | `-p` human readable | 14, 39 | up 3 hours, 12 minutes |
| `who` | lists currently logged in users | none | 15 | pannxiths pts/0 |
| `wc` | counts lines words or characters | `-l` count lines | 15, 28 | 1 |
| `ip` | shows network interface information | `-o` one line per address, `-4` IPv4 only | 25 | eth0: 172.22.11.129 |
| `awk` | pattern scanning and text processing | `-F` field separator, `NR`, `printf` | 25, 39, 49, 62, 71, 81, 109, 123, 143 | varies by use |
| `sed` | stream editor for text substitution | `s/pattern/replacement/` | 25, 27, 30 | strips /24 from IP |
| `cut` | extracts fields from lines | `-d:` colon delimiter, `-f1` first field | 27, 28 | root |
| `tr` | translates or deletes characters | `-d` delete | 11, 27, 123 | removes quotes from OS name |
| `fold` | wraps long lines at a set width | `-s` break at spaces, `-w 72` width | 30 | wraps user list cleanly |
| `nproc` | prints number of available CPU cores | none | 43 | 16 |
| `free` | displays RAM and swap usage | `-m` output in megabytes | 71, 89 | Mem: 7654 527 6761 |
| `ps` | snapshot of current processes | `aux` all processes, `--sort` sort by column | 62, 109, 140, 143 | full process list |
| `head` | outputs first N lines | `-5` first 5 lines | 62, 109 | top 5 process rows |
| `df` | reports filesystem disk space usage | `-h` human readable sizes | 118 | /dev/sdd 1007G 2.0G 954G 1% / |
| `printf` | formats and prints text with alignment | `%-8s` left aligned string field | 61, 108 | PID      CPU%   COMMAND |
| `tail` | skips first N lines of input | `-n +2` skip header line | 140 | all process lines except header |

---

## Section C — Conditional Logic Walkthrough

**If block 1 — checks if CPU load is higher than core count (line 52)**

```bash
if [ "${load1_int}" -gt "${cores_int}" ]; then
    echo "[WARNING] CPU load is high (load: ${load1}, cores: ${cores})"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi
```

Condition: compares load1_int (1 minute load average multiplied by 100 to make it a whole number) against cores_int (core count also multiplied by 100). True means load is higher than the number of cores.

True branch: prints [WARNING] CPU load is high with the actual values and increments the warning counter.

False branch: prints CPU load is normal.

Trigger example: my machine has 16 cores so cores_int is 1600. If load average was 17.5 then load1_int would be 1750. Since 1750 is greater than 1600 the warning fires. This would happen if too many heavy processes were running at the same time.

---

**If block 2 — checks if memory usage is above 80% (line 82)**

```bash
if [ "${mem_pct_int}" -gt 80 ]; then
    echo "[WARNING] Memory usage is high (${mem_pct}%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi
```

Condition: compares mem_pct_int (memory usage as a whole number percentage) against 80. True means more than 80% of RAM is in use.

True branch: prints [WARNING] Memory usage is high with the percentage and increments the counter.

False branch: prints Memory usage is normal.

Trigger example: my machine has 7654 MB total. If 6200 MB was used that would be around 81% so mem_pct_int would be 81 and 81 is greater than 80 so the warning fires. This would happen running multiple heavy programs at once.

---

**If block 3 — checks if swap space exists (line 92)**

```bash
if [ "${swap_total}" -gt 0 ]; then
    ...nested block 4 inside...
else
    echo "No swap in use"
fi
```

Condition: checks whether swap_total is greater than 0. True means swap space exists on the machine.

True branch: calculates and prints swap stats then runs block 4 to check if usage is too high.

False branch: prints No swap in use and skips entirely to avoid dividing by zero.

Trigger example: my machine has 2048 MB swap so swap_total is 2048 which is greater than 0 so it always enters the true branch on my system.

---

**If block 4 — checks if swap usage is above 50% (line 96, nested inside block 3)**

```bash
if [ "${swap_pct_int}" -gt 50 ]; then
    echo "[WARNING] Swap usage is high"
    warnings=$((warnings + 1))
else
    echo "Swap usage is normal"
fi
```

Condition: compares swap_pct_int (swap usage as a whole number percentage) against 50. True means more than half of swap is in use.

True branch: prints [WARNING] Swap usage is high and increments the counter.

False branch: prints Swap usage is normal.

Trigger example: if swap_used was 1100 MB and swap_total was 2048 MB that would be around 53% so swap_pct_int would be 53 and 53 is greater than 50 so the warning fires. This happens when the machine runs out of RAM and starts heavily using swap.

---

**If block 5 — checks disk usage per filesystem (line 125, inside while loop)**

```bash
if [ -n "${use_pct}" ]; then
    if [ "${use_pct}" -gt 80 ]; then
        echo "[WARNING] Disk space low on ${mountpoint} (${use_pct}%)"
        warnings=$((warnings + 1))
    fi
fi
```

Condition (outer): -n checks that use_pct is not empty, this skips the header row and any lines that do not look like a valid percentage.

Condition (inner): compares use_pct (integer with % already stripped) against 80. True means this filesystem is more than 80% full.

True branch: prints [WARNING] Disk space low on the mountpoint with the percentage and increments the counter.

False branch: nothing printed, disk usage is fine.

Trigger example: if /dev/sdd showed 85% usage then use_pct would be 85 and 85 is greater than 80 so the warning fires.

---

**If block 6 — checks for zombie processes (line 145)**

```bash
if [ "${zombie_count}" -gt 0 ]; then
    echo "[WARNING] ${zombie_count} zombie process(es) detected"
    warnings=$((warnings + 1))
elif [ "${zombie_count}" -eq 0 ]; then
    echo "No zombie processes"
fi
```

Condition: compares zombie_count against 0. True means at least one zombie process was found.

True branch: prints [WARNING] with the count and increments the counter.

False branch (elif): if count is exactly 0 prints No zombie processes.

Trigger example: if a parent process spawned children but never called wait() to collect their exit codes those children would appear as state Z. If 3 existed then zombie_count would be 3 and 3 is greater than 0 so the warning fires.

---

**If block 7 — final health summary (line 159)**

```bash
if [ "${warnings}" -eq 0 ]; then
    echo "All checks passed."
else
    echo "${warnings} warning(s) found. Review the sections above."
fi
```

Condition: checks if the warnings counter equals 0. True means no warnings were triggered anywhere in the script.

True branch: prints All checks passed.

False branch: prints X warning(s) found. Review the sections above. where X is the total count built up throughout the script.

Trigger example: if the disk and CPU sections both fired warnings then warnings would be 2 so 2 equals 0 is false and the script prints 2 warning(s) found. Review the sections above.

---

## Section D — Learning Log

**What I was trying to do**

I was writing the disk health section. The idea was to loop through each filesystem from df -h, extract the usage percentage, strip the % sign and compare it to 80. If it was over 80 I wanted to increment the warnings counter and print a warning.

**What went wrong**

I first wrote the loop like this:

```bash
df -h | grep '^/dev/' | while read line; do
    use_pct=$(echo "$line" | awk '{print $5}' | tr -d '%')
    if [ "$use_pct" -gt 80 ]; then
        warnings=$((warnings + 1))
    fi
done
echo "Warnings: $warnings"
```

The loop seemed to run fine but when I got to the end of the script warnings was always 0. I added echo statements inside the loop and confirmed warnings was incrementing correctly inside but the moment the loop ended it reset back to 0.

**How I investigated**

I ran `bash -x health_check.sh` which prints every command as it executes. That showed me the loop was running and the variable was changing inside. I then went back to the assignment hints section and found the explanation — the pipe before while read creates a subshell. A subshell is a child process with its own copy of all variables. Any changes made inside die when the subshell exits so the parent script warnings variable never actually changed.

**The fix**

```bash
# before — pipe creates subshell, counter resets after loop ends
df -h | grep '^/dev/' | while read line; do
    warnings=$((warnings + 1))
done

# after — here-string feeds data without creating a subshell
df_out=$(df -h | grep '^/dev/')
while read line; do
    warnings=$((warnings + 1))
done <<< "${df_out}"
```

By capturing df output into a variable first and feeding it into the loop with `<<<` (a here-string), the while read loop runs in the current shell so changes to warnings actually stick.

**What I learned**

Pipes silently create subshells and this causes variable changes to not carry back to the parent script. This is easy to miss because the loop looks correct and even runs correctly, the variable just disappears after. The here-string `<<<` pattern is the fix — it feeds a variable into a command without spawning a child process. I now know to check any loop that modifies a variable to make sure it is not connected via a pipe.
