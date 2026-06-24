*"Platform: macOS Tahow 26.2 on M2 MacBook Air"*

### Section A — How to Use the Script (≥ 200 words)

1. How to make the script executable and run it
    - First, check the file's access permissions to see if it's executable using the command `ls -l [filename]`. The result will look like `-rw-r--r--@ 1 user staff 4175 May 23 20:32 [filename]`.

    - Next, look at `-rw-r--r--@`. If the file is executable by anyone, you should see `x`.

    - If there's no `x`, you need to add execute permission by using `chmod +x [filename]`. This means the file is executable by everyone.
  
    - After that, check it again, you see `-rwxr-xr-x@ 1 user staff 4175 May 23 20:32 [filename]`.
    - You can run the script with `./[filename]` or `bash [filename]`
    - 
2. What each of the six output sections tells you and why it matters
    - The first section `System Information`. It shows the hostname, macOS version, kernel version, CPU architecture, uptime, logged-in users, IP addresses, and user accounts. This matters because it confirms which machine the script is checking and gives basic details about the system.

    - The second section is `CPU Health`. It shows the load average for 1 minute, 5 minutes, and 15 minutes, the number of CPU cores, and the top 5 processes using the most CPU. This matters because high CPU usage can make the computer slow, laggy, or in the worst-case scenario, hardware failure may occur.

    - The third section is `Memory Health`. It shows total memory, used memory, free memory, memory usage percentage, swap usage, and the top five processes using the most memory. This matters because if memory is too full, macOS may start using swap, which can slow down the computer.

    - The fourth section is `Disk Health`. It shows disk space usage for mounted filesystems. This matters because if the disk is almost full, the computer may have problems saving files, installing programs, or updating macOS.

    - The fifth section is `Process Health`. It shows the total number of running processes and checks for zombie processes. This matters because zombie processes may indicate that some programs did not close properly.

    - The sixth section is `Health Summary`. It counts all warnings and gives a final result. This matters because it quickly tells the user whether the system is healthy or whether some parts need attention.
3. What each warning means in practice — under what real conditions would it fire?
    - The `CPU warning` appears when the 1-minute load average is higher than the number of CPU cores. This means the CPU is under heavy pressure. This could happen when running many heavy programs at the same time, such as IntelliJ, Chrome, Discord, and a local server, or when compiling code.

    - The `memory warning` appears when memory usage is above 80%. This means most of the RAM is being used. In real use, this could happen when many browser tabs are open, a large IDE is running, or several apps are open at the same time.

    - The `swap warning` appears when more than 50% of swap is being used. Swap is disk space used like extra memory. This warning means the system may not have enough RAM available, so macOS is using the disk to help. This can make the computer slower.

    - The `disk warning` appears when a disk partition is more than 80% full. It means you should delete unnecessary files, or clean up storage. If you ignore it, downloads, updates, or etc. may fail.

    - The `zombie process` warning appears when the script finds zombie processes. A zombie process is a process that has already finished but has not been cleaned up properly by its parent process. This may happen because of a buggy program or a program that crashed.

4. One concrete scenario in which you would actually use this script (not a hypothetical — describe a realistic situation from your life as a student or developer)
  
    &emsp;I would use this script when I open many apps. For example, when I work on my assignments, I often use IntelliJ IDEA for my Kotlin assignment, VS Code and iTerm2 for my SySkill assignment, Discord, and many Chrome tabs for research.

## Section B — Command Reference Table

For every distinct command or built-in used in the script, I filled in one row.

