# A1: System Health Check Script
**ICCS121 Syskills — Module 1 Mini Project**
Mahidol University International College

| | |
|---|---|
| **Released** | After L06 |
| **Due** | on GitHub classroom |
| **Weight** | 10% of final grade |
| **Submission** | GitHub classroom |

---

## Overview

You have spent the first six lectures learning the building blocks of the Linux/macOS command line: navigating the filesystem, piping commands together, processing text with `grep`/`awk`/`sed`, managing processes, and writing shell scripts.

This assignment asks you to put all of it together.

You will build **`health_check.sh`** — a utility script that inspects your own machine and prints a structured health report. When you are done, you will have a real tool you can run whenever you want to understand what your system is doing.

You will also write **`A1_report.md`** — a technical document explaining every command in your script and walking through your conditional logic. The report is your proof that you understand your own code.

---

## Platform — Pick One

Choose **macOS** OR **Linux**. You only need to write the script for the platform you have access to.

- If your daily machine is a **Mac**: write your script for macOS. The macOS commands shown in this document apply.
- If your daily machine is **Windows**: install a **Linux VM** (Ubuntu/Debian/Fedora in VirtualBox, VMware, WSL2, or multipass) and write your script for Linux. Run and test inside that VM.
- If you have **both** (e.g., a Mac plus a Linux VM), still pick one and stay on it for the whole assignment. Do not switch mid-way.

You do **not** need to make the script work on the other platform. The cross-platform OS-detection conditional mentioned in older versions of this document is **not required**.

State your chosen platform at the very top of your `A1_report.md`, for example:
- *"Platform: macOS 14.4 on M2 MacBook Air"*
- *"Platform: Ubuntu 22.04 in VirtualBox on Windows 11 host"*

The grader will run your script on the platform you declared.

---

## Academic Integrity

**Write the code yourself.** Do not use ChatGPT, Claude, GitHub Copilot, Cursor, or any other AI tool to generate the script. Every line of the script must come from your own keyboard.

You may:
- Use `man <command>` in your terminal to look up flags
- Read official documentation (GNU Coreutils, Apple man pages)
- Discuss the *approach* (not the code) with classmates
- Ask the instructor during office hours

The report asks you to explain each line. If you cannot do that, it will be clear the code is not yours. Grading includes a 

**Spot-check**: the instructor may pick two or three lines from your script and ask you to explain them out loud.

---

## Part 1 — The Script: `health_check.sh`

### How to run it

```bash
chmod +x health_check.sh
./health_check.sh
```

The output has six sections, each with a visible header (`=== Section Name ===`).
Normal status lines have no prefix. Warning lines are prefixed with `[WARNING]`.

---

### Section 1 — System Information

Print each of the following on its own labeled line:

| Field | Source hint |
|---|---|
| Hostname | `hostname` |
| OS name and version | `uname -s`, `/etc/os-release` (Linux) or `sw_vers` (macOS) |
| Kernel version | `uname -r` |
| CPU architecture | `uname -m` |
| Uptime | `uptime` |
| Number of users currently logged in | `who \| wc -l` |
| IP address on each network interface | Linux: `ip -o addr` (or `ifconfig`) / macOS: `ifconfig` |
| All user accounts on the machine | `cut -d: -f1 /etc/passwd` |

For **IP addresses**: print one line per interface in the form `<iface>: <ip>` (e.g., `en0: 192.168.1.42`, `lo0: 127.0.0.1`). Include interfaces that are up and have an IPv4 address. You may skip interfaces with no address.

For **user accounts**: print the list (one username per line, or comma-separated). Include all entries from `/etc/passwd` — system accounts (`root`, `daemon`, `_www`, etc.) count. You do **not** need to filter system vs human users.

---

### Section 2 — CPU Health

1. Print the **1-minute, 5-minute, and 15-minute load averages** (extract from `uptime`). The `uptime` output format differs slightly between macOS and Linux — see the load-average hint at the bottom of this document.
2. Print the **number of logical CPU cores**.
   - Linux: `nproc`
   - macOS: `sysctl -n hw.logicalcpu`
3. **Conditional:** If the 1-minute load average exceeds the number of CPU cores, print `[WARNING] CPU load is high (load: X, cores: Y)`. Otherwise print `CPU load is normal`.

   > **What load average means:** A value of `1.0` on a 1-core machine means the CPU is exactly at capacity. On a 4-core machine, the threshold for "overloaded" is `4.0`. If the 1-minute average exceeds your core count, tasks are waiting in queue.

