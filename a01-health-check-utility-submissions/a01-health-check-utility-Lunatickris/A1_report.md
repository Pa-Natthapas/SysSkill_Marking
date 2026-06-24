"*Platform: Linux Ubuntu 24.04.4 LTS in VMware on Windows 11 Pro*"

# Section A — How to Use the Script
## 1. How to make the script executable and run it
    
I used chmod u+x health_check.sh to change the script permission to make it executable and I use the command ./health_check.sh to run it

## 2. What each of the six output sections tells you and why it matters

**First section** tells me about my system information such as the Hostname, OS version, Uptime, IP, and etc.. It matters because It allows me to know all about my devices in just one place.

**Second section** is about CPU Health and its specs. It shows how much cores the CPU has and how long it has been up. It is also capable of warning the user if the CPU load is too high.

**Third section** is about RAM or Memory Health. It shows the total amout of ram my PC have and It also shows how much is used up and how much is free. I is capable of warning the user if the memory usage exceeds certain thresholds.

**Forth section** shows the Disk Health and how much space I have on my hard drives. It can also warn the user if the drives are almost full.

**Fifth section** show the total number of currently running processes. it also counts processes in zombie state. And it is capable of warning the user if there is any zombie on the system.

**Six section** is about the summary of the checks. If there is no warning, this section will return passed. But if there are warnings, it will tell the user to go look and recheck the section above.

## 3. What each warning means in practice — under what real conditions would it fire?

1. [WARNING] CPU load is high fires when the 1-minute load average exceeds the total count of procressor. It means that there are more processes than the CPU can handle in a short amout of time.
   
2. [WARNING] Memory usage is high fires when active RAM consumption crosses the 80% threshold. This triggers when running massive applications side-by-side, such as many tabs of Google Chrome.
   
3. [WARNING] Swap usage is high fires when more than 50% of the virtual memory safety net on disk is filled. It indicates that physical RAM is completely exhausted and the machine is running significantly slower
   
4. [WARNING] Disk space low on mountpoint fires when an individual storage volume exceeds 80% capacity. It typically triggers when the disk is close to full.
   
5. [WARNING] X zombie process(es) detected fires if one or more dead processes remain stuck in the process table. This occurs when a parent program crashes

## 4. One concrete scenario in which you would actually use this script 

I would probably use this script when found my system slowdown due to unknown causes. This script would allow me to pin point the exact issues I would have. whether it would be my CPU, my RAM, or Disk. So, I think this is a perfect trouble shoot tool.


--- 


# Section B — Command Reference Table
| Command / tool | What it does | Key flag(s) you used | Line # in script | Sample output from your machine |
|---|---|---|---|---|
| `uname -s` | Prints the OS kernel name | `-s` prints kernel name only | 17 | `Napaphon` |
| `uname -r` | Prints version of the OS kernel | `-r` prints kernel release only | 18 | `6.17.0-22-generic` |
| `uname -m` | Prints machine's CPU hardware architecture | `-s` prints machine architecture | 19 | `x86_64` |
| `uptime -p` | Shows how long system has been running + load averages|`-p` prints in human-readable format|20|`up 2 hours, 11 minutes`|
| `who` |Displays a list of currently logged-in users|None|21|`napaphon-chaichit seat 0    2026-05-23 17:38 (login screen)`|
| `wc -l` |Counts the total lines received from standard input|`-l` line count only|21|`1`|
| `cut` |Extracts sections from each line of a target file|`-d` colon delimiter|12|`root` `daemon` `bin` `sys` `sync`|
| `ifconfig` |view, configure, and manage network interfaces|None|7|`inet 127.0.0.1/8 scope host lo\       valid_lft forever preferred_lft forever`|
| `tr -d` |translate one character to another|`-d` delete|36|`0.24`|
| `free -m` |Displays amount of free and used system memory in megabytes|`-m` displays output in MB values | 45 | `Mem: 15998 12450 3548 120 4200 3128` |
| `df -h` |Reports file system disk space usage statistics|`-h` prints sizes in human-readable formats (e.g., G, M) | 97 | `/dev/sdc 251G 42G 197G 18% /` |
| `ps aux`|Reports a detailed snapshot of all current active processes|`a` all users, `u` user format, `x` processes | 114 | `fast 1024 0.0 0.0 0 0 pts/0 Z 18:01 0:00 [bad_process] <defunct>` |

