> Name: Yoon Thiri Hlaing
> 
> Student ID: u6781685
> 
> Platform: macOS Sequoia 15.7.4 on MacBook Pro

---
# SECTION A - How to Use the Script

This is a bash script that inspects and gives a health report on the computer status. It can be made executable with `chmod +x health_check.sh` and run it with `./health_check.sh`.

There are seven output sections on different matters of the computer: system information, CPU, memory, disk, process, network health, and a health summary at the end.

The first section, **System Information**, gives an overview of the computer’s basic details, which are its hostname, OS, kernel, architecture, uptime, number of logged-in users, IP addresses, and user accounts. This information is useful because it gives a general understanding of the system.

Second, **CPU Health** shows the current state of the computer’s CPU by showing the load averages (over 1, 5, and 15 minutes), the number of logical CPU cores,  whether the load is normal or high, and the top five processes using the most CPU. This is also where the first warning can be fired if the 1-minute load average exceeds the number of CPU cores, meaning the processor is overloaded. In real situations, this warning could appear when running multiple demanding programs at the same time, like playing an AAA game while working on a large programming project simultaneously. Since the CPU is the main processor of the computer, this section is helpful for identifying if the system is overworking or see what processes are consuming a high amount of processing power, which could slow down the computer. 

Third, **Memory Health** presents information on how memory is used on the system, including total, used, and free RAM, memory usage percentage, swap memory usage, and the top 5 processes by memory usage. Note that "used memory" on macOS is debatable, while Apple's Activity Monitor counts `active + wired + compressed`, I decided to use `active + wired` since it gets close enough. There are also two potential warnings: one for when memory usage is high (> 80%) or swap usage is high (>50%). These may be triggered when running many memory-intensive applications at the same time, such as a video editing software or opening 20+ tables on Chrome.  This section is helpful since it allows users to monitor how the memory is being efficiently or inefficiently used and find the programs that is consuming excessive memory.

Fourth, **Disk Health** shows a table of the filesystem on the computer, including their total size, used space, availabe space, usage percentage, and mount point. For each file system if the usage percentage exceeds 80%, a warning will trigger. For example, a disk is nearly full because of many downloaded movies, large games, etc. This section is important to help identify which disk may need some cleaning to free up some space.

Fifth, **Process Health** prints the total number of active processes but also checks for any zombie processes, which means they were not exited cleanly. If one or more zombie process are found, a warning will be triggered. This could happen if an application or game crashes. Thus, this part is useful to know if there are zombie processes, which may be an indicator of some software issues. 

Sixth, **Network Health** displays the total active TCP connections. It also can trigger a warning once the count exceeds 50, which could be because too many applications are using the network at once. TCP connection is a connection between two devices over the network, like online gaming or web browsing. This information is helpful to determine whether there is an unusually high network activity, which could slow the internet performance.

Lastly, **Health Summary** gives the overall result of the health check, whether the computer passes all the health checkups, if an issue is detected, a warning will be printed to tell the user one or more warning is found. This summary is useful so that the user don’t have to review the entire report in detail.

Overall, this script will be extremely helpful moving forward. As a computer science student who uses her laptop every day, I will often need to check my computer’s health frequently. Since I have a bad habit of working on multiple things at the same time, I often find my computer heating up and slowing down. I also often forget to clean up my storage space or properly shut down my laptop regularly. Therefore, the report will be extremely useful for helping me address the issues before they get worse.