4. Print the **top 5 processes by CPU usage** in a table with columns: PID, CPU%, COMMAND.

---

### Section 3 — Memory Health

1. Print **total RAM, used RAM, and free RAM** in human-readable format (MB or GB).
2. Calculate and print **memory usage as a percentage** (used ÷ total × 100, one decimal place).
3. **Conditional:** If usage > 80%, print `[WARNING] Memory usage is high (X%)`. Otherwise print `Memory usage is normal`.
4. If the machine has swap space, print its total and used. **Conditional:** If swap usage > 50%, print `[WARNING] Swap usage is high`.
5. Print the **top 5 processes by memory usage** in a table with columns: PID, MEM%, COMMAND.

> **Use the commands for your chosen platform** (see "Platform — Pick One" above):
> - **Linux:** `free -m` gives total / used / free in MB directly.
> - **macOS:** does *not* have `free`. Use `vm_stat` (reports page counts, not bytes) and `sysctl -n hw.memsize` (total RAM in bytes). Multiply page counts by page size (get it from `sysctl -n vm.pagesize` — typically 4096 on Intel Macs, 16384 on Apple Silicon) to convert to bytes, then divide by 1024×1024 for MB. See the macOS memory worked hint at the end of this document.
>
> Only write the branch for your chosen platform. No OS-detection conditional is needed.

---

### Section 4 — Disk Health

1. Print the output of `df -h` (human-readable sizes) for all real filesystems.
   - You may filter out pseudo-filesystems (e.g., `tmpfs`, `devfs`) if you want cleaner output.
2. **Conditional inside a loop:** For each filesystem, if the usage percentage exceeds **80%**, print `[WARNING] Disk space low on <mountpoint> (<use%>)`.

> The `Use%` column from `df` looks like `78%`. You cannot compare `"78%"` with a number directly — bash only does integer comparisons. You will need to strip the `%` before the comparison. Think about how `awk` or `sed` can remove the last character of a string.

---

### Section 5 — Process Health

1. Print the **total number of currently running processes**.
2. Count processes in **zombie state** (`Z` in the STAT/S column).

   > **What is a zombie process?**
   > When a process exits, it does not immediately disappear. It stays in the process table as a "zombie" (state `Z`) until its parent calls `wait()` to collect its exit code. If the parent never does this, the zombie stays forever — wasting a PID slot but consuming no CPU or memory. A few zombies are normal. A large and growing number means something is wrong with the parent.
   >
   > Find them with: `ps aux | awk '$8 ~ /Z/'`
   > (The STAT column is field 8 on most systems — verify on yours: run `ps aux | head -1` and count which numbered column is `STAT`. If your `STAT` is in field 7 or 9, change `$8` accordingly.)

3. **Conditional:** If any zombies exist, print `[WARNING] X zombie process(es) detected`. Otherwise print `No zombie processes`.

---

### Section 6 — Health Summary

At the very end of your script, print one of:

- `All checks passed.` — if no `[WARNING]` lines were printed
- `X warning(s) found. Review the sections above.` — if any warnings fired

**Implementation requirement:** Use a **counter variable** (e.g., `warnings=0`). Every time your script decides to print a `[WARNING]` line, also increment this counter (`warnings=$((warnings + 1))`). Check the counter at the end to decide which message to print.

This means your conditionals must do two things at once: print the warning *and* increment the counter.

---

### Mandatory bash requirements

The report will ask you to identify every item in this table inside your script.

| Requirement | Minimum |
|---|---|
| `#!/bin/bash` shebang on line 1 | 1 |
| Named variables (assigned with `=`) | ≥ 6 |
| `if` / `elif` / `else` blocks | ≥ 4 |
| Pipes (`\|`) | ≥ 4 |
| `awk` | ≥ 1 |
| `grep` | ≥ 1 |
| Command substitution `$(...)` | ≥ 4 |
| Warning counter variable | 1 (Section 6) |

---

### Output format

- Section headers: `=== Section Name ===`
- Warning lines: start with `[WARNING]`
- One blank line between sections
- Column headers for your top-5 process tables (PID, CPU%/MEM%, COMMAND)

---

### Example output (complete — macOS run, no warnings)