| Command / tool | What it does | Key flag(s) used | Line # in script | Sample output from my machine |
|---|---|---|---|---|
| `#!/bin/bash` | Tells the system to run this script using Bash | None | 1 | Runs the file as a Bash script |
| `hostname` | Prints the computer hostname | None | 4 | `SIRAPATs-MacBook-Air.local` |
| `sw_vers -productName` | Prints the macOS product name | `-productName` prints only the OS name | 5 | `macOS` |
| `sw_vers -productVersion` | Prints the macOS version | `-productVersion` prints only the version number | 6 | `26.2` |
| `uname -r` | Prints the kernel version | `-r` prints kernel release | 7 | `25.2.0` |
| `uname -m` | Prints the CPU architecture | `-m` prints machine hardware name | 8 | `arm64` |
| `uptime` | Shows how long the system has been running and load averages | None | 9-12 | `up 34 days, 21:45` |
| `cut -d',' -f1,2` | Cuts text using comma as the separator and keeps fields 1 and 2 | `-d','` sets delimiter, `-f1,2` selects fields | 9 | `34 days, 21:45` |
| `cut -d' ' -f4-` | Cuts text using spaces and keeps field 4 to the end | `-d' '` sets delimiter, `-f4-` selects from field 4 onward | 9 | `34 days, 21:45` |
| `awk '{print $(NF-2)}'` | Prints the 1-minute load average from the end of the `uptime` output | `NF` means number of fields | 10 | `1.80` |
| `awk '{print $(NF-1)}'` | Prints the 5-minute load average | `NF` means number of fields | 11 | `2.37` |
| `awk '{print $(NF)}'` | Prints the 15-minute load average | `NF` means number of fields | 12 | `2.48` |
| `who` | Shows users currently logged in | None | 13 | `2 users` |
| `wc -l` | Counts the number of lines | `-l` counts lines | 13, 60, 61 | `2`, `607`, or `0` |
| `tr -d ' '` | Deletes spaces from output | `-d` deletes characters | 13, 60, 61 | `2` |
| `ifconfig` | Displays network interface information | None | 14 | `lo0: 127.0.0.1`, `en0: 172.20.10.5` |
| `awk` for IP addresses | Extracts interface names and IPv4 addresses from `ifconfig` | Pattern matching with `/inet /` | 14-17 | `en0: 172.20.10.5` |
| `cut -d: -f1 /etc/passwd` | Extracts usernames from `/etc/passwd` | `-d:` uses colon as delimiter, `-f1` selects username field | 18-19 | `nobody`, `root`, `daemon` |
| `grep -vE '^#|^$'` | Removes comment lines and empty lines | `-v` inverts match, `-E` uses extended regex | 18 | User account list |
| `grep -cvE '^#|^$'` | Counts non-comment and non-empty lines | `-c` counts matches, `-v` excludes matches, `-E` uses extended regex | 19 | `132` |
| `sed 's/,/, /g; s/, $//'` | Formats the user account list by adding spaces and removing the final comma | `s` substitutes text, `g` applies globally | 18 | `nobody, root, daemon, ...` |
| `sysctl -n hw.logicalcpu` | Prints the number of logical CPU cores | `-n` prints only the value | 20 | `8` |
| `ps aux -r` | Lists processes sorted by CPU usage | `aux` shows all processes, `-r` sorts by CPU | 21 | `WindowServer`, `iTerm2`, `-zsh` |
| `sed -E` | Cleans long command paths from process names | `-E` enables extended regex | 21, 56 | `WindowServer` |
| `head -5` | Keeps only the first 5 lines | `-5` shows first five lines | 21, 56 | Top 5 processes |
| `sysctl -n vm.pagesize` | Prints memory page size | `-n` prints only the value | 23 | `16384` |
| `sysctl -n hw.memsize` | Prints total physical memory in bytes | `-n` prints only the value | 24 | `17179869184` |
| `vm_stat` | Shows virtual memory statistics | None | 27-28 | Used to calculate `5678 MB` used memory |
| `awk -v used="$USED_MB"` | Calculates memory usage percentage with one decimal place | `-v` passes shell variables into awk | 34-35 | `34.7` |
| `sysctl -n vm.swapusage` | Prints swap memory information | `-n` prints only the value | 38 | `total = 3072.00M used = 1758.19M` |
| `sysctl vm.swapusage` | Prints swap memory information with the variable name | None | 39 | `total = 3072.00M used = 1758.19M` |
| `ps aux -m` | Lists processes sorted by memory usage | `aux` shows all processes, `-m` sorts by memory | 56 | `IntelliJ`, `Discord`, `Google` |
| `df -h` | Shows disk usage in human-readable format | `-h` shows sizes like Gi and Mi | 58 | `/System/Volumes/Data 228Gi 200Gi 4.8Gi 98%` |
| `grep -E '^/dev/disk|Filesystem'` | Keeps only disk lines and the header | `-E` uses extended regex | 58 | `/dev/disk3s5 ... 98%` |
| `echo` | Prints text or variable values to the terminal | None | 63-154 | `=== System Information ===` |
| `if [ condition ]; then` | Checks a condition and runs code depending on the result | `-gt` checks greater than | 80, 101, 109, 130, 142 | `[WARNING] Swap usage is high` |
| `while read -r line` | Reads disk output line by line | `-r` prevents backslash escaping | 126 | Reads each disk row |
| `tail -n +2` | Skips the first line of output | `-n +2` starts from line 2 | 135 | Skips `Filesystem Size Used...` |