---
# SECTION B — Command Reference Table
| Command / tool                                                                                           | What it does                                                                                                        | Key flag(s) you used                                                                                                                                                                                                                                                                    | Line # in script | Sample output from your machine                                                                                                                                                                                                                                                                                                                                                                                                                               |
| -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `hostname`                                                                                               | Prints name of current host system                                                                                  | -                                                                                                                                                                                                                                                                                       | 9                | `Vins-MacBook-Pro.local`                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| `sw_vers`                                                                                                | Prints macOS system version information                                                                             | -                                                                                                                                                                                                                                                                                       | 10               | `ProductName:            macOS`<br>`ProductVersion:         15.7.4`<br>`BuildVersion:           24G517`                                                                                                                                                                                                                                                                                                                                                       |
| `cut -d: -f2`                                                                                            | Cuts out the second field from each line, using `:` as the delimiter                                                | `-d:` set the field delimiter character<br><br>`-f` specifies which field(s) to extract                                                                                                                                                                                                 | 10               | `macOS`<br>                `15.7.4`<br>                `24G517`<br><br>*Note: The actual output contains leading whitespace on the left , but Markdown tables do not preserve the spacing.*                                                                                                                                                                                                                                                                   |
| `head -n 2`                                                                                              | Displays the first two lines of a file                                                                              | `-n` the number of lines to be printed                                                                                                                                                                                                                                                  | 10               | `macOS`<br>                `15.7.4`<br><br>*Note: The actual output contains leading whitespace on the left , but Markdown tables do not preserve the spacing.*                                                                                                                                                                                                                                                                                               |
| `sed 's/[[:space:]]//g'`                                                                                 | Removes whitespace by subtituing it with nothing                                                                    | `s` performs a substitution<br><br>`[[:space:]]` matches whitespace characters<br><br>`g` applies the substitution to every match in the line                                                                                                                                           | 10               | `macOS`<br>`15.7.4`                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| `tr "\n" " "`                                                                                            | Translates newline characters into whitespace                                                                       | -                                                                                                                                                                                                                                                                                       | 10               | `macOS 15.7.4 `                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| `uname -r`                                                                                               | Prints the OS kernel name                                                                                           | `-s` prints kernel name only                                                                                                                                                                                                                                                            | 11               | `24.6.0`                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| `uname -m`                                                                                               | Prints the hardware platform                                                                                        | `-m` prints the hardware platform only                                                                                                                                                                                                                                                  | 12               | `x86_64`                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| `uptime`                                                                                                 | Prints how long the system has been running                                                                         | -                                                                                                                                                                                                                                                                                       | 13               | `17:23  up 2 days, 18:42, 3 users, load averages: 2.91 2.75 2.70`                                                                                                                                                                                                                                                                                                                                                                                             |
| `awk -F'up \|, [0-9]+ users?' '{print $2}'`                                                              | Extracts and prints the text between `up ` and `, X users`                                                          | `-F` sets the field separator<br><br>`$2` refers to the second field                                                                                                                                                                                                                    | 13               | `6 days, 23:07`                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| `who`                                                                                                    | Prints who is currently logged in users                                                                             | -                                                                                                                                                                                                                                                                                       | 14               | `yoon             console      May 16 22:42 `<br>`yoon             ttys000      May 19 16:25 `<br>`yoon             ttys001      May 19 16:29`                                                                                                                                                                                                                                                                                                                |
| `wc -l`                                                                                                  | Counts the number of lines in a file or input                                                                       | `-l` prints only by line count                                                                                                                                                                                                                                                          | 14               | `3`                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| `ifconfig`                                                                                               | Displays network interface parameters                                                                               | -                                                                                                                                                                                                                                                                                       | 15               | `flags=8049<UP,LOOPBACK,RUNNING,MULTICAST> mtu 16384`<br>        `options=1203<RXCSUM,TXCSUM,TXSTATUS,SW_TIMESTAMP>`<br>`        inet 127.0.0.1 netmask 0xff000000`<br>`        inet6 ::1 prefixlen 128 `<br>`        inet6 fe80::1%lo0 prefixlen 64 scopeid 0x1`<br>…<br><br>*Note: The actual output is longer.*                                                                                                                                            |
| `awk '/^[a-z0-9]+:/ { iface = $1; sub(":","",iface) } /^[[:space:]]+inet / { print " " iface ": " $2 }'` | Extracts network interface names and their IP addresses, then prints them in a formatted way                        | `/^[a-z0-9]+:/` matches the network interface<br><br>`$1` refers to the first field<br><br>`sub(":","",iface)` removes `:` from the interface name<br><br>`/^[[:space:]]+inet /` matches an IP address<br><br>`$2` refers to the second field<br><br>`print` outputs the formatted text | 15               | `  lo0: 127.0.0.1`<br>`  en0: 192.168.0.177`                                                                                                                                                                                                                                                                                                                                                                                                                  |
| `grep -v "^#"`                                                                                           | Prints lines that do not start with a `#`                                                                           | `-v` selects lines that do not match the specified patterns                                                                                                                                                                                                                             | 16               | `nobody`<br>`root`<br>`daemon`<br>`_uucp`<br>`_taskgated`<br>`_networkd`<br>`_installassistant`<br>`_lp`<br>…<br><br>*Note: The actual output is longer.                                                                                                                                                                                                                                                                                                      |
| `printf`                                                                                                 | Prints formatted text                                                                                               | -                                                                                                                                                                                                                                                                                       | 22               | `=== System Information ===`                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| `printf "%-18s %-10s\n" "Hostname:" "$hostName"`                                                         | Prints formatted and aligned text oupt                                                                              | `$-18s` prints a left-aligned text with width size 18                                                                                                                                                                                                                                   | 23               | `Hostname:          Vins-MacBook-Pro.local`                                                                                                                                                                                                                                                                                                                                                                                                                   |
| `fold -s`                                                                                                | Folds long lines of text                                                                                            | `-s` folds line after spaces                                                                                                                                                                                                                                                            | 32               | `nobody, root, daemon, _uucp, _taskgated, _networkd, _installassistant, _lp, `<br>`  _postfix, _scsd, _ces, _appstore, _mcxalr, _appleevents, _geod, _devdocs,`<br>…<br><br>*Note: The actual output is longer.*                                                                                                                                                                                                                                              |
| `sysctl -n hw.logicalcpu`                                                                                | Prints the number of CPU cores on the system                                                                        | `-n` prints only the value<br><br>`hw.logicalcpu` - specifies for logical CPU cores                                                                                                                                                                                                     | 41               | `8`                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| `echo "$loadAvg"`                                                                                        | Prints out the specified argument                                                                                   | -                                                                                                                                                                                                                                                                                       | 42               | `2.33 / 2.74 / 2.73`                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| `awk '{ print $1 * 100 }'`                                                                               | Multiplies the first field by 100 and prints the result                                                             | -                                                                                                                                                                                                                                                                                       | 42               | `270`                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| `ps aux -r`                                                                                              | Displays the process status by CPU usage                                                                            | `aux` displays information from all users in a detailed format<br><br>`-r` sort by current CPU usae                                                                                                                                                                                     | 43               | `USER               PID  %CPU %MEM      VSZ    RSS   TT  STAT STARTED      TIME COMMAND`<br>`yoon              8243   6.9 16.3 1257964080 1370404   ??  S    Mon05PM  38:59.21 /Applications/Ob`<br>_`windowserver      179   5.9  0.8 38295272  68836   ??  Rs   Sat10PM 109:28.37 /System/Library/`<br>`yoon             23528   4.7  3.0 1490901608 254860   ??  S     4:42PM   4:10.16 /Applications/Vi`<br>…<br><br>*Note: The actual output is longer.* |
| `awk 'NR>1 { cmd=$11; sub(".*/", "", cmd); printf "%-6s %-6s %s\n", $2, $3, cmd}'`                       | Skips the first line, extracts field 11, removes the directory paths from the field, and prints a formatted output. | `NR>1` skips the first line                                                                                                                                                                                                                                                             | 43               | `179    15.7   WindowServer`<br>`23528  5.1    Visual`<br>`23522  3.6    Visual`<br>`23506  1.0    Visual`<br>`534    0.8    com.apple.dock.extra`<br>`23658  0.8    Visual`<br>`35920  0.6    wifip2pd`<br>`722    0.3    Flux`<br>…<br><br>*Note: The actual output is longer.*                                                                                                                                                                             |
| `head -5`                                                                                                | Displays the first five lines                                                                                       | `-5` specifies the number of lines to print                                                                                                                                                                                                                                             | 43               | `179    15.7   WindowServer`<br>`23528  5.1    Visual`<br>`23522  3.6    Visual`<br>`23506  1.0    Visual`<br>`534    0.8    com.apple.dock.extra`                                                                                                                                                                                                                                                                                                            |
| `sysctl -n vm.pagesize`                                                                                  | Prints the  page size                                                                                               | `-n` prints only the value<br><br>`vm.pagesize` the variable that holds the size of one memory page used by the system                                                                                                                                                                  | 69               | `4096`                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| `sysctl -n hw.memsize`                                                                                   | Prints the total RAM in bytes                                                                                       | `hw.memsize` the variable that holds the total RAM size                                                                                                                                                                                                                                 | 70               | `8589934592`                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| `vm_stat`                                                                                                | Displays Mach virtual memory statistics                                                                             | -                                                                                                                                                                                                                                                                                       | 74               | `Mach Virtual Memory Statistics: (page size of 4096 bytes)`<br>`Pages free:                               46326.`<br>`Pages active:                            485870.`<br>…<br><br>*Note: The actual output is longer.*                                                                                                                                                                                                                                      |
| `awk "BEGIN { printf \"%.1f\", ($mem_used * 100) / $mem_total }"`                                        | Calculates and prints the memory usage in percentage to 1 decimal place                                             | `BEGIN` runs the awk code before reading any input<br><br>`%.1f` formats the number with 1 decimal place                                                                                                                                                                                | 79               | `48.9%`                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| `ps aux -m`                                                                                              | Displays the process status by Memory usage                                                                         | `-m` sort by memory usage                                                                                                                                                                                                                                                               | 82               | `USER               PID  %CPU %MEM      VSZ    RSS   TT  STAT STARTED      TIME COMMAND`<br>`yoon             43706   0.1  6.6 1257956972 554124   ??  S     9:20PM   5:47.94 /Applications/Ob`<br>`yoon             42358   9.0  2.7 1490912304 226024   ??  R     7:34PM   2:07.57 /Applications/Vi`<br>`yoon             76591   0.0  1.9 110873544 159440   ??  Ss   Wed05PM 200:32.69 /System/Volumes/`<br>…<br><br>*Note: The actual output is longer.* |
| `sysctl vm.swapusage`                                                                                    | Prints details on the swap  usage                                                                                   | `vm.swapusage` the variable containing swap memory information                                                                                                                                                                                                                          | 85               | `vm.swapusage: total = 6144.00M  used = 5428.75M  free = 715.25M  (encrypted)`                                                                                                                                                                                                                                                                                                                                                                                |
| `df -h`                                                                                                  | Prints the amount of free disk space in a human-readable output                                                     | `-h` prints in a human-readable format                                                                                                                                                                                                                                                  | 135              | `Filesystem        Size    Used   Avail Capacity iused ifree %iused  Mounted on`<br>`/dev/disk1s1s1   233Gi    10Gi    50Gi    18%    427k  522M    0%   /`<br>`devfs            188Ki   188Ki     0Bi   100%     650     0  100%   /dev`<br>`/dev/disk1s3     233Gi   2.5Gi    50Gi     5%    2.9k  522M    0%   /System/Volumes/Preboot`<br>…<br><br>*Note: The actual output is longer.*                                                                   |
| `tr -d ' '`                                                                                              | Deletes the spaces                                                                                                  | `-d` deletes the given character                                                                                                                                                                                                                                                        | 164              | `425`                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| `awk '$8 ~ /Z/'`                                                                                         | Filters and prints lines where the 8th column matches `Z`                                                           | `/Z/` matches the text that contains `Z`                                                                                                                                                                                                                                                | 165              | *Note: No zombie processes were ever detected on my computer.*                                                                                                                                                                                                                                                                                                                                                                                                |
| `netstat -an`                                                                                            | Displays the network status                                                                                         | `-a` shows the state of all sockets<br><br>`-n` shows network addresses numerically (which makes the command faster)                                                                                                                                                                    | 182              | `Active Internet connections (including servers)`<br>`Proto Recv-Q Send-Q  Local Address          Foreign Address        (state)    `<br>`tcp4       0      0  192.168.0.131.63488    13.67.9.5.443          ESTABLISHED`<br>`tcp4       0      0  192.168.0.131.63459    13.67.9.5.443          LAST_ACK   `<br>`tcp6       0      0  fe80::fb:1ff:fe4.63394 fe80::3042:feff:.51022 ESTABLISHED`<br>…<br><br>*Note: The actual output is longer.*            |

  
---
# SECTION C - Conditional Logic Walkthrough

