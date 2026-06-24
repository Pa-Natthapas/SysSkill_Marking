# Platform

Platform: macOS on MacBook Air M2  
OS Version: macOS Sequoia 15.3.1

# Section A 

1. Use chmod +x health_check.sh to make the script executable.
2. Run the script using ./health_check.sh.
3. The script prints a health report about the current system.

##section 1 - system Information

Section 1 shows basic information about the computer such as:
1. hostname 
2. OS version
3. kernel 
4. version
5. uptime
6. IP addresses
7. user accounts.
This part helps the users understand what system they are inspecting and its network configuration.
 
##section 2 - CPU Health

Section 2 checks the system load average and compares it with the number of CPU cores. 
Load average indicates the number of processes waiting for CPU time. High load means the computer may feel sluggish.
It also shows the top 5 CPU usage processes.

##Section 3 — Memory Health

Section 3 checks the current memory usage of the system. It calculates used memory and free memory, then compares the memory usage percentage with the warning threshold.
This section also checks swap memory usage. If swap usage is detected, the script prints the swap information. A warning message appears when memory usage is higher than 80%.
Memory is critical for multitasking,because all running applications use RAM while the system is operating. When memory usage becomes to high,the computer may become slow.


##Section 4 — Disk Health

Section 4 checks disk usage using the df -h command. The script reads each disk entry and extracts the usage percentage and mount point.

If disk usage is higher than 80%, the script prints a warning message and increases the warning counter. This section helps identify storage problems that may affect system performance.

##section 5 - Process Health

Section 5 counts total running processes and detects zombie processes. Zombie processes have already finished running,
but still remain in the process table, because their parent processes have not collected their exit status.
Zombie processes can waste process table entries. 

##section 6 - Summary 

section 6 show the final result, "All checks pass" or warning count.

##Warning Conditions

section 1: no warnings
section 2: cpu load average > number of CPU cores
section 3: Memory usage > 80% or swap usage > 50%
section 4: Disk usage > 80%
section 5: Zombie process >0
section 6: No warnings,but prints the final health summary based on the warning counter


##Real Usage Scenario
I may run this script before an online-lecture while many applications are open simultaneously, such as chrome, teams, obsidian, terminal, VS code
and Discord etc.If the script shows memory usage above 80% or high CPU load, I know to close unused applications before my computer freezes.


# Section B — Command Reference Table

| Command / tool | What it does | Key flag(s) you used | Line # in script | Sample output from your machine |
|----------------|--------------|---------------------|------------------|--------------------------------|
| hostname | Prints system hostname | | 7 | liyuhengdeMacBook-Air.local |
| uname -s | Prints OS kernel name | -s | 8 | Darwin |
| uname -r | Prints kernel version | -r | 9 | 25.3.0 |
| uname -m | Prints CPU architecture | -m | 10 | arm64 |
| uptime | Shows uptime and load averages | | 11 | 19:58 up 7 days, 9:49, 2 users, load averages: 2.84 2.91 2.79 |
| ifconfig | Extracts IP addresses | | 15 | en0:192.168.x.x |
| grep -v "^#" /etc/passwd | Filters out comment lines | -v, "^#" | 20 | (used in pipe) |
| cut -d: -f1 | Extracts username field | -d:, -f1 | 20 | root, daemon, nobody... |
| awk -F'load average[s]*: ' | Extracts load average string | -F | 26 | 2.84 2.91 2.79 |
| sysctl -n hw.logicalcpu | Prints logical CPU cores | -n | 29 | 8 |
| df -h | Shows disk usage | -h | 65 | /dev/disk3s1s1 460Gi 12Gi 261Gi 5% / |
| ps aux \| grep ' Z' \| grep -v "grep" \| wc -l | Counts zombie processes | | 94 | 1 |


# Section C — Conditional Logic Walkthrough

## If block #1 — CPU load check
If statement checks whether the load average exceeds the number of CPU cores.
True-> prints "[WARNING] CPU" load is high and the warning counter increases by 1.
False-> print "CPU load is normal"
Trigger example:
If the system has 4 CPU cores, but the load average = 6.2
since 6.2 > 4
The condition becomes true, warning triggers. 

## If block #2 — Memory usage check
The first if statement checks whether Memory usage is greater than 80%.
True-> prints [WARNING] Memory usage is high" and warning counter increases by 1.
False-> prints "Memory usage is normal"
Trigger example: 
If the system has 8GB RAM, and 6.8GB is being used.
Memory usage = (6.8 / 8) = 85% > 80%.
warning triggers.
The second if statement checks whether the swap usage is greater than 50%.
True -> prints "[WARNING] Swap usage is high" and the warning counter increases by 1.
False -> prints "Swap usage is normal".
Trigger example:
If the system swap memory is 1024 MB, and 700 MB is being used, then:
Swap usage = (700 / 1024) × 100 ≈ 68% > 50%
The condition becomes true, warning triggers.
## If block #3 -Disk Health
The first 2 if statements are used to skip the special entries, because they can cause output errors.
If the name is "Filesystem", "devfs" or "map", the loop continues to the next line. 
I added the third if statement later while debugging to skip all entries containing ".app". 
The last if statement checks whether use_percent contains only integers and then compare it with 80. 
This prevents arithmetic errors when non-numeric values appear in the output.
Trigger example:
Trigger example:
If the value of use_percent is greater than 80, the script prints a warning message for low disk space.
 
