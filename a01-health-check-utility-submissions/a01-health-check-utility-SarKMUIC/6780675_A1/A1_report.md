


## Section A — How to Use the Script

**How to run it:**  Give permissions using `chmod +x health_check.sh`.  and execute it using  `./health_check.sh`.

**What the sections mean:**

1.  **System Information:**  Tells machine identity (hostname, OS, IP address). Helps verify the machine you're using. 
    
2.  **CPU Health:**  Shows CPU load averages and top CPU-hogging processes. This tells you if the processor is overloaded.
    
3.  **Memory Health:**  Shows RAM and Swap usage. This matters because if RAM fills up, machine is slow.
    
4.  **Disk Health:**  Shows storage capacity across mounted drives. Crucial because if the main drive hits 100%, the OS will crash or refuse to save files.
    
5.  **Process Health:**  Counts total and zombie processes. A rising zombie count indicates a software bug where a parent process isn't properly closing out its child processes.
    
6.  **Health Summary:**  A quick pass/fail rollup of the above checks.
    

**Understanding Warnings:**

-   `[WARNING] CPU load is high`: Fires if the 1-minute load exceeds the number of CPU cores. Happens during heavy load like heavy video rendering.
    
-   `[WARNING] Memory/Swap usage is high`: Fires if RAM exceeds 80% or Swap exceeds 50%. This fires when you have too many Chrome tabs.
    
-   `[WARNING] Disk space low`: Fires if a drive is >80% full. Matters cause no space means you can't download anything.
    
-   `[WARNING] X zombie process(es) detected`: Fires if  `ps`  finds a process in the 'Z' state. Happens when written script crashes mid-execution.
    

**Real-world scenario:** I have too many chrome tabs open which usually isn't a problem but I play memory intensive games and have a bad habit of not closing apps after I use them also like sometimes on Mac when I close an app it still runs in the background so this is a nice way to check what I should kill to make stuff run smoother.

## Section B — Command Reference Table 

| Command / tool | What it does | Key flag(s) you used | Line # | Sample output from your machine |
| :--- | :--- | :--- | :--- | :--- |
| `hostname` | Prints the system's network name | (none) | 10 | `My-MacBook-Pro.local` |
| `sw_vers` | Prints macOS version info | `-productName`, `-productVersion` | 12 | `macOS 14.2.1` |
| `uname` | Prints system hardware info | `-r` (release), `-m` (machine arch) | 14, 16 | `23.2.0` / `arm64` |
| `uptime` | Shows how long system has been running | (none) | 20, 40 | ` 9:36 up 2 days, 1:14` |
| `ifconfig` | Shows network interfaces | (none) | 29 | `en0: 192.168.1.15` |
| `sysctl` | Gets kernel state and hardware info | `-n` (value only), `vm.swapusage` | 45, 68, 86 | `8` (cores) or `17179869184` (RAM) |
| `vm_stat` | Shows Mach virtual memory statistics | (none) | 69 | `Pages free: 123456.` |
| `awk` | Text processing tool for columns | `-v` (assigns variables like ps) | 29, 69, 74 | (awk output varies, e.g. `55.6`) |
| `tr` | Translates or deletes characters | `-d ','` (deletes commas) | 31, 40 | `0.45 0.50 0.55` |
| `ps` | Reports a snapshot of current processes | `aux` (all users, detailed format) | 59, 116 | `USER PID %CPU %MEM ...` |
| `df` | Reports file system disk space usage | `-h` (human-readable) | 105 | `/dev/disk3s1 500Gi 400Gi 80% /` |
| `tail` | Outputs the last part of files | `-n +2` (starts from line 2) | 109 | (Outputs disk info without headers) |

--- 

## Section C — Conditional Logic Walkthrough  

### If block 1 — Check if CPU is overloaded  

```bash 
if [ "$load_1m_whole" -gt "$num_cores" ]; then 
	echo "[WARNING] CPU load is high (load: $load_1m, cores: $num_cores)" 
	warnings=$((warnings + 1)) 
else 
	echo "CPU load is normal" 
fi
```

-   **Condition:**  It compares the 1-minute load average to the total number of CPU cores. True means the load is strictly greater than the number of cores.
    
-   **True branch:**  Prints a warning message and increments the global  `$warnings`  counter by 1.
    
-   **False branch:**  Prints "CPU load is normal".
    
-   **Trigger example:**  If  `$load_1m_whole`  is  `10`  and  `$num_cores`  is  `8`.
    

### If block 2 — Check if RAM usage is too high

Bash

```
if [ "$mem_percent_whole" -gt 80 ]; then
    echo "[WARNING] Memory usage is high (${mem_percent}%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi

```

-   **Condition:**  It compares the whole-number percentage of used RAM to 80. True means the system is using over 80% of its physical memory.
    
-   **True branch:**  Prints a memory warning and adds 1 to the warnings counter.
    
