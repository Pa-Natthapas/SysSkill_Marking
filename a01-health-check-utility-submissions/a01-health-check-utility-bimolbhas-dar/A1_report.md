# The Report

**Platform:** macOS 26.5 on M3 MacBook Air

---

## Section A

### How to make the script executable and run it

I started by creating a `.sh` file using the correct format (`touch` → `chmod` → write the first line of code with a Shebang inside the file). After finishing the code, I ran it with `./health_check.sh` while the working directory was the parent directory of `health_check.sh`.

---

### What each of the six output sections tells you and why it matters

- **System Info:** Tells general information about the computer such as OS, IP address, and user accounts. This matters because it tells you which machine you are working on, which is useful when running the script across multiple computers.

- **CPU Health:** Shows the load average over the last 1, 5, and 15 minutes, along with the top 5 processes that consume the most CPU. This is important because it monitors the load average — if it is above the number of cores, the computer will become slow and might crash.

- **Memory Health:** Shows the amount of RAM used and remaining, as well as whether Swap is being used. This is important because if RAM runs out, the system falls back to Swap, which is slower.

- **Disk Health:** Shows how much space each disk partition is using. This is important because if the disk is full, the system cannot write files, which can cause apps or the OS to crash.

- **Process Health:** Tracks the number of processes and zombie processes if any exist. Too many zombie processes may indicate bugs in an application or a resource leak.

- **Health Summary:** Shows the number of warnings from the above sections, which is useful as it reminds users to check where there is a warning without reading through every line.

---

### What each warning means in practice — under what real conditions would it fire?

- **CPU load is high:** Alerts when the 1-minute load average is higher than the number of cores. This happens when too many apps are open or running at the same time, or when one app takes 100% CPU. Example: running a heavy video export with many browser tabs open.

- **Memory usage is high:** Appears when RAM usage is above 80%. This happens when too many apps or programs are open at the same time and none are closed. Example: Chrome with many tabs, Adobe Photoshop, and SketchUp all open together on a low-RAM machine.

- **Swap usage is high:** Shows when more than 50% of Swap is being used.

- **Disk space low:** Warns when a disk partition is more than 80% full. This can happen when too many large files sit on the drive without being cleaned up.

- **Zombie process:** Shows when there is at least one zombie process. A zombie process happens when an app crashes or closes but does not properly tell the system it is done. This can happen after a program freezes and is force-quit.

- **Warning found (Section 6):** Shows a warning count when any of the 5 warnings above happened at least once.

---

### One concrete scenario in which you would actually use this script

When my laptop feels slower than usual or takes too long to open apps, or when the fan is running loudly without running any heavy apps.

---

## Section B

