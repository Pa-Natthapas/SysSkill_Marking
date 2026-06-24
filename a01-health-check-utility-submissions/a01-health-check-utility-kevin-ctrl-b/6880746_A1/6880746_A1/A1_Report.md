# Script Documentation

## Section A — 
    The script was created first through the use of the touch command, then running chmod u+x in order to make the bash script executable for the owner. The project was originally built on vim and then later moved on to Visual Studio Code for efficiency. The script is partitioned into 7 sections, 6 sections filling the assignment requirements and a bonus section, covering system information, CPU health, memory health, disk space health, zombie process detection, total active TCP connection checker, and a summary of any warnings present from the 5 previous sections.The system information section is important as details such as OS version and uptime directly influences which commands and tools someone may use to resolve their pc issue. The CPU Health section matters as a High load average is often a sign of a runaway process taking CPU resources away. The Memory Health section is important as monitoring for High memory usage and which process takes up the most memory in RAM is the quickest solution to resolve performance throttling. The disk health section identifies which disks are running low on storage space, which may cause failures if not dealt with. The zombie section is important, as it can identify a memory leak caused by a program. A key scenario to execute this script is if i were to notice throttling from my Macbook during a coding session with multiple chrome tabs open and DaVinci Resolve Rendering a video in the background. This script would be able to tell me that my CPU usage or memory usage is above 80%, narrowing down my search to diagnose the problem instead of using Activity Monitor.

### Section 7 (Bonus Section) — (A) Network Connections
    TCP or Transmission Control Protocol is a reliable communication channel between two devices, where the communication is error-cheked. TCP follows a handshake system, SYN -> SYN-ACK -> ACK, inorder to establish an active connection. This section checks for the total active TCP connections present on the system. A normal computer sits under 50 total TCP connections during regular use, so a total count above this threshold would signal unusual activity. An example scenerio when this section would be reliable, would be a torrent client running in the background and openning several hundreds of connections. 

---

## Section B — Command Reference Table

| Command / Tool | What it does | Key flag(s) you used | Line # | Sample output |
|----------------|--------------|----------------------|--------|---------------|
| hostname | Prints the system hostname | none | 5 | AM-2.local |
| sw_vers --productName | Prints macOS product name | `--productName` | 6 | macOS |
| sw_vers --productVersion | Prints macOS product version | `--productVersion` | 7 | 15.7.4 |
| uname -r | Prints kernel version | `-r` | 8 | 24.6.0 |
| uname -m | Prints CPU architecture | `-m` | 9 | arm64 |
| uptime | Prints system uptime and load averages | none | 10 | up 22 days, 56 |
| ifconfig | Prints network interface information | none | 12 | en0: 192.168.1.1 |
| cut -d -f1| Extracts fields using a delimiter | `-d` `-f1` | 15 | root |
| wc -l | Counts lines | `-l` | 11 | 5 |
| tr | Replaces newlines with commas | `'\n' ','` | 15 | root, daemon, nobody |
| tr | Replaces spaces with newlines | `' ' '\n'` | 34 | 0.72 |
| sed | Adds space after commas | `s/,/, /g` | 15 | root, daemon |
| sed | Strips percent signs | `s/%//g` | 32 | 48 |
| awk -F | Splits on custom delimiter | `-F` | 32 | 0.72 |
| awk | Substitutes the first occurence of a pattern in field | `sub()` | 52 | python |
| awk | Substitutes all occurences of a pattern in field | `gsub()` | 59 | python |
| awk -v | Passes bash variable into awk | `-v` | 36 | 87.5 |
| awk NR>1 | Used to exlude the first line from string manipulation | `NR>1`| 52 |  |
| sysctl -n | Prints kernel parameter value only | `-n` | 33 | 8 |
| sysctl | Prints kernel parameter with label | none | 64 | vm.swapusage: total = 0.00M |
| grep -v | Inverts match | `-v` | 14 | daemon |
| grep -E | Extended regex matching | `-E` | 65 | /dev/disk3s5 |
| grep -o | Prints only matching part | `-o` | 66 | total = 0.00M |
| grep | Filters by interface name | none | 12 | en0: 192.168.1.1 |
| vm_stat | Prints virtual memory statistics | none | 58 | Pages active: 1234 |
| df -h| Prints disk filesystem usage | `-h` human readable | 92 | /dev/disk3s5 460Gi |
| ps aux -r| Lists all processes sorted by CPU | `aux -r` | 110 | 1234 0.5 python |
| ps aux -m| Lists all processes sorted by memory | `aux -m` | 89 | 1234 2.1 python |
| ps aux | Lists all processes | `aux` | 111 | 1234 0.5 python |
| read | Reads a line into a variable | none | 100 | 48% /System/Volumes/Data |
| if / else | Conditional branching built-in | none | 44 | "CPU Load is normal." |
| while | Loop built-in | none | 100 | "[WARNING] Disk space low at /, (93%)" |
| netstat | Outputs the network information present on the PC | none | 129 | tcp4  0  0  192.168.1.5.52341  140.82.4.1.443  ESTABLISHED |

