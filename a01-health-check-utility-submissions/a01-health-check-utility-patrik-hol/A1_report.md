## Section A — How to Use the Script
To make it executable:\
`chmod +x health_check.sh`\
and to run:\
`./health_check.sh`\
\\

### What each section reports

Each section provides a specific piece of system information, with the goal of monitoring and alerting on potential issues.

- **Section 1 — System Information:** Hostname, OS name and version, kernel version, CPU architecture, uptime, logged-in users, IP addresses, and user accounts.
- **Section 2 — CPU Health:** Load averages (1m / 5m / 15m), the number of CPU cores, and the top 5 CPU-consuming processes.
- **Section 3 — Memory Health:** Total / used / free RAM, memory usage percentage, swap usage, and the top 5 memory-consuming processes.
- **Section 4 — Disk Health:** Per-filesystem disk usage and available space.
- **Section 5 — Process Health:** Total running process count and zombie process count.
- **Section 6 — Health Summary:** A final tally of any warnings raised during the previous five sections.

### What each warning means in practice

In practice, a warning fires when the system is running low on memory or disk space, when CPU load exceeds the available
cores, or when zombie processes accumulate. Real conditions could include transferring large files, running
resource-intensive applications, or leaving long-running training jobs unattended.

### A realistic scenario

I often run heavy XGBoost model training on stochastic data and need to monitor RAM and swap during
training because XGBoost can balloon memory usage quickly. I have safety fallbacks such as `earlyoom` to ensure my machine does not crash due to low memory. When I run this script, I can see if the system is running low on memory or disk space and take appropriate action to prevent a crash. Some warnings are nice to have but not critical — swap usage exceeding the threshold, for example, doesn't necessarily impact performance, but it's still useful to monitor as a signal of bottlenecks in model training and data pipelines. I have OOMed many times during long training run because I didn't notice memory climbing over time.