---

# Section C — Conditional Logic Walkthrough


### **If block #1 — \<checks for 1-min CPU load\>**

```bash
CPUcore=$(nproc)
FirstLoadAvg=$(echo $LoadAverage | tr -d '/' | awk '{print $1 *100}')
CpuThreshold=$(echo $(nproc) | awk '{print $1 * 100}')

if [ "$FirstLoadAvg" -gt "$CpuThreshold" ]; then
        echo "[WARNING] CPU load is too high"
        warnings=$((warnings+1))
else
	echo "CPU load is normal"
fi
```

- **Condition:** If 1-min Load Average is greater than the CPU's core, then it is considered true.
- **True branch:** print out [WARNING] CPU load is too high and add 1 to warnings variable.
- **False branch:** print out CPU load is normal.
- **Trigger example:** 2.1 or more because I only have 2 cores. 
---

### **If block #2 — \<checks for high RAM (Memory) usage\>**

```bash
memory=$(free -m)

totalmem=$(echo "$memory" | grep -E 'Mem' | awk '{print $2}')
usedmem=$(echo "$memory" | grep -E 'Mem' | awk '{print $3}')
usagemem=$(awk  "BEGIN {printf \"%.1f%%\", ($usedmem/$totalmem)*100}")

M_compared_value=$(awk  "BEGIN {printf \"%.0f\", ($usedmem/$totalmem)*1000}")
if [ $M_compared_value -gt 800 ]; then
	echo "[WARNING] Memory usage is high ($usagemem)"
        warnings=$((warnings+1))
else
	echo Memory usage is normal
fi
```

- **Condition:** Compares $M_compared_value against the static threshold number 800 (representing an 80% memory limit). A value of true means that more than 80% of the system's total RAM is currently occupied.
- **True branch:** prints out [WARNING] message to the screen indicating that memory usage is high. It also adds to the warnings counter variable
- **False branch:** prints the status message Memory usage is normal
- **Trigger example:** I allocated 4 GB to my VMware which is 4,096 MB. I need to use 3,280 MB of my RAM which would account to around 80% for the warning massage to trigger.
---

### **If block #3 — \<checks for high Swap space usage\>**

```bash
memory=$(free -m)

totalswap=$(echo "$memory" | grep -E 'Swap' | awk '{print $2}')
usedswap=$(echo "$memory" | grep -E 'Swap' | awk '{print $3}')
usageswap=$(awk  "BEGIN {printf \"%.1f%%\", ($usedswap/$totalswap)*100}")
echo "Swap:	total = $totalswap MB, used = $usedswap MB ($usageswap)"

S_compared_value=$(awk  "BEGIN {printf \"%.0f\", ($usedswap/$totalswap)*1000}")
if [ $S_compared_value -gt 500 ]; then
        echo "[WARNING] Swap usage is high ($usageswap)"
        warnings=$((warnings+1))
else
        echo Swap usage is normal
fi
```

- **Condition:** $S_compared_value (the swap usage percentage multiplied by 10 to form an integer) against 500 (representing a 50% threshold). True means more than half of the system's disk swap space is currently full.
- **True branch:** Prints a [WARNING] status showing the exact usage percentage ($usageswap) and adds 1 to the warnings counter.
- **False branch:** Prints Swap usage is normal.
- **Trigger example:** If total swap is 2048 MB and 1228 MB is used, $S_compared_value becomes 600. Since 600 is greater than 500, the condition is true.
---

### **If block #4 — \<checks for low Disk space\>**

```bash
while IFS= read -r line; do
    currentSpace=$(echo $line | awk '{print $5}' | tr -d '%')
    currentLocation=$(echo $line | awk '{print $6}')
    if [ $currentSpace -gt 80 ]; then
        echo "[WARNING] Disk space low on $currentLocation ("$currentSpace"%)"
        warnings=$((warnings+1))
    fi
done <<< $DiskNoHeader
```