---

## Section C — Conditional Logic Walkthrough

### If block #1 — This checks for high CPU load.

```if [ "$LOAD_AVG_1M_Temp" -gt "$CORS_Temp" ]; then # add to warning
    echo "[WARNING] CPU Load is high: (Load: "$LOAD_AVG_1M_Temp", Cores: "$CORS")"
    warnings=$((warnings + 1))
else
    echo "CPU Load is normal."
fi
```

**Condition:** If the minute based load average is greater than the number of cores in the CPU.

**True branch:** Prints out a waring with the CPU load and number of CPU cores, and a warning gets added to the warnings counter.

**False branch:** Prints out "CPU Load is normal."

**Trigger example:** The CPU load reached 8.21 after opening 20+ Twitch streams, triggering the warning.

### If block #2 — This checks if RAM usage is too high.

```if [ "$USAGE_Temp" -gt 800000 ]; then
    echo "[WARNING] Memory usage is high: $USAGE""%"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal."
fi
```

**Condition:** If the memory usage percentage multiplied by 10000 is greater than 800000, meaning memory usage exceeds 80%.

**True branch:** Prints a warning with the current memory usage percentage and adds to the warnings counter.

**False branch:** Prints "Memory usage is normal."

**Trigger example:** Running several virtual machines with large amounts of RAM allocated, alongside browser tabs, will push usage past 80%

### If block #3 — This checks if different disks on a system exceeded 80% of their storage capacity.

```if [ "$CAPACITY" -gt 80 ]; then 
        echo "[WARNING] Disk space low at $MOUNT, ($CAPACITY%)"
        warnings=$((warnings + 1))
    fi  
```

**Condition:** If the capacity percentage of a disk drive is greater than 80%.

**True branch:** Prints a warning with the mount point and current capacity percentage of the disk, and adds to the warnings counter.

**False branch:** No output, the loop continues to the next disk.

**Trigger example:** Downloading a large amount of game applications from a steam library with the intention of playing the games later.

### If block #4 — This checks for zombie process(es) within the process table.

```if [ "$ZOMBIE_PROCESSES" -gt 0 ]; then
    echo "[WARNING]"$ZOMBIE_PROCESSES" zombie process(es) detected. Run to diagnose: ps aux | awk 'Field 8 ~ /Z/' "
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
```

**Condition:** If the number of zombie processes detected is greater than 0.

**True branch:** Prints a warning with the number of zombie processes detected and a suggested command to diagnose them, and adds to the warnings counter.

**False branch:** Prints "No zombie processes."

**Trigger example:** Poorly written scripts or C programs that do not free allocated memory, causing zombie processes to spawn after every exectution.

### If block #5 — This checks if there are any recorded warning(s).

```if [ "$warnings" -gt 0 ]; then
    echo $warnings" warning(s) found. Review the sections above."
else
    echo All checks passed.
fi
```

**Condition:** If the warnings counter is greater than 0, meaning at least one warning was recorded across all previous sections.

**True branch:** Prints the total number of warnings recorded and prompts the user to review the sections above.

**False branch:** Prints "All checks passed."

**Trigger example:** If warnings = 2 after CPU and disk warnings both fired, the summary prints '2 warning(s) found.

