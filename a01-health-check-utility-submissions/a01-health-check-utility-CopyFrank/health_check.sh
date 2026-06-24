#!/bin/bash

warnings=0

#Srction 1
echo "=== System Information ==="

echo "Hostname: $(hostname)"

if [ -f /etc/os-release ]; then
	os_info=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2 | tr -d '"')
else
    os_info=$(uname -s)
fi

echo "OS Name and Version: $os_info"

echo "Kernel Version: $(uname -r)"

echo "CPU Architeture: $(uname -m)"

uptime_info=$(uptime | awk -F'up |,' '{print $2}' | sed 's/^ *//')
echo "Uptime: $uptime_info"

user_count=$(who | wc -l)
echo "Logged-in User: $user_count"

echo "Network Interfaces:"
ip -o -4 addr show | awk '{print "  " $2 ": " $4}' | cut -d/ -f1

echo "User Accounts:"
cut -d: -f1 /etc/passwd | sed 's/^/  /'

#Section 2
echo "=== CPU Health ==="

#Load Average
load_1min=$(uptime | awk -F'load average:' '{print $2}' | cut -d, -f1 | tr -d ' ')
load_5min=$(uptime | awk -F'load average:' '{print $2}' | cut -d, -f2 | tr -d ' ')
load_15min=$(uptime | awk -F'load average:' '{print $2}' | cut -d, -f3 | tr -d ' ')

echo "Load Averages (1m, 5m, 15m): $load_1min, $load_5min, $load_15min"

#Logical CPU Cores
cpu_cores=$(nproc)
echo "Logical CPU Cores: $cpu_cores"

#Warning Logic
is_high=$(awk -v current_load="$load_1min" -v cores="$cpu_cores" 'BEGIN {print (current_load > cores) ? 1 : 0}')

if [ "$is_high" -eq 1 ]; then
	echo "[WARNING] CPU load is high (load: $load_1min, cores: $cpu_cores)"
	warnings=$((warnings + 1)) #Counter
else
	echo "CPU load is normal."
fi

#Top 5 Processes by CPU Usage
echo "Top 5 Processes by CPU Usage:"

#ps options: -e (all processes), -o (custom output format), --sort=-%cpu (highest first)
ps -e -o pid,%cpu,comm --sort=-%cpu | head -n 6 | awk '
NR==1 { print "  PID\t\tCPU%\tCOMMAND" }
NR>1  {
	cmd = $3
	for (i = 4; i <= NF; i++) {
		cmd = cmd " " $i
	}
	printf " %-10s\t%-6s\t%s\n", $1, $2, cmd
}'

#Section 3
echo "=== Memory Health ==="

#Parse RAM Metrics from free -m
ram_total=$(free -m | awk '/^Mem:/ {print $2}')
ram_used=$(free -m | awk '/^Mem:/ {print $3}')
ram_free=$(free -m | awk '/^Mem:/ {print $4}')

echo "Total RAM:  ${ram_total}MB"
echo "Used RAM:  ${ram_used}MB"
echo "Free RAM:  ${ram_free}MB"

#Calculate Memory Usage Percentage
ram_pct=$(awk -v used="$ram_used" -v total="$ram_total" 'BEGIN {printf "%.1f", (used/total)*100}')
echo "Memory Usage: ${ram_pct}%"

#Condition RAM Warning Logic
is_ram_high=$(awk -v pct="$ram_pct" 'BEGIN {print (pct > 80.0) ? 1 : 0}')
if [ "$is_ram_high" -eq 1 ]; then
	echo "[WARNING] Memory usage is high (${ram_pct}%)"
	warnings=$((warnings + 1)) #Counter
else
	echo "Memory usage is normal."
fi

#Swap Space Check
swap_total=$(free -m | awk '/^Swap:/ {print $2}')

if [ "$swap_total" -gt 0 ]; then
	swap_used=$(free -m | awk '/^Swap:/ {print $3}')
	echo "Total Swap: ${swap_total}MB"
	echo "Used Swap:  ${swap_used}MB"

	swap_pct=$(awk -v used="$swap_used" -v total="$swap_total" 'BEGIN {printf "%.1f", (used/total)*100}')
	is_swap_high=$(awk -v pct="$swap_pct" 'BEGIN {print (pct > 50.0) ? 1 : 0}')

	if [ "$is_swap_high" -eq 1 ]; then
		echo "[WARNING] Swap usage is high (${swap_pct}%)"
		warnings=$((warnings + 1)) #Counter
	fi
else
	echo "Swap Space: None configured on this machine."
fi

#Top 5 processes by Memory Usage
echo "Top 5 Processes by Memory Usage:"

ps -e -o pid,%mem,comm --sort=-%mem | head -n 6 | awk '
NR==1 { print "  PID\t\tMEM%\tCOMMAND" }
NR>1  {
	cmd = $3
	for (i = 4; i <= NF; i++) {
		cmd = cmd " " $i
		}
	printf " %-10s\t%-6s\t%s\n", $1, $2, cmd
	}'

#Section 4
echo "=== Disk Health==="

echo "Real Filesystems Overview:"
#Print a clean summary of real filesystems
df -h | grep -v -E '^temps|^devtmpfs|^udev|^loop' | awk '
NR==1 { print "  Filesystem\tSize\tUsed\tAvil\tUse%\tMounted on" }
NR>1 { printf "  %-12s\t%-5s\t%-5s\t%-5s\t%-5s\t%s\n.", $1, $2, $3, $4, $5, $6 }'

#Check each real filesystem usage inside a conditional loop
df -h | grep -v -E '^tmpfs|^devtmpfs|^udev|^loop' | tail -n +2 | while read -r line; do
	#Extract file we need
	fs_name=$(echo "$line" | awk '{print $1}')
	fs_pct=$(echo "$line" | awk '{print $5}')
	fs_mount=$(echo "$line" | awk '{print $6}')

	#Strip the trailing '%' sign from the usage percentage string
	fs_pct_num=${fs_pct%?}

	#Run our integer check to see if space exceeds 80%
	if [ "$fs_pct_num" -gt 80 ]; then
		echo "[WARNING] Disk space low on $fs_mount ($fs_pct)"
		warnings=$((warnings + 1)) #Counter
	else
		echo "Disk space on $fs_mount is normal ($fs_pct)."
	fi
done

#Section 5
echo "=== Process Health ==="

#Total Number of Running Processes
total_processes=$(ps ax | wc -l)
total_processes=$((total_processes - 1))
echo "Total Running Processes: $total_processes"

#Count Zombie Processes
# $8 ~ /^Z/ targets lines where the 8th column starts with a capital 'Z'
zombie_count=$(ps aux | awk '$8 ~ /^Z/' | wc -l)

#Conditional Warning Logic
if [ "$zombie_count" -gt 0 ]; then
	echo "[WARNING] $zombie_count zombie process(es) detected."
	warnings=$((warnings + 1)) #Counter
else
	echo "No zombie processes."
fi


#Section 6
echo "=== Health Summary ==="

#Check if counter variable is >= 0
if [ " $warnings" -gt 0 ]; then
	echo "$warnings warning(s) found, Review the sections above."
else
	echo "All checks passed."
fi

