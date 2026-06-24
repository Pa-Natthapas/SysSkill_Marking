#!/bin/bash

warnings=0
#################################################################
echo ""
echo "=== System Information ==="

echo "Hostname:		$(hostname)"

echo "OS:			$(sw_vers --productName) $(sw_vers --productVersion)"

echo "Kernel:			$(uname -r)"

echo "Architecture:		$(uname -m)"

ut="up $(uptime | awk -F'up ' '{print $2}' | awk -F', [0-9]+ users' '{print $1}')"
echo "Uptime:			$ut"

echo "Logged-in users: $(who | wc -l)"

echo "IP addresses:"
ifconfig | awk '
	/^[a-z]/ { iface=$1; sub(":","",iface) }
	/^[[:space:]]+inet / { print iface ": " $2 }
'

users=$(grep -v '^#' /etc/passwd | cut -d: -f1)
count=$(echo "$users" | wc -l | tr -d ' ')
echo "User accounts ($count total):"
echo "$users"

#####################################################################
echo ""
echo "=== CPU Health ==="

loads=$(uptime | awk -F'load averages: ' '{print $2}')

load1=$(echo "$loads" | awk '{print $1}')
load5=$(echo "$loads" | awk '{print $2}')
load15=$(echo "$loads" | awk '{print $3}')
echo "Load average (1m / 5m / 15m): $load1 / $load5 / $load15"

cores=$(sysctl -n hw.logicalcpu)
echo "CPU cores: $cores"

load_int=$(echo "$load1" | awk '{print int($1 * 100)}')
core_int=$((cores * 100))

if [ "$load_int" -gt "$core_int" ]
then
	echo "[WARNING] CPU load is high (load: $load1, cores: $cores)"
	warnings=$(( warnings + 1 ))
else 
	echo "CPU load is normal"
fi
echo ""

echo "Top 5 processes by CPU:"
printf "%-6s %-6s %s\n" "PID" "CPU%" "COMMAND"
ps aux -r | awk '
NR>1 {
	cmd=$NF
	sub(".*/", "", cmd) 
	printf "%-6s %-6s %s\n", $2, $3, cmd
}' | head -5

#####################################################################
echo ""
echo "=== Memory Health ==="

#FREE MEMORY CALCULATION

#pagesize calculation first
page_size=$(sysctl -n vm.pagesize)

#total memory I have in mb
total_bytes=$(sysctl -n hw.memsize)
total_mb=$(( total_bytes / 1024 / 1024 ))

#active pages 
active=$(vm_stat | awk '/Pages active/ {
	gsub("\\.","",$3)
	print $3
}')

#wired pages
wired=$(vm_stat | awk '/Pages wired down/ {
	gsub("\\.","",$4)
	print $4
}')

#calculating the mb using and then mb thats free)
used_mb=$(( (active + wired) * page_size / 1024 / 1024 ))
free_mb=$(( total_mb - used_mb ))

#calculating the usage percentage
usage=$(awk "BEGIN {
	printf \"%.1f\", ($used_mb / $total_mb) * 100
}")

#finally printing
printf "%-10s %s MB\n" "Total:" "$total_mb"
printf "%-10s %s MB\n" "Used:" "$used_mb"
printf "%-10s %s MB\n" "Free:" "$free_mb"
printf "%-10s %s%%\n" "Usage:" "$usage"

#warning check
usage_int=$(echo "$usage" | awk '{print int($1)}')

if [ "$usage_int" -gt 80 ]
then
	echo "[WARNING] Memory usage is high ($usage%)"
	warnings=$(( warnings + 1 ))
else
	echo "Memory usage is normal"
fi
echo ""

#SWAP USAGE
swap_total=$(sysctl vm.swapusage | awk '{print $4}' | sed 's/M//')
swap_used=$(sysctl vm.swapusage | awk '{print $7}' | sed 's/M//')
swap_total_int=$(printf "%.0f" "$swap_total")

if [ "$swap_total_int" -gt 0 ]
then 
	swap_percent=$(awk "BEGIN {printf \"%.1f\", ($swap_used/$swap_total) * 100}")
	swap_percent_int=$(printf "%.0f" "$swap_percent")
	
	echo "Swap: total = ${swap_total} MB, used = ${swap_used} MB (${swap_percent}%)"
	
	if [ "$swap_percent_int" -gt 50 ]
	then 
		echo "[WARNING] Swap usage is high"
		warnings=$(( warnings + 1 ))
	else 
		echo "Swap usage is normal"
	fi
else
	echo "No swap in use"
fi
echo ""


echo "Top 5 processes by memory:"
printf "%-6s %-6s %s\n" "PID" "MEM%" "COMMAND"
 
ps aux -m | awk '
NR>1 {
	cmd=$11
	sub(".*/", "", cmd)
	printf "%-6s %-6s %s\n", $2, $4, cmd
}' | head -5
echo ""

######################################################################
echo "=== Disk Health ==="

df_output=$(df -h | grep -v '^devfs') #without this grep my mac shows up a lot of devf filesystems and warning pops up

echo "$df_output"
echo ""

while read line
do
	usep=$(echo "$line" | awk '{print $5}')
	if [[ "$usep" == *% ]]
	then
		percent=$(echo "$usep" | sed 's/%//')
		mount=$(echo "$line" | awk '{print $9}') #mount is on 9th column
		
		if [ "$percent" -gt 80 ]
		then 
			echo "[WARNING] Disk space low on $mount ($usep)"
			warnings=$(( warnings + 1 ))
		fi
	fi
done <<< "$(echo "$df_output" | tail -n +2)"
echo ""

##########################################################################
echo "=== Process Health ==="

#this is initial total processes
total_processes=$(ps aux | wc -l)

#as mentioned in hint, we have to subtract one from total processes so that we get rid of the header
total_processes=$(( total_processes - 1 ))

echo "Total processes: $total_processes"

#count the zombies
zombies=$(ps aux | awk '$8 ~ /Z/' | wc -l)

if [ "$zombies" -gt 0 ]
then 
	echo "[WARNING] $zombies zombie process(es) detected"
	warnings=$(( warnings + 1 ))
else
	echo "No zombie processes"
fi
echo ""

#########################################################################
echo "=== Health Summary ==="

if [ "$warnings" -eq 0 ]
then
	echo "All checks passed."
else
	echo "$warnings warning(s) found. Review the sections above."
fi
echo ""
##########################################################################
echo "=== Recent System Errors ==="

errors=$(log show --last 12h --style compact 2>/dev/null | grep "error" | tail -5)

if [ -n "$errors" ]
then
	echo "$errors"
else
	echo "No recent errors found."
fi

echo ""
####################################################################### 