```
=== System Information ===
Hostname:        penguin.local
OS:              macOS 14.4
Kernel:          23.4.0
Architecture:    arm64
Uptime:          up 1 day, 6:12
Logged-in users: 1
IP addresses:
  en0:  192.168.1.42
  lo0:  127.0.0.1
User accounts (28 total):
  root, daemon, nobody, _www, _mysql, _spotlight, _windowserver,
  _networkd, _timed, _coreaudiod, _locationd, _trustd, _usbmuxd,
  _atsserver, _displaypolicyd, _gamecontrollerd, _hidd, _iconservices,
  _installassistant, _mdnsresponder, _securityagent, _softwareupdate,
  _sshd, _taskgated, _unknown, daemon, songpon

=== CPU Health ===
Load average (1m / 5m / 15m): 0.54 / 0.72 / 0.90
CPU cores: 8
CPU load is normal

Top 5 processes by CPU:
PID     CPU%   COMMAND
 891    14.2   Xcode
1204     6.7   clangd
3014     3.1   WindowServer
2871     2.4   Google Chrome
 745     1.8   kernel_task

=== Memory Health ===
Total:  16384 MB
Used:    9102 MB
Free:    7282 MB
Usage:  55.6%
Memory usage is normal
Swap:   total = 2048 MB, used = 256 MB (12.5%)
Swap usage is normal

Top 5 processes by memory:
PID     MEM%   COMMAND
 891    12.4   Xcode
2871     8.1   Google Chrome
3501     5.6   Slack
1204     3.9   clangd
4102     2.8   Spotify

=== Disk Health ===
Filesystem       Size    Used   Avail Capacity  Mounted on
/dev/disk3s1    460Gi   198Gi   262Gi     43%   /
/dev/disk3s5    460Gi    45Gi   262Gi     15%   /System/Volumes/VM
/dev/disk3s6    460Gi    20Ki   262Gi      1%   /System/Volumes/Preboot

=== Process Health ===
Total processes: 412
No zombie processes

=== Health Summary ===
All checks passed.
```

### Example output (the warning case — illustrative)

When something does trigger a warning, the relevant lines look like this (showing only the changed lines):

```
=== CPU Health ===
Load average (1m / 5m / 15m): 12.40 / 9.80 / 7.20
CPU cores: 8
[WARNING] CPU load is high (load: 12.40, cores: 8)
...

=== Disk Health ===
...
[WARNING] Disk space low on / (92%)

=== Process Health ===
Total processes: 418
[WARNING] 3 zombie process(es) detected

=== Health Summary ===
3 warning(s) found. Review the sections above.
```

---

## Part 2 — The Report: `A1_report.md`

Write the report in Markdown. Four sections, all required.

---

### Section A — How to Use the Script (≥ 200 words)

1. How to make the script executable and run it
2. What each of the six output sections tells you and why it matters
3. What each warning means in practice — under what real conditions would it fire?
4. One concrete scenario in which you would actually use this script (not a hypothetical — describe a realistic situation from your life as a student or developer)

---

### Section B — Command Reference Table

For every distinct command or built-in used in your script, fill in one row.

| Command / tool | What it does | Key flag(s) you used | Line # in script | Sample output from your machine |
|---|---|---|---|---|
| `uname -s` | Prints the OS kernel name | `-s` prints kernel name only | 14 | `Darwin` |
| ... | | | | |

**Minimum 10 rows.** If you used the same command in multiple places with different flags, give it separate rows.

---

### Section C — Conditional Logic Walkthrough

For **every `if` block** in your script, write one entry using this structure:

---

**If block #N — \<what it checks in plain English\>**

```bash
# paste your exact code here
```

- **Condition:** What two things are being compared? What does `true` mean here?
- **True branch:** What does the script print or do?
- **False branch:** What does the script print or do?
- **Trigger example:** Give a specific value that would cause the condition to be `true`. If it never triggered on your machine during testing, give a hypothetical realistic value and explain why it would trigger.

---

### Section D — Learning Log

Describe **one real problem** you ran into while writing this script and how you solved it.

Required structure:

1. What you were trying to do
2. What went wrong — include the error message or wrong output if you have it
3. How you investigated it (what commands, man pages, or docs did you look at?)
4. What the fix was (show the before and after)
5. What you learned

**Minimum 150 words.** This section must describe something that actually happened to you. It cannot be generic.

---

## Submission Checklist

Before you zip and submit:

```
<student_id>_A1/
├── health_check.sh      ← your script
└── A1_report.md         ← your report
```