**If block \#1 — Checks CPU overload status**

```shell
if [ "$oneMin_int" -gt $((cpuCore*100)) ]; then
	printf "[WARNING] CPU load is high (load: %s, cores: %s)\n\n" "$oneMin" "$cpuCore"
	warnings=$((warnings + 1))
else
	printf "CPU load is normal\n\n"
fi
```

- **Condition:** Checks if the variable `oneMin` is greater than to `cpuCore*100`; in other words, it compares whether the 1-minute load average exceeds the number of CPU cores.
- **True branch:** Prints the warning message `[WARNING] CPU load is high (load: X, cores: Y)` and increments the variable `warnings`, which keeps track of the number of warnings triggered.
- **False branch:** Prints the text `CPU load is normal` followed by two newline characters.
- **Trigger example:**  If a system has 8 CPU cores, the condition would trigger when the 1-minute load average exceeds 8, which could occur when many CPU-intensive processes are running at the same time. For example, a load average (1m) of `9.20` would become `oneMin=920`, triggering the condition.


**If block \#2 — Checks if swap is allocated**

```shell
if [ "$swap_total" -ne 0 ]; then
	swap_usage=$(awk "BEGIN { printf \"%.1f\", ($swap_used * 100) / $swap_total }")
	swap_usage_int=$(echo $swap_usage | awk '{ print $1 * 100}')
fi
```