| Command / tool | What it does | Key flag(s) | Line # in script | Sample output |
|---|---|---|---|---|
| `echo` | Prints the given string or value of a variable | — | Every line that needs to print | `=== Disk Health ===` |
| `hostname` | Prints the machine's hostname | — | 8 | `Meens-MacBook.local` |
| `sw_vers` | Prints macOS product name and version | `-ProductName` prints OS name; `-ProductVersion` prints version number | 9 | `macOS 26.5` |
| `uname -r` | Prints kernel version | `-r` kernel release version | 10 | `25.5.0` |
| `uname -m` | Prints hardware info | `-m` machine hardware name | 11 | `arm64` |
| `uptime` | Prints how long the computer has been running and load average | — | 12, 45 | `22:42 up 2 days, 22:03, 4 users, load averages: 1.88 1.83 1.81` |
| `\|` | Transports output from the command before it to the command after it | — | 12, 13, 15, 23, 27, 34, 35, 38, 45–48, 56, 65, 71–74, 76–78, 81, 92, 93, 96, 106, 107, 109, 110, 112, 113, 116, 127, 134, 135, 139, 140, 142, 155, 158 | — |
| `cut -d ',' -f 1,2` | Extracts parts of a text line using comma as delimiter, selecting fields 1 and 2 | `-d ','` sets comma as delimiter; `-f 1,2` selects fields 1 and 2 | 12 | `22:42 up 2 days, 22:03` |
| `sed 's/.*up/up/'` | Stream editor replacing matched text | `s/.*up/up/` replaces everything before and including "up" with "up" | 12 | `up 2 days` |
| `who` | Lists users currently logged in to the system | — | 13 | `bimolbhasdarasidh console May 21 00:40` |
| `wc -l` | Counts number of lines | `-l` tells wc to count lines, not words | 13, 35, 155, 158 | `3` |
| `tr -d ' '` | Deletes space characters | `-d` delete | 13, 35 | — |
| `ifconfig` | Shows network interface configuration | — | 15 | `lo0: flags=8049… inet 127.0.0.1…` |
| `grep -E '^[a-z0-9]+:\|inet '` | Filters lines matching a given pattern | `-E` extended regex; `^[a-z0-9]+:` matches interface name lines; `inet` matches IP lines | 15 | — |
| `grep -v` | Filters lines NOT matching a given pattern | `-v` invert match | 15, 34 | — |
| `read -r` | Reads one line from the input stream | `-r` treats `\` as a literal character, not an escape | 21, 38, 136 | — |
| `awk '{print $#}'` | Splits fields using whitespace and prints field # | `#` = field number | 27, 72, 73, 106, 107, 109, 110, 139, 140 | `15G` |
| `grep .` | Removes all blank lines | `.` matches any single character | 34 | — |
| `cut -d: -f1` | Extracts parts of a text line using `:` as delimiter, selecting field 1 | `-d:` sets `:` as delimiter; `-f1` picks field 1 | 34 | `nobody`, `root` |
| `awk -F 'load averages:' '{print $2}'` | Splits the line into 2 parts at `load averages:` and prints part 2 | `-F` sets the field separator | 45 | ` 1.68 1.78 1.77` (has one leading space) |
| `tr -s ' '` | Squeezes repeated spaces into one | `-s` squeeze | 45 | — |
| `sed 's/^ //'` | Deletes one leading space from the front of the line | `s/^ //` replaces the leading space with empty | 45 | `1.85 1.84 1.80` (no leading space) |
| `cut -d ' ' -f1` / `-f2` / `-f3` | Extracts parts of a text line using space as delimiter, selecting field 1, 2, or 3 | `-d ' '` space delimiter; `-f#` field number | 46, 47, 48 | — |
| `sysctl -n hw.logicalcpu` | Finds out how many CPU cores the computer has | `-n` prints value only | 55 | `8` |
| `bc -l` | Calculates advanced math with floating-point support | `-l` loads math library | 56, 112, 116 | — |
| `ps -a -r -c -o pid,%cpu,command` | Shows CPU-consuming processes in a table with 3 columns | `-a` all users; `-r` sort by CPU; `-c` short command name; `-o` custom output format | 65 | `PID %CPU COMMAND` / `22173 5.2 bash` |
| `head -n #` | Shows the first # lines | `-n` number of lines | 65, 127, 134 | — |
| `top -l 1` | Takes a snapshot of the computer's current performance | `-l 1` logging mode, run 1 sample then stop | 71 | `PhysMem: 15G used (1892M wired, 4126M compressor), 269M unused.` |
| `grep "PhysMem"` | Filters lines containing the word "PhysMem" | — | 71 | `PhysMem: 15G used (1892M wired, 4126M compressor), 269M unused.` |
| `sysctl -n hw.memsize` | Shows the amount of physical RAM in bytes | `-n` prints value only | 74 | `17179869184` |
| `sed 's/[^0-9]//g'` | Keeps only digits | Deletes every character that is not a digit across the entire line | 76, 78, 106, 109 | — |
| `sed 's/[0-9]//g'` | Deletes all digits | Removes all numbers across the entire line | 77, 107, 110 | — |
| `bc` | Calculates arithmetic | — | 81, 92, 113 | — |
| `cut -d. -f1` | Extracts the integer part before the decimal point | `-d.` dot as delimiter; `-f1` field 1 | 96 | — |
| `sysctl vm.swapusage` | Checks the status of Swap memory | — | 105 | `vm.swapusage: total = 1024.00M used = 115.00M free = 909.00M (encrypted)` |
| `ps -a -m -c -o pid,%mem,command` | Shows memory-consuming processes in a table with 3 columns | `-a` all users; `-m` sort by memory; `-c` short command name; `-o` custom output format | 127 | `PID %MEM COMMAND` / `22161 0.0 login` |
| `df -h` | Shows disk free space in human-readable format | `-h` human-readable | 134 | `/dev/disk3s1s1 460Gi 12Gi 326Gi 4% /` |
| `sed 's/%//g'` | Removes `%` characters | Replaces `%` with empty across the entire line | 142 | — |
| `ps -A` | Shows every process running on the system from every user | `-A` all processes | 155 | `PID TTY TIME CMD` / `1 ?? 13:48.84 /sbin/launchd` |
| `ps aux` | Shows everything currently running on the computer | `a` all users; `u` user-oriented format; `x` includes processes without a terminal | 158 | `USER PID %CPU %MEM … STAT … COMMAND` |
| `awk '$8 ~ /Z/'` | Filters rows where column 8 contains the letter Z (zombie state) | `$8` = column 8; `~` regex match; `/Z/` zombie flag | 158 | — |