- [ ] `health_check.sh` runs without errors on your machine
- [ ] `bash -n health_check.sh` (syntax check) passes with no output
- [ ] All 6 sections appear in the output
- [ ] `[WARNING]` prefix appears on warning lines only
- [ ] Report has all four sections (A, B, C, D)
- [ ] Section B has ≥ 10 rows
- [ ] Section C covers every `if` block in the script
- [ ] Folder is named `<student_id>_A1` before zipping

---

## Grading

| Component | Points |
|---|---|
| Script runs without errors | 20 |
| Section 1 — all system info fields present | 5 |
| Section 2 — load avg, cores, conditional, top-5 table | 15 |
| Section 3 — memory stats, %, conditional, top-5 | 20 |
| Section 4 — df loop, per-filesystem conditional | 15 |
| Section 5 — zombie count and conditional | 10 |
| Section 6 — warning counter and correct summary line | 5 |
| All mandatory bash requirements met | 10 |
| Report A — usage explanation | 5 |
| Report B — command table (≥ 10 rows, accurate) | 5 |
| Report C — all `if` blocks walked through | 5 |
| Report D — genuine learning log | 5 |
| **Total** | **120 → mapped to 100%** |

---

## Bonus (+10)

Add **Section 7** to your script. Choose one. Implement only for your chosen platform — the cross-platform hints below show both options so you can pick the right command, not so you must support both.

**(A) Network connections**
Count the number of active TCP connections. Print a `[WARNING]` if the count exceeds 50. Hint: `netstat` or `ss` (Linux) / `netstat` (macOS).

**(B) Open file descriptors**
List the top 3 processes with the most open file descriptors. Hint: `lsof` with `awk` and `sort`.

**(C) Recent system errors**
Print the last 5 lines from the system log that contain the word `error` or `Error`. Hint: `journalctl` (Linux) or `log show` (macOS).

Add one paragraph to your report explaining what your chosen metric means and when it would be useful.

---

## Hints

These are starting points — not solutions. Figure out the rest yourself.

**Integer comparison (bash does not do floats):**
```bash
if [ "$used_mb" -gt "$threshold_mb" ]; then
    echo "[WARNING] ..."
    warnings=$((warnings + 1))
fi
```

> Load averages are decimals like `1.42`. You cannot use `-gt` on them directly.
> One approach: multiply by 100 with `awk` to get an integer (`142`), then compare.

**Strip `%` from df output:**
```bash
# df -h gives "78%" — you need the integer 78
# How would awk or sed remove the last character?
```

**Section 4 — looping over df output (important pattern to know):**

If you write the disk loop like this, your warning counter will silently break:

```bash
# ❌ This looks right but the counter never updates outside the loop
warnings=0
df -h | while read line; do
    warnings=$((warnings + 1))   # modifying a COPY — changes die when loop ends
done
echo $warnings   # always 0
```

Why: the `|` pipe runs `while read` in a **subshell** — a child process with its own copy of every variable. Changes made inside die when the subshell exits.

Fix: capture `df` output into a variable first, then feed it into the loop with `<<<`:

```bash
# ✅ Loop runs in the current shell — counter updates correctly
DF_OUTPUT=$(df -h)

while read line; do
    warnings=$((warnings + 1))   # modifying the real variable
done <<< "$DF_OUTPUT"

echo $warnings   # correct count
```

`<<< "$variable"` is called a **here-string**. It feeds a string directly into a command's stdin — same idea as `< file`, but from a variable. The `while read` loop itself runs in the current shell, so your variables are real.

**Count lines (and the grep pitfall):**
```bash
count=$(ps aux | grep -c "Z")
# Warning: grep -c includes the grep process itself in the count.
# How would you exclude it?
```

**Top 5 by CPU — Linux:**
```bash
ps aux --sort=-%cpu | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $3, $11}' | head -5
```

**Top 5 by CPU — macOS:**
```bash
ps aux -r | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $3, $11}' | head -5
```

> Use the line for your chosen platform.

**Top 5 by memory — Linux:**
```bash
ps aux --sort=-%mem | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $4, $11}' | head -5
```

**Top 5 by memory — macOS:**
```bash
ps aux -m | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $4, $11}' | head -5
```

> Note the field swap: in `ps aux`, CPU% is column 3 and MEM% is column 4.

**Parse IP addresses from `ifconfig` (macOS):**