## Section B — Command Reference Table
| Command / tool | What it does | Key flag(s) you used | Line # in script | Sample output from your machine |
|---|---|---|---|---|
| `hostname` | Prints the name of the host machine | | 4 | `omarchy` |
| `uname -s` | Prints the name of the operating system | `-s` prints the kernel name | 5 | `Linux` |
| `grep PRETTY_NAME /etc/os-release` | Prints the pretty name of the operating system | | 5 | `PRETTY_NAME="Arch Linux"` |
| `cut -d= -f2` | Prints the value | `-d=` sets the cutoff to `=` and `-f2` selects the second field | 5 | `"Arch Linux"` |
| `tr -d '"'` | Removes double quotes from the output | `-d` specifies the character to remove | 5 | `Arch Linux` |
| `uname -r` | Prints the kernel version | `-r` prints the kernel version | 6 | `6.19.13-arch1-1` |
| `uname -m` | Prints the CPU architecture | `-m` prints the CPU architecture | 7 | `x86_64` |
| `uptime -p` | Prints the uptime in human-readable format | `-p` prints the uptime | 8 | `up 1 week, 2 days, 20 hours, 22 minutes` |
| `who` | Prints the users currently logged in | | 9 | `poot  :0  2025-05-15 09:42 (:0)` |
| `wc -l` | Prints the number of lines in the output | `-l` lists the number of lines | 9 | `1` |
| `ip -o -4 addr` | Prints the IPv4 address of the interfaces on the machine | `-o` one-line output `-4` selects the IPv4 address | 12 | `1: lo inet 127.0.0.1/8 scope host lo\` ... |
| `awk '{print $2 ": " $4}'` | Prints the second field (name) of the output followed by a colon and the fourth field (IP) |  | 12 | `lo: 127.0.0.1` `enp129s0: 192.168.1.45` ... |
| `cut -d/ -f1` | Removes the value after `/` | `-d/` sets the cutoff to `/`, `-f1` selects the first part (the IP) | 12 | `lo` `enp129s0` ... |
| `cut -d: -f1 /etc/passwd` | Prints the first field (username) of each user account | `-d:` sets the cutoff to `:`, `-f1` chooses the first field | 15 | `root` |
| `uptime` | Prints the system uptime | | 19 | `15:31:37 up 9 days, 20:49,  1 user,  load average: 2.94, 2.79, 2.52` |
| `awk -F'load average[s]*: ' '{print $2}'` | Prints the load average | `-F'load average[s]*: '` sets the separator to `load average[s]*: `, `{print $2}` selects the second field (the load average values) | 19 | `2.94, 2.79, 2.52` |
| `nproc` | Prints the number of CPU cores | | 22 | `24` |
| `awk '{print int($1 * 100)}'` | Converts the value to an integer | `int($1 * 100)` converts it to an integer (preserving decimals by multiplying by 100 and truncating) | 24 | `294` `279` `252` |
| `ps -eo pid,pcpu,comm --sort=-pcpu` | Prints the top CPU-consuming processes | `-eo pid,pcpu,comm` lists the PID, CPU usage, and command, `--sort=-pcpu` sorts by CPU usage in descending order | 33 | PID %CPU COMMAND ...|
| `free -h` | Prints the memory usage | `-h` formats the output to be human-readable | 37 | (output too big) |
| `awk '/^Mem:/ {print $2}'` | Prints the total memory of a row | `/^Mem:/` matches lines starting with `Mem:`, `{print $2}` selects the second field (the total memory) | 37 | `62Gi` |
| `awk "BEGIN {printf \"%.1f\",  $used_ram/$total_ram*100}"` | Prints the percentage of used memory | `BEGIN` doesn't require a row to be passed in, so it can be used to calculate the percentage of used memory without a loop, `printf` formats the output to one decimal place| 46 | `62.9` |
| `free -m` | Prints the memory usage in MB | `-m` formats the output to be in MB | 55 | `62914` |
| `awk -v u="$swap_used" -v t="$swap_total" 'BEGIN {printf "%.1f", u/t*100}'` | Computes the percentage of used swap with one decimal | `-v u="$swap_used"` sets the `u` variable to the swap used value, `-v t="$swap_total"` sets the `t` variable to the swap total value, `BEGIN {printf "%.1f", u/t*100}` calculates the percentage of used swap and formats the output to one decimal place | 60 | `44.5` |
| `ps -eo pid,pmem,comm --sort=-pmem` | Prints the top Mem-consuming processes | `-eo pid,pmem,comm` lists the PID, memory usage, and command, `--sort=-pmem` sorts by memory usage in descending order | 73 | PID %MEM COMMAND ...|
| `df -h` | Prints the disk usage in human-readable format | `-h` formats the output to be human-readable | 77 | `Filesystem Size Used Avail Use% Mounted on` ... |
| `tail -n +2` | Skips the first line of the output | `-n +2` prints all lines starting from the second | 88 | `dev 31G 0  31G  0%  /dev` ... |
| `ps aux` | Prints all running processes |  | 94 | `USER PID %CPU  %MEM  VSZ RSS TTY STAT START  TIME  COMMAND` |
| `awk '$8 ~ /Z/'` | Prints all processes with the `Z` status | `$8 ~ /Z/` matches the `Z` status in the 8th column, with `~` being the pattern matching operator | 94 | `poot  2041  0.0 0.0  0 0 ? Z  May14 0:00  [uwsm-app] <defunct>` |

## Section C - Conditional Logic Walkthrough

### If block 1 - CPU load warning
```bash
if [ "$load_1m" -gt "$cores_int" ]; then
    echo "[WARNING] CPU load is high ..."
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi
```
Condition: Compares `$load_1m` (the 1-minute load average) to `$cores_int` (the number of CPU cores). The condition is true when the load is higher than the number of cores, indicating a potential issue. This is because a load average value of 1.0 on a 1-core machine means the CPU is exactly at capacity.\
True branch: prints "[WARNING] CPU load is high ..." and increments `$warnings`\
False branch: prints "CPU load is normal"\
Trigger example: `load_1m=2.0` and `cores_int=1`

### If block 2 - Memory usage warning
```bash
if [ "$mem_pct" -gt 800 ]; then
    echo "[WARNING] Memory usage is high ($memory_usage%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi
```
Condition: Compares `$mem_pct` (the memory usage percentage) to 800 (80%). The condition is true when memory usage exceeds 80%, indicating a potential issue. We use 800 since the `$mem_pct` value is multiplied by 10 (e.g. 85.5 becomes 855) to preserve decimal places.\
True branch: prints "[WARNING] Memory usage is high ($memory_usage%)" and increments `$warnings`\
False branch: prints "Memory usage is normal"\
Trigger example: `mem_pct=850` (85% memory usage)

### If block 3A - Swap usage warning
```bash
if [ "$swap_total" -eq 0 ]; then
    echo "No swap in use"