---

## Section C

**If block #1 — checks whether the current line is an interface name line**

```bash
if [[ $line == *":"* ]]; then
    current_name=$(echo "$line" | cut -d: -f1)
fi
```

- Condition: Comparing `$line` against pattern `*":"*`. If true, the line contains `:`, which means it is an interface name line.
- True branch: Stores the interface name in `current_name`.
- False branch: Skip — no else.
- Trigger example: `en0: flags=8863<UP,BROADCAST,SMART,RUNNING,SIMPLEX,MULTICAST> mtu 1500` contains `:` after `en0`.

---

**If block #2 — checks whether the current line contains an IPv4 address**

```bash
if [[ $line == *"inet "* ]]; then
    current_ip=$(echo "$line" | tr -s ' ' | awk '{print $2}')
    echo "$current_name: $current_ip"
fi
```

- Condition: Comparing `$line` against pattern `*"inet "*`. If true, the line contains an IP address.
- True branch: Stores and prints `<interface_name>: <IP_address>`.
- False branch: Skip — no else.
- Trigger example: `inet 192.168.1.42 netmask 0xffffff00` contains `inet`.

---

**If block #3 — checks whether CPU load average exceeds the number of cores**

```bash
if (( $(echo "$one > $cpuCore" | bc -l) )); then
    echo "[WARNING] CPU load is high (load: $one, cores: $cpuCore)"
    warnings_for_sec6=$((warnings_for_sec6 + 1))
else
    echo "CPU load is normal"
fi
```

- Condition: Comparing `$one` (1-minute load average) against `$cpuCore` (number of CPU cores). If true, the load average exceeds the core count.
- True branch: Prints `[WARNING] CPU load is high (load: $one, cores: $cpuCore)` and increments `warnings_for_sec6` by 1.
- False branch: Prints `CPU load is normal`.
- Trigger example: Machine has 8 cores but `$one=9.2` → `9.2 > 8` → true.

---

**If block #4 — checks whether the RAM unit is MB or GB**

```bash
if [[ "$usedUnit" == "M" ]]; then
    usedGB=$(echo "scale=1; $usedNum / 1024" | bc)
else
    usedGB=$usedNum
fi
```

- Condition: Comparing `$usedUnit` against the string `"M"`. If true, the unit is MB and needs converting.
- True branch: Converts MB to GB by dividing by 1024.
- False branch: Assigns `$usedNum` to `usedGB` directly (already in GB).
- Trigger example: When `usedStr=768M` → `usedUnit=M` → true.