## Section C — Conditional Logic Walkthrough

For every `if` block in my script, I explain what the condition checks, what happens when it is true or false, and an example that would trigger it.

---

### If block #1 — Check whether swap total is greater than 0

```bash
if (tot_num > 0) {
    pct=(usd_num / tot_num) * 100;
    printf "total = %s  used = %s (%.1f%%)\n", tot_str, usd_str, pct
} else {
    printf "total = %s  used = %s (0.0%%)\n", tot_str, usd_str
}
```

- **Condition:** This checks whether the total swap size is greater than `0`. If total swap is greater than `0`, it means the system has swap memory available.
- **True branch:** The script calculates the percentage of swap used and prints total swap, used swap, and the percentage.
- **False branch:** The script prints the swap information with `0.0%` usage because there is no swap space available.
- **Trigger example:** If `tot_num = 3072.00`, the condition is true because the total swap is greater than `0`. In my output, the swap total was `3072.00M`, so this block calculated the swap usage percentage.

---

### If block #2 — Check whether CPU load is high

```bash
if [ "$_1min" \> "$cpuCore" ]; then
    ((count=count+1))
    echo "[WARNING] CPU load is high (load: $_1min, cores: $cpuCore)"
else
    echo "CPU load is normal"
fi
```

- **Condition:** This checks whether the 1-minute load average is higher than the number of CPU cores. The script compares `$_1min` with `$cpuCore`.
- **True branch:** The script adds `1` to the warning count and prints a CPU warning message.
- **False branch:** The script prints `CPU load is normal`.
- **Trigger example:** If the Mac has `8` CPU cores and the 1-minute load average is `9.50`, the condition would be true because the CPU load is higher than the number of cores. In my output, the load was `1.80` and the CPU cores were `8`, so the CPU load was normal.

---

### If block #3 — Check whether memory usage is high

```bash
if [ "$USAGE" -gt 80 ]; then
    ((count=count+1))
    echo "[WARNING] Memory usage is high ($USAGE_PERCENT%)"
else
    echo "Memory usage is normal"
fi
```

- **Condition:** This checks whether memory usage is greater than `80%`. The script compares `$USAGE` with `80`.
- **True branch:** The script adds `1` to the warning count and prints a memory warning message.
- **False branch:** The script prints `Memory usage is normal`.
- **Trigger example:** If memory usage is `85%`, the condition would be true because it is greater than `80%`. In my output, memory usage was `34.7%`, so the script printed that memory usage was normal.

---

### If block #4 — Check whether swap usage is high

```bash
if [ "$SWAP_USED_PERCENT" -gt 50 ]; then
    ((count=count+1))
    echo "[WARNING] Swap usage is high"
else
    echo "Swap usage is normal"
fi
```

