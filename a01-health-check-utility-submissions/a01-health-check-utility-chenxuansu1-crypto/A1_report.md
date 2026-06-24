
A1 Report: health_check.sh

Platform: "Ubuntu 24.04.4 LTS" on VirtualBox  and Windows 11

## Section A — How to Use the Script
1. How to make the script executable and run it
	`chmod +x health_check.sh` to run it.
	`./health_check.sh` to execute 
2. What each of the six output sections tells you and why it matters
    - Part 1: to show hostname, OS version, kernel, uptime, users, IPs, accounts.
    - Part 2: to show load averages, core count, top 5 CPU processes, high load warning.
    - Part 3：to show RAM/swap usage, high usage warning, top 5 memory processes.
    - Part 4: to shoe filesystem usage, low space warning.
    - Part 5: to show total processes, zombie count, zombie warning.
    - Part 6: to show the system recently
    - Part 7: to counts all warnings and prints a final status.
3. What each warning means in practice — under what real conditions would it fire?
	>[WARNING] CPU load is high (load: $load1, cores: $num_CPU)
		The meaning is the CPU overload in 1 min
		When the average load of CPU in 1 min over the num of CPU, it will show
	>[WARNING] Memory usage is high (X%)
		The Memory usage is not enough.
		When the usage of Memory is over 80%, it will show
	>[WARNING] Swap usage is high
		The swap usage too high.
		When the usage of swao is over 50%
	>[WARNING] Disk space low on $mount ($usage%)
		The disk space is running out
		When the disk space is over the 80%
	>[WARNING] $zobi_total zombie process(es) detected
		The child process has terminated, but the parent process did not reclaim its resources; the remaining process is marked as Z.
		At least 1 zombie process was exited
4. One concrete scenario in which you would actually use this script (not a hypothetical — describe a realistic situation from your life as a student or developer)
	When I feel my computer loaded quite slow, I may use it.

## Section B — Command Reference Table
| Command / tool| What it does | Key flag(s) you used | Line # in script | Sample output from your machine |
| hostname | Show system hostname | - | 5 | `scx-VirtualBox` |
| uname | Show system/kernel info | `-s -r -m` | 6-8 | `Linux 5.15.0 x86_64` |
| cat | Read file content | - | 6 | `PRETTY_NAME="Ubuntu 22.04"` |
| cut | Extract text by delimiter | `-d= -f2` | 6 | `Ubuntu 22.04 LTS` |
| uptime | Show uptime and load | - | 9,15 | `up 2:30, load average: 0.50` |
| who | List logged-in users | - | 10 | `scx tty2` |
| wc | Count lines | `-l` | 10,60,82 | `2` |
| ip | Show network info | `-o addr` | 12 | `enp0s3 192.168.1.100` |
| tr | Translate characters | `'\n' ','` `-s ' '` | 13,24,34,46 | Compresses spaces |
| grep | Search text | `-o -vE -q` | 16,46,54,82 | Matches patterns |
| sed | Text substitution | `s/load average://` | 16,52 | Cleans strings |
| free | Show memory usage | `-m` | 34,40 | `Mem: 4096M used 1500M` |
| ps | List processes | `aux` | 24,60,82 | `USER PID %CPU %MEM ...` |
| df | Show disk usage | `-h` | 46 | `/dev/sda1 20G used 15G 79%` |



## Section C — Conditional Logic Walkthrough


#if [ "$load1_int" -gt "$num_CPU" ]; then
#    echo "[WARNING] CPU load is high"
#    warnings=$((warnings + 1))
#else
#    echo "CPU load is normal"
#fi

This comapres the average load of CPU in 1 min with the number of CPU
True: "[WARNING] CPU load is high", and the number of warnings will add 1
False: "CPU load is normal"
If the The CPU is 4 cores, 1 minute load is over 5.

#if [ "$memory_usage" -gt 80 ];then
#   echo "[WARNING] Memory usage is high (X%)"
#    warnings=$((warnings + 1))
#else
#    echo "Memory usage is normal"
#fi

The condition is the usage of memory whether over 80%
True: "[WARNING] Memory usage is high (X%)", and the number of warnings will add 1
False: "Memory usage is normal"
The value can be 85

#if [ "$swap_usage" -gt 0 -a "$swap_usage" -lt 50 ];then 
#        echo "The total memory is $swap_total MB"
#        echo "The used memory is $swap_used MB"
#elif [ "$swap_usage" -gt 50 ];then
#        echo "[WARNING] Swap usage is high"
#        warnings=$((warnings + 1))
#fi

The condition is compares the usage swap over 0 and the usage of swap less than 50
True: "The total memory is $swap_total MB" and "The used memory is $swap_used MB"
False: "[WARNING] Swap usage is high", and the number of warnings will add 1
The value can be 20

#if [ "$zobi_total" -gt 0 ];then
#        echo "[WARNING] $zobi_total zombie process(es) detected"
#        warnings=$((warnings + 1))
#else
#        echo "No zombie processes"
#fi

The condition is the zombie at least 1 
True: "[WARNING] $zobi_total zombie process(es) detected", and the number of warnings will add 1
False: "No zombie processes"
The value can be 2

#if [ -n "$error" ];then
#        echo "Recent system errors:"
#        echo "$error"
#else
#        echo "There was no errors recently "
#fi

The condition there at least one error
True: "Recent system errors:" and "$error"
False: "There was no errors recently "
The value should have one error

#if [ "$warnings" -gt 0 ];then
#        echo "$warnings warning(s) found. Review the sections above."
#else
#        echo "There is nothing warnings in your computer."
#fi

The condition the number of waring at least have 1
True: "$warnings warning(s) found. Review the sections above."
False: "There is nothing warnings in your computer."
The value can be 1

#if echo "$line" | grep -q 'Filesystem*';then
#      continue
#fi

The condition is whether have file named filesystem
True: contiune the loop
False: Break
value have one Filesystem.

#        if [ "$usage" -gt  80 ];then
#                echo "[WARNING] Disk space low on $mount ($usage%)"
#                warnings=$((warnings + 1))
#        else
#                echo "The usage is $usage %"
#        fi

The condition is the usage of swap is over 80% or not.
True: "[WARNING] Disk space low on $mount ($usage%)" , and the number of warnings will add 1
False: "The usage is $usage %"
The value can be 88

##Section D — Learning Log
When I trying to test the warning account, I found that it can be added in the disk healh part, bbut in the final the numbber become 0.
I read the sild and search it. Originally，I combined the pipe and while together, which can produce another shell. hence, it can not workk.
Then, I split them. However, the output showed that no such file. I look the hint, then I change the < to <<<. It solved.