else
    swap_percent=$(awk -v u="$swap_used" -v t="$swap_total" 'BEGIN {printf "%.1f", u/t*100}')
    echo "Swap: total = $swap_total MB, used = $swap_used MB ($swap_percent%)"

    swap_int=$(echo "$swap_percent" | awk '{print int($1 * 10)}')
    if [ "$swap_int" -gt 500 ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
fi
```
Condition: Compares `$swap_int` (the swap usage percentage multiplied by 10) to 0. The condition is true when swap usage is 0%, indicating no swap in use.\
True branch: prints "No swap in use"\
False branch: calculates `$swap_percent` (the swap usage percentage) and prints "Swap: total = $swap_total MB, used = $swap_used MB ($swap_percent%)", begins another conditional (Block 3B)
Trigger example: `swap_int=0` (0% swap usage)

### If block 3B - Swap usage warning (continued)
```bash
if [ "$swap_int" -gt 500 ]; then
    echo "[WARNING] Swap usage is high"
    warnings=$((warnings + 1))
else
    echo "Swap usage is normal"
fi
```
Condition: Compares `$swap_int` (the swap usage percentage multiplied by 10) to 500. The condition is true when swap usage is greater than 50%, indicating high swap usage.\
True branch: prints "[WARNING] Swap usage is high" and increments `$warnings`, the running total warnings count\
False branch: prints "Swap usage is normal"\
Trigger example: `swap_int=600` (60% swap usage)

### If block 4 - Disk space warning
```bash
if [ "$used_percent_int" -gt 80 ]; then
    echo "[WARNING] Disk space low on $mount ($used_percent)"
    warnings=$((warnings + 1))
fi
```
Condition: Compares `$used_percent_int` (the disk usage of a mount multiplied by 10) to 80. The condition is true when disk usage is greater than 80%, indicating low disk space.\
True branch: prints "[WARNING] Disk space low on $mount ($used_percent)" and increments `$warnings`, the running total warnings count\
False branch: prints "Disk space is normal"\
Trigger example: `used_percent_int=900` (90% disk usage)

### If block 5 - Zombie process warning
```bash
if [ "$zombies_count" -gt 0 ]; then
    echo "[WARNING] $zombies_count zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
```
Condition: Compares `$zombies_count` (the number of zombie processes) to 0. The condition is true when there are zombie processes.\
True branch: prints "[WARNING] $zombies_count zombie process(es) detected" and increments `$warnings`, the running total warnings count\
False branch: prints "No zombie processes"\
Trigger example: `zombies_count=5` (5 zombie processes)

### If block 7 - final summary
```bash
if [ "$warnings" -gt 0 ]; then
    echo "$warnings warning(s) found. Review the sections above."
else
    echo "All checks passed."
fi
```
Condition: Compares `$warnings` (an counter incremented throughout the script) to 0 using -gt (greater-than). The condition is true when at least one `[WARNING]` line was printed somewhere.\
True branch: prints the number of warnings and a review message\
False branch: prints "All checks passed."\
Trigger example: `warnings=3`

## Section D - Learning Log
In Section 2, on the 1 minute average load conditional check. The load value from `uptime` looked like `2.91`. My first attempt stuffed the conditional inline inside an `echo`, and bash gave me `./health_check.sh: line 21: [: 2.05,: integer expected`. I removed the trailing comma with `tr -d ','`, re-ran, and still got `./health_check.sh: line 23: [: 2.91: integer expected`
 
So I tested `[ 2.0 -gt 1 ]` at the prompt and tried `$((2.0 > 1))`; both failed. Bash's `[ ]` and `$(( ))` are integer-only.
 
Before:
 
```bash
load_1m=$(echo "$LOAD_LINE" | awk '{print $1}' | tr -d ',')
if [ "$load_1m" -gt "$CORES" ]; then    # 2.91 is a float, errors here
```
 
After:
 
```bash
load_1m=$(echo "$LOAD_LINE" | awk '{print $1}' | tr -d ',')
load_int=$(echo "$load_1m" | awk '{print int($1 * 100)}')
cores_int=$((CORES * 100))
if [ "$load_int" -gt "$cores_int" ]; then
```
 
The solution was to multiply both sides by 100 in `awk` (which handles floats), then `int()` to an integer so the comparison stays equivalent. I reused this pattern for the memory and swap percentages.
The main takeaway is that bash is a glue language: its main job is to connect other tools together since bash can't really do much itself. So when it can't do something natively, the right move is to use a tool like `awk` for floats here, but the same idea applies to `grep -E` for regex. Coming from Python where `2.91 > 24` just works, I assumed comparisons were comparisons, but in bash they go through `test`/`[`, which has its own type rules. So the assignment's "Integer comparison" hint made a lot more sense after the error.