- **Condition:** This checks whether swap usage is greater than `50%`. The script compares `$SWAP_USED_PERCENT` with `50`.
- **True branch:** The script adds `1` to the warning count and prints `[WARNING] Swap usage is high`.
- **False branch:** The script prints `Swap usage is normal`.
- **Trigger example:** If swap usage is `57%`, the condition is true because it is greater than `50%`. In my output, swap usage was `57.2%`, so this warning appeared.

---

### If block #5 — Check whether disk space is low

```bash
if [ "$capacity" -gt 80 ]; then
    ((count=count+1))
    echo "[WARNING] Disk space low on $mountpoint ($capacity)"
fi
```

- **Condition:** This checks whether the disk capacity used is greater than `80%`. The script compares `$capacity` with `80`.
- **True branch:** The script adds `1` to the warning count and prints a disk warning message showing the mount point and capacity.
- **False branch:** There is no `else` branch. If the disk usage is not greater than `80%`, the script does nothing for that disk line.
- **Trigger example:** If a disk partition has `98%` capacity used, the condition is true because `98` is greater than `80`. In my output, `/System/Volumes/Data` was `98%`, so the script printed a disk space warning.

---

### If block #6 — Check whether zombie processes exist

```bash
if [ "$totalZombie" -gt 0 ]; then
    ((count=count+$(totalZombie)))
    echo "[WARNING] $totalZombie zombie process(es) detected"
else
    echo "No zombie processes"
fi
```

- **Condition:** This checks whether the number of zombie processes is greater than `0`. The script compares `$totalZombie` with `0`.
- **True branch:** The script adds the number of zombie processes to the warning count and prints a warning message.
- **False branch:** The script prints `No zombie processes`.
- **Trigger example:** If `totalZombie = 2`, the condition would be true because there are zombie processes. In my output, there were `0` zombie processes, so the script printed `No zombie processes`.

---

### If block #7 — Check final health summary

```bash
if [ $count -eq 0 ]; then
    echo "All checks passed."
elif [ $count -gt 0 ]; then
    echo "$count warning(s) found. Review the sections above."
fi
```

- **Condition:** This checks the final value of `$count`, which stores the number of warnings found by the script.
- **True branch:** If `$count` equals `0`, the script prints `All checks passed.`
- **False branch / elif branch:** If `$count` is greater than `0`, the script prints how many warnings were found.
- **Trigger example:** If `count = 0`, the script prints `All checks passed.` If `count = 2`, the script prints `2 warning(s) found. Review the sections above.` In my output, the script found `2` warnings, so it printed the second message.
  
### Section D — Learning Log

One real problem I ran into while writing this script was extracting only the load average numbers from the `uptime` command.

#### 1. What I was trying to do

I was trying to print the CPU load average in this format:

`
Load average (1m / 5m / 15m): 1.80 / 2.37 / 2.48
`

#### 2. What went wrong

At first, I did not know how to get only the three numbers at the end of the uptime output. The output looked like this:

`12:10  up 34 days, 11:04, 1 users, load averages: 1.93 2.07 2.40`

#### 3.How you investigated it

I tried to do it by myself first, but for a while I still get the same thing, then I tried to do some researches, at first I tried `man uptime` but nothing helpful, after that I did `man awk` but it is too many characters on the screen, I moved to Chrome to get some quick review, and eventually I get what I want

#### 4.What the fix was

Before, I only had the full uptime output `uptime`

After fixing it, I used

`_1min=$(uptime | awk '{print $(NF-2)}')`
`_5min=$(uptime | awk '{print $(NF-1)}')`
`_15min=$(uptime | awk '{print $(NF)}')`

Then I printed them like this

`echo "Load average (1m / 5m / 15m): $_1min / $_5min / $_15min"`

#### 5. What I learned

I learned that awk is useful when I want to extract specific parts of command output. Instead of manually cutting the line by commas or spaces, I can use field positions. I also learned that using NF is helpful