- **Condition:** Compares $currentSpace (the disk usage percentage of the current drive row, with the % stripped) against 80. True means that specific storage volume is more than 80% full.
- **True branch:** Prints a [WARNING] line showing the low-space mount point directory ($currentLocation) alongside its current full capacity percentage, and adds 1 to the warnings counter.
- **False branch:** None
- **Trigger example:** If your root partition / is filling up and reaches 85% capacity, $currentSpace evaluates to 85. Since 85 is greater than 80, the condition is true.
---

### **If block #5 — \<checks for Zombie processes\>**

```bash
zombie=$(ps aux | awk '$8 ~ /Z/' | grep -c '')
if [ $zombie -gt 0 ]; then
	echo "[WARNING] $zombie zombie process(es) detected"
        warnings=$((warnings+1))
else
	echo No zombie processes
fi
```

- **Condition:** Compares $currentSpace (the disk usage percentage of the current drive row, with the % stripped) against 80. True means that specific storage volume is more than 80% full.
- **True branch:** Prints a [WARNING] status showing exactly how many zombie processes were found and increments the warnings counter by 1.
- **False branch:** Prints No zombie processes.
- **Trigger example:** If a background application drops out and leaves behind 2 orphaned lines in the process list, $zombie evaluates to 2. Since 2 is greater than 0, the condition is true.
---

### **If block #6 — \<checks the global Warning Summary\>**

```bash
if [ $warnings -gt 0 ]; then
	echo "$warnings warning(s) found. Review the sections above."
else
	echo "All checks passed"
fi
```

- **Condition:** $warnings (total accumulated alerts) against 0. True means at least one system health metric exceeded its safe threshold.
- **True branch:** Prints the total count of warnings found and tells the user to check the output above.
- **False branch:** Prints All checks passed
- **Trigger example:** If a disk is full and 1 zombie is found, $warnings becomes 2. Since 2 is greater than 0, the condition is true.
---

 # Section D — Learning Log

 ### 1. What you were trying to do
 
I wanted to check if the system's memory usage exceeded a high threshold (`80%`) and trigger a warning message if it did. To do this, I needed to calculate the ratio of used memory to total memory and compare that resulting percentage against my threshold. My initial plan was to strip the % out my calculation (`87.3% -> 87.3`)

### 2. What went wrong 

Because memory statistics often result in fractions, my initial math generated a `floating points`. When I tried to pass a decimal value directly into a standard Bash comparison flag like `-gt`, the script crashed with a syntax error: `integer expression expected`.

### 3. How you investigated it 

I did a quick Google search of the error message (`integer expression expected`) and I realized that Bash could not compute `floating points`.

### 4. What the fix was

Instead of trying to force Bash to understand decimals, I used `awk` to handle the division, multiply the result by `1000`, and format it as a rounded whole number (`%.0f`). This effectively turned an unmanageable percentage (like `82.5%`) into a clean integer scale (like `825`), which Bash can easily compare against `800`.

### **Before**

```bash
usagemem=$(awk  "BEGIN {printf \"%.1f%%\", ($usedmem/$totalmem)*100}")
NoPercent=$(echo "$usagemem" | tr -d '%') 

if [ "$NoPercent" -gt 80 ]; then
	echo "[WARNING] Memory usage is high ($usagemem)"
        warnings=$((warnings+1))
fi
```

### **After**

```bash
M_compared_value=$(awk  "BEGIN {printf \"%.0f\", ($usedmem/$totalmem)*1000}")

if [ $M_compared_value -gt 800 ]; then
	echo "[WARNING] Memory usage is high ($usagemem)"
        warnings=$((warnings+1))
fi
```

### 5. What you learned

I learned that you have to be very careful with math in Linux shell scripts. Since `Bash` strictly expects `integers` for its conditional operators (`-gt, -lt, -eq`), you either have to offload the entire comparison to an external tool like `awk`.