- **Condition:** Checks whether the variable `swap_total` is not equal to 0, meaning that swap memory is allocated on the system.
- **True branch:** Calculates the swap usage percentage and its integer version for later integer comparison. 
- **False branch:** -
- **Trigger example:** The system has a total of 6144.00M swap memory, so `swap_total=6144`, which triggers the condition. 


**If block \#3 — Checks memory usage**

```shell
if [ "$mem_usage_int" -gt 8000 ]; then
	printf "[WARNING] Memory usage is high (%s%%)\n" "$mem_usage"
	warnings=$((warnings +1))
else
	printf "Memory usage is normal\n"
fi
```

- **Condition:** Checks if the variable `mem_usage_int` is greater than `8000`, meaning that the memory usage exceeds 80%. Note that the value is multiplied by 100 beforehand for integer comparison.
- **True branch:** Prints the message `[WARNING] Memory usage is high (X%)` followed by one newline character and increments the warning counter. 
- **False branch:** Prints the message `Memory usage is normal`.
- **Trigger example:** The condition triggers when the system uses more than 80% of the total RAM. For example, if the calculated memory usage is 81.3%, multiplying it by 100 gives `mem_usage_int=8130`, causing the condition to be evaluated as true.


**If block \#4 — Checks if swap is allocated for printing**

