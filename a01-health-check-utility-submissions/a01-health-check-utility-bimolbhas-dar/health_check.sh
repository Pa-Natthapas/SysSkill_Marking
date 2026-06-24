#!/bin/bash

warnings_for_sec6=0

# section 1

echo "=== System Information ==="
echo "Hostname:          $(hostname)"
echo "OS:                $(sw_vers -ProductName) $(sw_vers -ProductVersion)"
echo "Kernel:            $(uname -r)"
echo "Architecture:      $(uname -m)"
echo "Uptime:            $(uptime | cut -d ',' -f 1,2 | sed 's/.*up/up/')"
echo "Logged-in users:   $(who | wc -l | tr -d ' ')"

candidate=$(ifconfig | grep -E '^[a-z0-9]+:|inet ' | grep -v 'inet6')
echo "IP addresses:"

current_name=""
current_ip=""

while read -r line; do
    if [[ $line == *":"* ]]; then
        current_name=$(echo "$line" | cut -d: -f1)
    fi

    if [[ $line == *"inet "* ]]; then
        current_ip=$(echo "$line" | tr -s ' ' | awk '{print $2}')
        echo "$current_name: $current_ip"
    fi

done <<<"$candidate"

echo " "
userList=$(grep -v '^#' /etc/passwd | grep . | cut -d: -f1) 
count=$(echo "$userList" | wc -l | tr -d ' ')
echo "User accounts ($count total):"

echo "$userList" |  while read -r username; do
    echo "$username"
done
echo " "
#Section 2

echo "=== CPU Health ==="
part2=$(uptime | awk -F 'load averages:' '{print $2}'| tr -s ' '| sed 's/^ //')
one=$(echo "$part2" | cut -d ' '  -f1)
five=$(echo "$part2" | cut -d ' ' -f2)
fifteen=$(echo "$part2" | cut -d ' ' -f3)

#2.1
echo "Load average (1m / 5m / 15m): $one / $five / $fifteen"
#2.2
cpuCore=$(sysctl -n hw.logicalcpu)
echo "CPU cores: $cpuCore"
#2.3
if (( $(echo "$one > $cpuCore" | bc -l) )); then
	echo "[WARNING] CPU load is high (load: $one, cores: $cpuCore)"
	warnings_for_sec6=$((warnings_for_sec6 + 1))
else
	echo "CPU load is normal" 
fi

#2.4
echo "Top 5 processes by CPU:"
ps -a -r -c -o pid,%cpu,command | head -n 6

echo " "
#section 3

echo "=== Memory Health ==="
rawData=$(top -l 1 | grep "PhysMem") 
usedStr=$(echo $rawData | awk '{print $2}')
unUsedStr=$(echo $rawData | awk '{print $8}')
total=$(sysctl -n hw.memsize | awk '{print $1 / 1024 / 1024 / 1024 "GB"}')

usedNum=$(echo "$usedStr" | sed 's/[^0-9]//g')
usedUnit=$(echo "$usedStr" | sed 's/[0-9]//g')
totalNum=$(echo "$total" | sed 's/[^0-9]//g')

if [[ "$usedUnit" == "M" ]]; then
	usedGB=$(echo "scale=1; $usedNum / 1024" | bc)
else
	usedGB=$usedNum
fi

#3.1	
echo "Total:   $total"
echo "Used:    $usedStr"
echo "Free:    $unUsedStr"

#3.2
usage=$(echo "scale=1; ($usedGB / $totalNum) * 100" | bc)
echo "Usage:   $usage%"

#3.3
usageInt=$(echo "$usage" | cut -d. -f1)
if [ "$usageInt" -gt 80 ]; then
	echo "[WARNING] usage is high ($usage%)"
	warnings_for_sec6=$((warnings_for_sec6 + 1))
else
	echo "Memory usage is normal"
fi

#3.4
rawSwap=$(sysctl vm.swapusage)
swapT=$(echo "$rawSwap" | awk '{print $4}' | sed 's/[^0-9.]//g')
Tunit=$(echo "$rawSwap" | awk '{print $4}' | sed 's/[0-9.]//g')

swapU=$(echo "$rawSwap" | awk '{print $7}' | sed 's/[^0-9.]//g')
Uunit=$(echo "$rawSwap" | awk '{print $7}' | sed 's/[0-9.]//g')

if (( $(echo "$swapT > 0" | bc -l) )); then
	percent=$(echo "scale=1; ($swapU / $swapT) * 100" | bc)
	echo "Swap: total = $swapT $Tunit, used = $swapU $Uunit ($percent%)"

	if (( $(echo "$percent > 50" | bc -l) )); then
        	echo "[WARNING] Swap usage is high"
		warnings_for_sec6=$((warnings_for_sec6 + 1))		
    	else
        	echo "Swap usage is normal"
    	fi
fi

#3.5
echo " "
echo "Top 5 processes by memory:"
ps -a -m -c -o pid,%mem,command | head -n 6 

echo " "

# Section4

echo "=== Disk Health ==="
df -h | head -n 1
data=$(df -h | grep "^/dev/disk")
while read -r line; do
	echo "$line"
	
	usage=$(echo "$line" | awk '{print $5}')
	mountPoint=$(echo "$line" | awk '{print $9}')
	
	usageNum=$(echo "$usage" | sed 's/%//g')
	if [ "$usageNum" -gt 80 ]; then
		echo "[WARNING] Disk space low on $mountPoint ($usage)"
		warnings_for_sec6=$((warnings_for_sec6 + 1))
	fi
done <<<"$data"

echo " "

#Section5

echo "=== Process Health ==="
#5.1
echo "Total processes: $(ps -A | wc -l)"

#5.2
count=$(ps aux | awk '$8 ~ /Z/' | wc -l)
#5.3
if [ "$count" -gt 0 ]; then
	if [ "$count" -eq 1 ]; then
		echo "[WARNING] 1 zombie process detected"	
		warnings_for_sec6=$((warnings_for_sec6 + 1))
	else
		echo "[WARNING] $count zombie processes detected"
		warnings_for_sec6=$((warnings_for_sec6 + 1))
	fi
else
	echo "No zombie processes"
fi
echo " "

#section6 
echo "=== Health Summary ==="
if [ "$warnings_for_sec6" -eq 0 ]; then
	echo "All checks passed."
else
	if [ "$warnings_for_sec6" -eq 1 ]; then
		echo "$warnings_for_sec6 warning found. Review the sections above."
	else
		echo "$warnings_for_sec6 warnings found. Review the sections above."
	fi
fi


		