---

**If block #5 — checks whether memory usage exceeds 80%**

```bash
if [ "$usageInt" -gt 80 ]; then
    echo "[WARNING] usage is high ($usage%)"
    warnings_for_sec6=$((warnings_for_sec6 + 1))
else
    echo "Memory usage is normal"
fi
```

- Condition: Comparing `$usageInt` against `80`. True means RAM is more than 80% consumed.
- True branch: Prints `[WARNING] usage is high ($usage%)` and increments `warnings_for_sec6` by 1.
- False branch: Prints `Memory usage is normal`.
- Trigger example: `usedGB=13`, `totalNum=16` → `usage=81.2` → `usageInt=81` → `81 > 80` → true.

---

**If block #6 — checks whether swap space is configured**

```bash
if (( $(echo "$swapT > 0" | bc -l) )); then
    percent=$(echo "scale=1; ($swapU / $swapT) * 100" | bc)
    echo "Swap: total = $swapT $Tunit, used = $swapU $Uunit ($percent%)"
    if (( $(echo "$percent > 50" | bc -l) )); then
        echo "[WARNING] Swap usage is high"
        warnings_for_sec6=$((warnings_for_sec6 + 1))
    else
        echo "Swap usage is normal"
    fi
fi
```

- Condition: Comparing `$swapT` (total swap) against `0`. True means the system has swap space available.
- True branch: Calculates swap percent, prints swap stats, then enters block #7.
- False branch: Skips the entire swap section.
- Trigger example: macOS created a swap file → `swapT=2.00` → `2.00 > 0` → true.

---

**If block #7 — checks whether swap usage exceeds 50%** *(nested inside block #6)*

```bash
if (( $(echo "$percent > 50" | bc -l) )); then
    echo "[WARNING] Swap usage is high"
    warnings_for_sec6=$((warnings_for_sec6 + 1))
else
    echo "Swap usage is normal"
fi
```

- Condition: Comparing `$percent` against `50`. True means more than half of swap is in use.
- True branch: Prints `[WARNING] Swap usage is high` and increments `warnings_for_sec6` by 1.
- False branch: Prints `Swap usage is normal`.
- Trigger example: `swapU=1.30`, `swapT=2.00` → `percent=65.0` → `65.0 > 50` → true.

---

**If block #8 — checks whether a disk partition is more than 80% full**

```bash
if [ "$usageNum" -gt 80 ]; then
    echo "[WARNING] Disk space low on $mountPoint ($usage)"
    warnings_for_sec6=$((warnings_for_sec6 + 1))
fi
```

- Condition: Comparing `$usageNum` against `80`. True means the partition is nearly full.
- True branch: Prints `[WARNING] Disk space low on <mountpoint>` and increments `warnings_for_sec6` by 1.
- False branch: Skip — no else.
- Trigger example: `df -h` shows `85%` on `/dev/disk3s1` → `usageNum=85` → `85 > 80` → true.

---

**If block #9 — checks whether any zombie processes exist**

```bash
if [ "$count" -gt 0 ]; then
    if [ "$count" -eq 1 ]; then
        echo "[WARNING] 1 zombie process detected"
        warnings_for_sec6=$((warnings_for_sec6 + 1))
    else
        echo "[WARNING] $count zombie processes detected"
        warnings_for_sec6=$((warnings_for_sec6 + 1))
    fi
else
    echo "No zombie processes"
fi
```

- Condition: Comparing `$count` against `0`. True means at least one zombie exists.
- True branch: Enters block #10 to choose singular or plural wording.
- False branch: Prints `No zombie processes`.
- Trigger example: A process whose parent never called `wait()` → `count=2` → `2 > 0` → true.

---

**If block #10 — checks whether there is exactly one zombie** *(nested inside block #9)*