```shell
if [ "$swap_total" -ne 0 ]; then
	printf "%-8s total = %s MB, used = %s MB (%s%%)\n" "Swap:" "$swap_total" "$swap_used" "$swap_usage"

	if [ "$swap_usage_int" -gt 5000 ]; then
		printf "[WARNING] Swap usage is high\n"
		warnings=$((warnings + 1))
	else
		printf "Swap usage is normal\n"
	fi

else
	printf "No swap in use\n"
fi
```

- **Condition:** Checks if the machine has swap space. 
- **True branch:** Prints the total and used swap memory along with the swap usage percentage. An inner conditional then checks if the swap usage exceeds 50%.
- **False branch:** Prints `No swap in use`.
- **Trigger example:** The system has a total of 6144.00M swap memory, resulting in `swap_total=6144`, which triggers the condition. 


**If block \#5 — Checks swap usage**

```shell
if [ "$swap_usage_int" -gt 5000 ]; then
	printf "[WARNING] Swap usage is high\n"
	warnings=$((warnings + 1))
else
	printf "Swap usage is normal\n"
fi
```

- **Condition:** Checks if the variable `swap_usage_int` is greater than `8000`, meaning that the swap usage exceeds 50%. Note that the value is multiplied by 100 beforehand for integer comparison.
- **True branch:** Prints the message `[WARNING] Swap usage is high` followed by one newline character and increments the warning counter. 
- **False branch:** Prints the message `Swap usage is normal`.
- **Trigger example:** For example, if the calculated swap usage is 91.6%, multiplying it by 100 gives `swap_usage_int=9160`, causing the condition to be evaluated as true.


**If block \#6 — Checks disk space usage**

```shell
if [ "$use" -gt 80 ]; then
	printf "[WARNING] Disk space low on %s (%d%%)\n" "$mountpoint" "$use"
	warnings=$((warnings +1))
fi
```

- **Condition:** Checks if the variable `use` is greater than `80`, meaning that the disk space is low for the given filesystem.
- **True branch:** Prints the message `[WARNING] Disk space low on <mountpoint> (<use%>)` followed by one newline character and increments the warning counter. 
- **False branch:** -
- **Trigger example:** The condition triggers when the filesystem uses more than 80% of the disk space. For instance, if the filesystem `/dev/disk1s2` has a usage percentage of `81%`, then `use=81`, causing the condition to be evaluated as true. 


**If block \#7 — Checks whether zombie processes exist**

