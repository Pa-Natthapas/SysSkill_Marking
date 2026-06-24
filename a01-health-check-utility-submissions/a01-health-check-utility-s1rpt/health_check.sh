#!/bin/bash

count=0
hostName=$(hostname)
osName=$(sw_vers -productName)
osVers=$(sw_vers -productVersion)
kernelVers=$(uname -r)
cpuArc=$(uname -m)
upTime=$(uptime | cut -d',' -f1,2 | cut -d' ' -f4-)
_1min=$(uptime | awk '{print $(NF-2)}')
_5min=$(uptime | awk '{print $(NF-1)}')
_15min=$(uptime | awk '{print $(NF)}')
numUsers=$(who | wc -l | tr -d ' ')
IPs=$(ifconfig | awk '
    /^[a-z]/ { iface=$1; sub(":","",iface) }
    /^[[:space:]]+inet / { print iface ": " $2 }
')
userAcc=$(cut -d: -f1 /etc/passwd | grep -vE '^#|^$' | tr '\n' ", " | sed 's/,/, /g; s/, $//')
totalAcc=$(cut -d: -f1 /etc/passwd | grep -cvE '^#|^$')
cpuCore=$(sysctl -n hw.logicalcpu)
cpuUsage=$(ps aux -r | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $3, $11}' | sed -E 's|([^ ]+ +[^ ]+ +).*/|\1|' | head -5)

PAGE_SIZE=$(sysctl -n vm.pagesize)
TOTAL_BYTES=$(sysctl -n hw.memsize)
TOTAL_MB=$(( TOTAL_BYTES / 1024 / 1024 ))

ACTIVE=$(vm_stat | awk '/Pages active/ {gsub("\\.",""); print $3}')
WIRED=$(vm_stat | awk '/Pages wired down/ {gsub("\\.",""); print $4}')

USED_MB=$(( (ACTIVE + WIRED) * PAGE_SIZE / 1024 / 1024 ))
FREE_MB=$(( TOTAL_MB - USED_MB ))

USAGE=$(( USED_MB * 100 / TOTAL_MB ))
USAGE_PERCENT=$(awk -v used="$USED_MB" -v total="$TOTAL_MB" \
'BEGIN { printf "%.1f", used * 100 / total }')


SWAP_RAW=$(sysctl -n vm.swapusage)
SWAP=$(sysctl vm.swapusage | awk '{
    tot_str=$4; usd_str=$7; 
    tot_num=$4; usd_num=$7; 
    gsub(/M/, "", tot_num); gsub(/M/, "", usd_num); 
    
    if (tot_num > 0) {
        pct=(usd_num / tot_num) * 100;
        printf "total = %s  used = %s (%.1f%%)\n", tot_str, usd_str, pct
    } else {
        printf "total = %s  used = %s (0.0%%)\n", tot_str, usd_str
    }
}')
SWAP_TOTAL=$(echo "$SWAP_RAW" | awk '{print int($3)}')
SWAP_USED=$(echo "$SWAP_RAW" | awk '{print int($6)}')

SWAP_USED_PERCENT=$(( SWAP_USED * 100 / SWAP_TOTAL ))

memoryUsage=$(ps aux -m | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $4, $11}' | sed -E 's|([^ ]+ +[^ ]+ +).*/|\1|' | head -5)

dfOutput=$(df -h | grep -E '^/dev/disk|Filesystem' | awk '{print $1, $2, $3, $4, $5, $9 $10}')

totalProcess=$(ps aux | wc -l | tr -d ' ')
totalZombie=$(ps aux | awk '$8 ~ /Z/' | wc -l | tr -d ' ')

echo "=== System Information ==="
echo "Hostname: $hostName"
echo "OS: $osName, $osVers"
echo "Kernel: $kernelVers"
echo "Architecture: $cpuArc"
echo "Uptime: up $upTime"
echo "Logged-in users: $numUsers"
echo "IP addresses: 
$IPs"
echo "User accounts ($totalAcc total): $userAcc"

echo

echo "=== CPU Health ==="
echo "Load average (1m / 5m / 15m): $_1min / $_5min / $_15min"
echo "CPU cores: $cpuCore"

if [ "$_1min" \> "$cpuCore" ]; then
    ((count=count+1))
    echo "[WARNING] CPU load is high (load: $_1min, cores: $cpuCore)"
else
    echo "CPU load is normal"
fi

echo


echo "Top 5 processes by CPU:"
echo "PID CPU% COMMAND"
echo " $cpuUsage "

echo

echo "=== Memory Health ==="
echo "Total: $TOTAL_MB MB"
echo "Used: $USED_MB MB"
echo "Free: $FREE_MB MB"
echo "Usage: $USAGE_PERCENT%"

if [ "$USAGE" -gt 80 ]; then
    ((count=count+1))
    echo "[WARNING] Memory usage is high ($USAGE_PERCENT%)"
else echo "Memory usage is normal"
fi

echo "Swap: $SWAP"

if [ "$SWAP_USED_PERCENT" -gt 50 ]; then
    ((count=count+1))
    echo "[WARNING] Swap usage is high"
else echo "Swap usage is normal"
fi

echo

echo "Top 5 processes by memory:"
echo "PID MEM% COMMAND"
echo " $memoryUsage "

echo

echo "=== Disk Health ==="
echo "$dfOutput"

while read -r line; do
    capacity=$(echo "$line" | awk '{print $5}' | tr -d "%")
    mountpoint=$(echo "$line" | awk '{print $6}')
    
    if [ "$capacity" -gt 80 ]; then
        ((count=count+1))
        echo "[WARNING] Disk space low on $mountpoint ($capacity)"
    fi

done <<< "$(echo "$dfOutput" | tail -n +2)"

echo

echo "=== Process Health ==="
echo "Total processes: $totalProcess"

if [ "$totalZombie" -gt 0 ]; then
    ((count=count+$(totalZombie)))
    echo "[WARNING] $totalZombie zombie process(es) detected"
else echo "No zombie processes"
fi

echo

echo "=== Health Summary ==="
if [ $count -eq 0 ]; then
    echo "All checks passed."
elif [ $count -gt 0 ]; then
    echo "$count warning(s) found. Review the sections above."
fi

