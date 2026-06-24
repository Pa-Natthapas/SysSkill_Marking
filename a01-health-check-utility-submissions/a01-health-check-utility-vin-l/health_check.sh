#!/bin/bash  

warnings=0

###### SECTION 1 --- SYSTEM INFORMATION ######


# get the fields as variables
hostName=$(hostname)
os=$(sw_vers | cut -d: -f2 | head -n 2 | sed 's/[[:space:]]//g' | tr "\n" " ")
kernel=$(uname -r)
cpu=$(uname -m)
uptime=$(uptime | awk -F'up |, [0-9]+ users?' '{print $2}')
userNum=$(who | wc -l | sed 's/[[:space:]]//g')
ip=$(ifconfig | awk '/^[a-z0-9]+:/ { iface = $1; sub(":","",iface) } /^[[:space:]]+inet / { print "  " iface ": " $2 }')
users=$(cut -d: -f1 /etc/passwd | grep -v "^#" | tr '\n' ',' | sed 's/,/, /g' | sed 's/, $//')
userTotal=$(cut -d: -f1 /etc/passwd | grep -v "^#" | wc -l | sed 's/[[:space:]]//g'
)


# printing
printf "=== System Information ===\n"
printf "%-18s %-10s\n" "Hostname:" "$hostName"
printf "%-18s %-10s\n" "OS:" "$os"
printf "%-18s %-10s\n" "Kernel:" "$kernel"
printf "%-18s %-10s\n" "Architecture:" "$cpu"
printf "%-18s %-10s\n" "Uptime:" "$uptime"
printf "%-18s %-10s\n" "Logged-in users:" "$userNum"
printf "IP addresses:\n"
printf "%s\n" "$ip"
printf "User accounts ($userTotal total): \n"
printf "%s\n" "$users" | fold -s | sed 's/^/  /'
printf "\n"


###### SECTION 2 --- CPU HEALTH #####


# get variables
loadAvg=$(uptime |  awk -F'average[s]?: ' '{print $2}' | sed 's/ / \/ /g')
cpuCore=$(sysctl -n hw.logicalcpu)
oneMin=$(echo "$loadAvg" | cut -d' ' -f1 )
oneMin_int=$(echo "$loadAvg" | cut -d' ' -f1 | awk '{ print $1 * 100 }')
processes=$(ps aux -r | awk 'NR>1 { cmd=$11; sub(".*/", "", cmd); printf "%-6s %-6s %s\n", $2, $3, cmd}' | head -5)


# printing
printf "=== CPU Health ===\n"
printf "Load average (1m / 5m / 15m): %s\n" "$loadAvg"
printf "CPU cores: %d\n" "$cpuCore"

if [ "$oneMin_int" -gt $((cpuCore*100)) ]; then
	printf "[WARNING] CPU load is high (load: %s, cores: %s)\n\n" "$oneMin" "$cpuCore"
	warnings=$((warnings + 1))
else
	printf "CPU load is normal\n\n"
fi

printf "Top 5 processes by CPU:\n"
printf "%-6s %-6s %s\n" "PID" "CPU%" "COMMAND"
printf "%s\n\n" "$processes"


###### SECTION 3 --- MEMORY HEALTH #####


# variables

# memory
PAGE_SIZE=$(sysctl -n vm.pagesize)
TOTAL_BYTES=$(sysctl -n hw.memsize)

mem_total=$((TOTAL_BYTES / 1024 / 1024))

ACTIVE=$(vm_stat | awk '/Pages active:/ {sub(/\./,""); print $3}')
WIRED=$(vm_stat | awk '/Pages wired down:/ {sub(/\./,""); print $4}')

mem_used=$(( (ACTIVE + WIRED) * PAGE_SIZE / 1024 / 1024 ))
mem_free=$((mem_total - mem_used))
mem_usage=$(awk "BEGIN { printf \"%.1f\", ($mem_used * 100) / $mem_total }")
mem_usage_int=$(echo $mem_usage | awk '{ print $1 * 100 }')

mem_processes=$(ps aux -m | awk 'NR>1 { cmd=$11; sub(".*/", "", cmd); printf "%-6s %-6s %s\n", $2, $4, cmd}' | head -5)

# swap
swap_total=$(sysctl vm.swapusage | awk '{sub(/\..*M/,"",$4);  print $4}')
swap_used=$(sysctl vm.swapusage | awk '{sub(/\..*M/,"",$7);  print $7}')

if [ "$swap_total" -ne 0 ]; then 
	swap_usage=$(awk "BEGIN { printf \"%.1f\", ($swap_used * 100) / $swap_total }")
	swap_usage_int=$(echo $swap_usage | awk '{ print $1 * 100}')
fi


# printing
printf "=== Memory Health ===\n"
printf "%-8s %-s MB\n" "Total:" "$mem_total"
printf "%-8s %-s MB\n" "Used:" "$mem_used"
printf "%-8s %-s MB\n" "Free:" "$mem_free"
printf "%-8s %-s%%\n" "Usage:" "$mem_usage"

if [ "$mem_usage_int" -gt 8000 ]; then
	printf "[WARNING] Memory usage is high (%s%%)\n" "$mem_usage"
	warnings=$((warnings +1))
else
	printf "Memory usage is normal\n"
fi

# swap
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

printf "\n"

# memory processes
printf "Top 5 processes by memory:\n"
printf "%-6s %-6s %s\n" "PID" "MEM%" "COMMAND"
printf "%s\n\n" "$mem_processes"


###### SECTION 4 --- DISK HEALTH #####


# variables
disk_space=$(df -h | grep -Ev "^devfs|map" | awk '{ print $1, $2, $3, $4, $5, $9 }' | column -t)
clean_df=$(df -h | grep -Ev "^devfs|map" | awk 'NR>1')


# printing
printf "=== Disk Health ===\n"
printf "%s\n" "$disk_space"

while read line; do

	# set up
	mountpoint=$(echo "$line" | awk '{ print $9 }')
	use=$(echo "$line" | awk '{ sub("%", "", $5); print $5 }')

	# conditional
	if [ "$use" -gt 80 ]; then
		printf "[WARNING] Disk space low on %s (%d%%)\n" "$mountpoint" "$use"
		warnings=$((warnings +1))
	fi

done <<< "$clean_df"

printf "\n"


###### SECTION 5 --- PROCESS HEALTH #####


# variables
total_p=$(( $(ps aux | wc -l | tr -d ' ') - 1 ))
zombie=$(ps aux | awk '$8 ~ /Z/' | wc -l | tr -d ' ')


# printing
printf "=== Process Health ===\n"
printf "Total processes: %s\n" "$total_p"

if [ "$zombie" -ne "0" ];then
	printf "[WARNING] %d zombie process(es) detected.\n\n" "$zombie"
	warnings=$((warnings +1))
else
	printf "No zombie processes\n\n"
fi


###### SECTION 7 --- BONUS #####

tcp=$(netstat -an | grep -E '^tcp' | wc -l | tr -d ' ')

printf "=== Network Health ===\n"
printf "Total Active TCP Connections: %s\n" "$tcp"

if [ "$tcp" -gt 50 ]; then
	printf "[WARNING] High number of TCP connections\n"
	warnings=$((warnings + 1))
fi

printf "\n"


###### SECTION 6 --- HEALTH SUMMARY #####

printf "=== Health Summary ===\n"

if [ "$warnings" -gt 0 ]; then
	printf "%d warning(s) found. Review the sections above.\n" "$warnings"
else
	printf "All checks passed.\n"
fi