## If block #4 - Process Health
The script checks whether the zombie process count is greater than 0;
True-> prints a warning message and the warning counter increases by1
False-> prints "No zombie processes"
Trigger example:
If the system contains 3 zombie processes, the zombie_count variable becomes 3, the warning condition becomes true.

## If block #5 - Health Summary
The if statement check whether the number of  warning is equal to 0.
True-> prints "All checks passed"
False-> prints "Number warning(s) found. Review the sections above"
Trigger example:
My computer detected 2 warnings during the health checks, so the condition became false and the script printed "2 warning(s) found. 
Review the sections above."
# Section D — Learning Log

##section 1 &section 2
Section 1 and 2 not very troublesome. I was trying to use the basic commands learned in our class to solve all probems.
The only unfamiliar "ifconfig" was given in the material,but the output was a bit different from I expected. So, I adjusted
the code a litte to fix the output.

##section 3
I was implementing section 3 to check the swap memory usage,then I got "./health_check.sh: line 83: 557.50: syntax error: 
invalid arithmetic operator (error token is ".50")"
Then I noticed a difference. The sample showed Swap: total = 2048 MB, used = 256 MB — integers with no decimal points. 
But my Mac produced total = 1024.00M, used = 557.50M. This two decimal caused the error. 
I tried to remove the output after the decimal point
using cut command and it worked. I found that Bash arithmetic $(( )) does not support floating-point numbers. 
When parsing command output that contains decimals, I must convert them to integers.

##section 4
I first ran the code given in the materials, but it didn't work well, as the script always showed "interger expression error". 
Then I used df -h to check the output and found that macOS used "capacity" instead of "Use%". So my original code red a different column.
To solve this problem,I changed cut command field. However，errors still appeared. And I noticed that "Filesystem","devfs","map auto_home"
didn't follow the normal disk format. The error might come from there!
Filesystem                                          Size    Used   Avail Capacity iused ifree %iused  Mounted on
/dev/disk3s1s1                                     460Gi    12Gi   261Gi     5%    455k  2.7G    0%   /
devfs                                              211Ki   211Ki     0Bi   100%     730     0  100%   /dev
/dev/disk3s6                                       460Gi   1.0Gi   261Gi     1%       1  2.7G    0%   /System/Volumes/VM
/dev/disk3s2                                       460Gi   8.2Gi   261Gi     4%    1.5k  2.7G    0%   /System/Volumes/Preboot
/dev/disk3s4                                       460Gi   4.4Mi   261Gi     1%      64  2.7G    0%   /System/Volumes/Update
/dev/disk2s2                                       500Mi   6.0Mi   483Mi     2%       1  4.9M    0%   /System/Volumes/xarts
/dev/disk2s1                                       500Mi   5.8Mi   483Mi     2%      31  4.9M    0%   /System/Volumes/iSCPreboot
/dev/disk2s3                                       500Mi   860Ki   483Mi     1%      65  4.9M    0%   /System/Volumes/Hardware
/dev/disk3s5                                       460Gi   177Gi   261Gi    41%    2.6M  2.7G    0%   /System/Volumes/Data
map auto_home                                        0Bi     0Bi     0Bi   100%       0     0     -   /System/Volumes/Data/home
These special entries caused problems when the script tried to compare non-numeric values with integers. I added if statement to skip these
special entries before checking the disk usage percentage.After debugging, I understood that shell scripts must be tested carefully on the target platform. 
Later I discovered another problem. Some macOS application mount paths contain spaces, such as "Visual Studio Code.app".
This caused the cut command to read the wrong field, and the script tried to compare values like "172Gi" with integers.
I added an extra if statement to skip lines containing ".app". 

##section 5
I try to use grep 'Z' | wc -l to count zombie processes, and the output was 1, but there was no zombie processes when I checked using ps aux.
Then I noticed that grep 'Z' itself was counted by wc -l. To solve this problem. I used grep -v "grep" to exclude grep from the output. 
I learned that when I used grep 'Z'to grep zombie processes, grep 'Z' would also be included and led to output error. 
This was an interesting discovery in this section. Outputs should be filtered carefully.

##section 6
I think section 6 was the easiest one among all six sections. I just used if statement to check whether the warning counter was equal to 0.If any warnings were
found, the script printed the total number of warnings. Otherwise, the script printed that the all checks passed.
(150+ words)