-   **False branch:**  Prints "Memory usage is normal".
    
-   **Trigger example:**  Triggered on my machine when  `$mem_percent_whole`  hit  `85`  while I was running Docker and Android Studio at the same time.
    

### If block 3 — Check if Swap memory exists

Bash

```
if [ "$swap_total" -gt 0 ]; then

```

-   **Condition:**  Checks if the total swap space configured on the system is greater than 0. True means the system actually has a swap partition enabled.
    
-   **True branch:**  Calculates swap usage percentages and enters a nested if-statement to check if that usage is high.
    
-   **False branch:**  Prints "Swap: total = 0 MB..." and "Swap usage is normal".
    
-   **Trigger example:**  `$swap_total`  is  `2048`.
    

### If block 4 — Check if Swap usage is too high (Nested)

Bash

```
    if [ "$swap_percent_whole" -gt 50 ]; then
        echo "[WARNING] Swap usage is high."
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi

```

-   **Condition:**  Compares the whole-number percentage of swap used to 50. True means over half of the slow backup memory is being used.
    
-   **True branch:**  Prints a swap warning and increments the warnings counter.
    
-   **False branch:**  Prints "Swap usage is normal".
    
-   **Trigger example:**  `$swap_percent_whole`  is  `65`. If your system is thrashing (constantly swapping data to the hard drive), this will trigger.
    

### If block 5 — Check Disk Space (Inside loop)

Bash

```
    if [ "$usage_num" -gt 80 ]; then
        echo "[WARNING] Disk space low on $mount_pt ($usage_str)"
        warnings=$((warnings + 1))
    fi

```

-   **Condition:**  Compares a specific mounted drive's usage percentage to 80. True means the drive is more than 80% full.
    
-   **True branch:**  Prints a low-disk warning specific to that mount point and increments the warnings counter.
    
-   **False branch:**  There is no  `else`  block, so it does nothing and moves to the next loop iteration.
    
-   **Trigger example:**  `$usage_num`  is  `92`  for the  `/`  root partition.
    

### If block 6 — Check for Zombie Processes

Bash

```
if [ "$zombie_count" -gt 0 ]; then
    echo "[WARNING] $zombie_count zombie process(es) detected."
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi

```

-   **Condition:**  Checks if the number of lines found with state 'Z' in the  `ps`  command is greater than 0. True means at least one zombie process exists.
    
-   **True branch:**  Prints a warning with the exact count of zombies and increments the warnings counter.
    
-   **False branch:**  Prints "No zombie processes".
    
-   **Trigger example:**  `$zombie_count`  is  `3`.
    

### If block 7 — Evaluate Health Summary

Bash

```
if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi

```

-   **Condition:**  Checks if the global  `$warnings`  counter is exactly equal to 0. True means absolutely no warnings were triggered during the entire script.
    
-   **True branch:**  Prints "All checks passed."
    
-   **False branch:**  Prints the total number of warnings accumulated.
    
-   **Trigger example:**  `$warnings`  equals  `0`  
    

## Section D — Learning Log

**What you were trying to do:**  In Section 4 (Disk Health), I needed to read the output of the  `df -h`  command line-by-line then extract the usage percentage then strip the  `%`  sign and check if it was greater than 80. If it was, I needed to increment my global  `$warnings`  variable.

**What went wrong:**  My original code looked like this:

Bash

```
df -h | tail -n +2 | while read line; do
   # ... [check logic] ...
   warnings=$((warnings + 1))
done

```

The warning message printed to the screen. However, at the very end of the script in Section 6, the summary printed:  `All checks passed.`  It was like  `$warnings`  variable was reset to  `0`  immediately after the loop ended.

**How you investigated it:**  I added  `echo "Warnings inside loop: $warnings"`  inside the loop, and it correctly showed  `1`,  `2`, etc. But right after the  `done`  statement, I added  `echo "Warnings after loop: $warnings"`  and it printed  `0`??? I searched Google for  _"bash variable inside while loop loses value"_  and found a StackOverflow thread on Subshells.

**What the fix was:**  I learned that piping data  into  a while loop (`| while read`) creates a subshell or a separate child instance of bash. The child can read the parent's variables, but any changes it makes to them are destroyed when the loop finishes and the subshell exits. To fix this, I had to stop using pipes for the loop. I saved the output to a temp file first, and fed it into the loop using input redirection (`<`), which runs in the current parent shell:

_Before:_

Bash

```
df -h | tail -n +2 | while read -r line; do

```

_After:_

Bash

```
tail -n +2 /tmp/disk_health.txt > /tmp/disk_health_no_header.txt
while read -r line; do
   # logic here
done < /tmp/disk_health_no_header.txt

```

**What you learned:**  I learned that in Bash, pipes (`|`) don't just pass text they create subshells.  To modify a global variable inside a loop, use (`<`  or  `<<<`) instead of a pipe to keep it after the loop terminates.