```shell
if [ "$zombie" -ne "0" ];then
	printf "[WARNING] %d zombie process(es) detected.\n\n" "$zombie"
	warnings=$((warnings +1))
else
	printf "No zombie processes\n\n"
fi
```

- **Condition:** Checks if the variable `zombie` is a number not equal to `0`, which means one or more zombie process has been found.
- **True branch:** Prints the message `[WARNING] X zombie process(es) detected` followed by two newline characters and increments the warning counter. 
- **False branch:** Prints the text `No zombie processes` followed by two newline characters.
- **Trigger example:** The condition triggers when at least one process on the system is in the zombie (Z) state, setting the variable `zombie` to a nonzero value like `2`.


**If block \#8 — Checks if the number of TCP connections is high**

```shell
if [ "$tcp" -gt 50 ]; then
	printf "[WARNING] High number of TCP connections\n"
	warnings=$((warnings + 1))
fi
```

- **Condition:** Checks if the variable `tcp` exceeds `50`, meaning that the number of active TCP connections is too high. 
- **True branch:** Prints the message `[WARNING] High number of TCP connections` and increments the warning counter. 
- **False branch:** -
- **Trigger example:** The condition triggers when computer has more than 50 active TCP connections. For instance, if the system has 62 connections, the condition will be evaluated as true. 


**If block \#9 — Checks whether warnings were triggered**

```shell
if [ "$warnings" -gt 0 ]; then
	printf "%d warning(s) found. Review the sections above.\n" "$warnings"
else
	printf "All checks passed.\n"
fi
```

- **Condition:** Checks whether the variable `warnings` is greater than `0`, meaning that one or more warnings were fired. 
- **True branch:** Prints the message `X warning(s) found. Review the sections above.`
- **False branch:** Prints the message `All checks passed.`
- **Trigger example:** It will trigger when a warning message is fired. In other words, if one of more of the following situations occur: the CPU load is high, memory usage is high, swap usage is high, disk space is low, or zombie processes are found. For instance, if two warning messages were printed, then `warnings=2`, triggering the condition. 


---
# SECTION D - Learning Log

I encountered an issue when working on Section 2, specifically with printing the top 5 processes by CPU usage in a table with columns: PID, CPU%, COMMAND. My original command was exactly the same as the one given in the hint: `ps aux -r | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $3, $11}' | head -5`. However, the problem was that the COMMAND column showed the full file path instead of just the executable name like the sample output. Here is the wrong output:

```
Top 5 processes by CPU:
PID    CPU%   COMMAND
701    34.5   com.macpaw.CleanMyMac4.HealthMonitor
708    8.5    com.macpaw.CleanMyMac4.Menu
446    7.0    /System/Applications/Utilities/Terminal.app/Contents/MacOS/Terminal
151    5.2    /System/Library/CoreServices/launchservicesd
3590   4.7    /System/Volumes/Preboot/Cryptexes/App/System/Library/StagedFrameworks/Safari/WebKit.framework/Versions/A/XPCServices/com.apple.WebKit.WebContent.xpc/Contents/MacOS/com.apple.WebKit.WebContent
```

My first instinct was to use `basename`, but it did not work out all because `ps aux` did not support it. After reading through man pages to see if there is another built-in option with `ps`, I couldn’t find anything that worked. 

In the end, I compared the wrong output with the sample output more carefully, I realized that the names are just the last part of the file path. It wasn’t obvious at first because some process, like `com.apple.WebKit.WebContent`, did not look like normal executable names. 

To get just the last part of the file path, I did more search into how to use `awk` to cut off everything up to the last `/` with this pattern `$11##*/`, but apparently this is not supported inside `awk` like it does in shell. 

I then remembered I used `sub()` in an earlier `awk` command, so after researching the syntax further, I applied it here instead: `ps aux -r | awk 'NR>1 { cmd=$11; sub(".*/", "", cmd); printf "%-6s %-6s %s\n", $2, $3, cmd}' | head -5`.

Finally, the output is correct.
```
Top 5 processes by CPU:
PID    CPU%   COMMAND
433    8.0    cloudd
3590   6.3    com.apple.WebKit.WebContent
441    5.0    nsurlsessiond
179    4.7    WindowServer
356    3.4    TouchBarServer
```

In the end, the solution ended up being so simple. It made me realize that I should take a step back and see if I can creatively use what I already know to fix it. On a technical level, I also realized some features, like `basename` and `wildcard` cannot be used directly inside `awk`, which has its own syntax and functions. 