### If block #6 — Checks if there are more than 50 active TCP connection(s).
```TOTAL_TCP=$(netstat | grep "tcp" | wc -l)
echo "There are "$TOTAL_TCP" active TCP connection(s)."
echo ""

if [ "$TOTAL_TCP" -gt 50 ]; then
    echo "[WARNING] Too many active TCP connections."
    warnings=$((warnings + 1))
fi
```
**Condition:** If the total number of active TCP connection is more than 50.

**True branch:** Prints a warning that there are too many active TCP connections and adds to the warning counter.

**False branch:** No output, script continues after True branch.

**Trigger example:** A torrent client running in the background opening several hundred connections.
---

## Section D — Learning Log

I was attempting the first conditional and figuring out how to do float calculations in bash. There was a lack of knowledge in the awk command due to limited experience. I did not understand the awk command at the time, I did not cover it well during my study session at the time. I first created the if statement and tested out the awk command for floating point arithmetic as the hint suggested in the document. I tried passing bash variables into them without success. Testing out floating point was difficult as the awk command would wait for an input. i also figured out after that i was also using the wrong quotation marks when passing the variable.

example 1:
   ```$ awk '{print $LOAD_AVG_1M*100}'
█  ← cursor just sat here waiting for input, no output
# after entering an input
awk: illegal field $(), name "LOAD_AVG_1M"
```
Eventually I gave up and decided to work on a different section. I did this by taking the LOAD_AVG_1M variable and piping it into the cut command to just get the first value, and had basic integer arithmetic in order to check if the if statement logic was correct. When I was making the 2nd conditional block, I took the time to research the awk command, specifically for floating point arithmetic, I stumbled across PSIRDEMATICA's video on youtube and learnt about the BEGIN flag there, additionally searched up how to properly format variables outside of the awk command in order to use them. The BEGIN flag fixed the initial problem, where the awk command would wait for an input in order to run, using the -v flag properly inorder to pass bash variables into the command.

*Before:*
```CORS=$(sysctl -n hw.logicalcpu)
LOAD_AVG_1M=$(uptime | awk -F'load average[s]*: ' '{print $2}' | tr ' ' '\n' | head -1) 
CORS_Temp=$(($CORS * 100))
LOAD_AVG_1M_Temp=$( awk '{print $LOAD_AVG_1M * 100}') 

echo ""
echo ""
echo "===== CPU HEALTH ====="
echo "Load average ( 1 min / 5 min / 15 min): ( "$LOAD_AVG" )"
echo "CPU cores: "$CORS

if [ "$LOAD_AVG_1M_Temp" -gt "$CORS_Temp" ]; then 
    echo "[WARNING] CPU Load is high: (Load: "$LOAD_AVG_1M_Temp", Cores: "$CORS")"    
else
    echo "CPU Load is normal."
fi

```

*After:*
```CORS=$(sysctl -n hw.logicalcpu)
LOAD_AVG_1M=$(uptime | awk -F'load average[s]*: ' '{print $2}' | tr ' ' '\n' | head -1 ) 
CORS_Temp=$(($CORS * 100))
LOAD_AVG_1M_Temp=$(awk -v x="$LOAD_AVG_1M" 'BEGIN {print x*100}') 

echo ""
echo ""
echo "===== CPU HEALTH ====="
echo "Load average ( 1 min / 5 min / 15 min): ( "$LOAD_AVG" )"
echo "CPU cores: "$CORS

if [ "$LOAD_AVG_1M_Temp" -gt "$CORS_Temp" ]; then 
    echo "[WARNING] CPU Load is high: (Load: "$LOAD_AVG_1M", Cores: "$CORS")"
    warnings=$((warnings + 1))
else
    echo "CPU Load is normal."
fi

```

I learnt how useful the awk command is for string manipulation, it allowed me to get more comfortable with bash scripting. The most important part that I learnt from this investigation was the BEGIN flag, as it allowed me to properly test the awk command. Understanding how some of the flags work opened me up into being able to use sed, sub, and to format my own customized columns in the disk health section. It also led me into finding out that it's much faster to test the commands directly in the terminal, as i found i understood how other commands work a lot faster.