```bash
if [ "$count" -eq 1 ]; then
    echo "[WARNING] 1 zombie process detected"
    warnings_for_sec6=$((warnings_for_sec6 + 1))
else
    echo "[WARNING] $count zombie processes detected"
    warnings_for_sec6=$((warnings_for_sec6 + 1))
fi
```

- Condition: Comparing `$count` against `1`. True means there is exactly one zombie.
- True branch: Prints `[WARNING] 1 zombie process detected` and increments `warnings_for_sec6` by 1.
- False branch: Prints `[WARNING] $count zombie processes detected` and increments `warnings_for_sec6` by 1.
- Trigger example: `count=1` → true → singular. `count=3` → false → plural.

---

**If block #11 — checks whether any warnings were raised**

```bash
if [ "$warnings_for_sec6" -eq 0 ]; then
    echo "All checks passed."
else
    if [ "$warnings_for_sec6" -eq 1 ]; then
        echo "$warnings_for_sec6 warning found. Review the sections above."
    else
        echo "$warnings_for_sec6 warnings found. Review the sections above."
    fi
fi
```

- Condition: Comparing `$warnings_for_sec6` against `0`. True means every check passed.
- True branch: Prints `All checks passed.`
- False branch: Enters block #12 to choose singular or plural wording.
- Trigger example: No issues detected → `warnings_for_sec6=0` → true.

---

**If block #12 — checks whether there is exactly one warning** *(nested inside block #11)*

```bash
if [ "$warnings_for_sec6" -eq 1 ]; then
    echo "$warnings_for_sec6 warning found. Review the sections above."
else
    echo "$warnings_for_sec6 warnings found. Review the sections above."
fi
```

- Condition: Comparing `$warnings_for_sec6` against `1`. True means exactly one warning was raised.
- True branch: Prints `1 warning found. Review the sections above.`
- False branch: Prints `N warnings found. Review the sections above.`
- Trigger example: High CPU load and a full disk → `warnings_for_sec6=2` → false → plural.

---

## Section D

**1. What I was trying to do**

I was trying to extract a clean list of active IPv4 addresses and their corresponding network interfaces from the `ifconfig` command. My goal was to format them as `<interface>: <ip>` (e.g., `en0: 192.168.1.42`) while ignoring IPv6 addresses and interfaces with no assigned IP.

**2. What went wrong**

My output was wrong in two ways. First, the interface name and IP appeared on the same line but without the colon separator. Second, some interfaces printed with no IP next to them at all, because `ifconfig` puts the interface name and the `inet` line on separate lines — so when my loop read an `inet` line, `current_name` sometimes held a stale or empty value.

Wrong output:
```
en0 192.168.1.42
en1
lo0 192.168.1.42
```

**3. How I investigated it**

I ran the raw command to understand the structure:

```bash
ifconfig | grep -E '^[a-z0-9]+:|inet ' | grep -v 'inet6'
```

This showed me that the data alternates between an interface name line and an indented `inet` line. I then tested the field extraction manually and found that `cut -d ' ' -f 3` was giving me the wrong field because of the leading space on `inet` lines.

**4. What the fix was**

Before:
```bash
current_ip=$(echo "$line" | tr -s ' ' | cut -d ' ' -f 3)
echo "$current_name $current_ip"
```

After:
```bash
current_ip=$(echo "$line" | awk '{print $2}')
echo "$current_name: $current_ip"
```

Two changes: switched from `cut` to `awk '{print $2}'` for IP extraction, and added `:` after `$current_name` in the echo.

**5. What I learned**

`cut` treats every delimiter as a field boundary including leading ones, so a leading space creates an empty `$1` and shifts all field numbers by one. `awk` splits on whitespace and skips leading spaces automatically, making it more reliable when input indentation is not consistent. When parsing multi-line output where one piece of information depends on a previous line, a stateful loop that saves context into a variable between iterations is the right approach — but the variable must be set before it is used in the print statement.