`ifconfig` output is multi-line per interface:
```
en0: flags=8863<UP,...> mtu 1500
        inet 192.168.1.42 netmask 0xffffff00 broadcast 192.168.1.255
        inet6 fe80::...
lo0: flags=8049<UP,...> mtu 16384
        inet 127.0.0.1 netmask 0xff000000
```
One way to get `iface: ip` pairs is to remember the most recent interface name as `awk` walks the lines:
```bash
ifconfig | awk '
    /^[a-z]/ { iface=$1; sub(":","",iface) }
    /^[[:space:]]+inet / { print iface ": " $2 }
'
```

**Parse IP addresses from `ip -o addr` (Linux):**

`ip -o addr` prints one line per address, which is much easier:
```
2: en0    inet 192.168.1.42/24 brd 192.168.1.255 scope global ...
```
```bash
ip -o -4 addr | awk '{print $2 ": " $4}' | sed 's|/.*||'
```

**`df` column header — macOS vs Linux:**

The 5th column of `df -h` is the percentage on both platforms, but the **header label differs**:
- macOS: `Capacity` → `43%`
- Linux: `Use%` → `43%`

If you use a positional `awk '{print $5}'` you don't care about the header. If you grep by header name, you'll need to choose the right one.

**Extract load averages from `uptime`:**

The output format differs between platforms:
- **macOS** (note the `s` — three numbers separated by spaces):
  ```
  21:23  up 1 day,  6:12, 2 users, load averages: 1.42 0.89 0.71
  ```
- **Linux** (no `s` — three numbers separated by commas):
  ```
  21:23:45 up 1 day,  6:12,  2 users,  load average: 1.42, 0.89, 0.71
  ```

Run `uptime` on your own machine first and look at the exact output. One pattern that handles both is splitting on the literal text:
```bash
uptime | awk -F'load average[s]*: ' '{print $2}'
# macOS prints: "1.42 0.89 0.71"
# Linux prints: "1.42, 0.89, 0.71"
```
You can then pull out the first number with another `awk` (or `cut`), remembering that on Linux there is a trailing comma.

**Memory math on macOS — worked example:**

`vm_stat` prints page counts, not bytes. To get used memory in MB:

```bash
PAGE_SIZE=$(sysctl -n vm.pagesize)            # 16384 on Apple Silicon, 4096 on Intel
TOTAL_BYTES=$(sysctl -n hw.memsize)           # total RAM in bytes
TOTAL_MB=$(( TOTAL_BYTES / 1024 / 1024 ))

# vm_stat output has lines like: "Pages active:    123456."
# The trailing period must be stripped before arithmetic.
ACTIVE=$(vm_stat | awk '/Pages active/ {gsub("\\.",""); print $3}')
WIRED=$(vm_stat | awk '/Pages wired down/ {gsub("\\.",""); print $4}')

USED_MB=$(( (ACTIVE + WIRED) * PAGE_SIZE / 1024 / 1024 ))
FREE_MB=$(( TOTAL_MB - USED_MB ))
```

"Used memory" on macOS is debatable — Apple's Activity Monitor counts `active + wired + compressed`. Using `active + wired` gets you close enough for this assignment; you don't need to match Activity Monitor exactly. Just be consistent and explain your choice in the report.

**Swap on macOS:**
```bash
sysctl vm.swapusage
# vm.swapusage: total = 2048.00M  used = 256.00M  free = 1792.00M  (encrypted)
```
Pull `total` and `used` out with `awk`. If `total = 0.00M`, your Mac currently has no swap allocated — that's normal on a machine with lots of free RAM. In that case, print `No swap in use` and skip the conditional.

**Swap on Linux:** appears in the `Swap:` row of `free -m` output. If the row's totals are 0, behave the same way as macOS-with-no-swap.

---

## Key Commands from Lectures

| What you need | Commands to start with |
|---|---|
| OS and hardware info | `uname`, `hostname`, `uptime` |
| Logged-in users | `who` |
| CPU core count | `nproc` (Linux), `sysctl -n hw.logicalcpu` (macOS) |
| Load average | `uptime` |
| Process list | `ps aux`, `ps -eo` |
| Sort processes | `--sort=-%cpu` (Linux `ps`) |
| Memory — Linux | `free -m` |
| Memory — macOS | `vm_stat`, `sysctl -n hw.memsize` |
| Disk usage | `df -h` |
| Zombie detection | `ps aux` → look at STAT column |
| Text extraction | `awk`, `cut`, `grep`, `sed` |
| Integer arithmetic | `$(( expr ))`, `awk 'BEGIN { ... }'` |

---

*Questions? Post on the course discord and tag @SyskillsTA.*

*Keep the script after the semester — it is genuinely useful.*
