#!/bin/bash

echo "=== SYSTEM INFORMATION ==="
warning_counter=0
echo "Hostname:	$(hostname)"
echo "OS:		$(sw_vers -productName) $(sw_vers -productVersion)"
echo "Kernel:		$(uname -r)"
echo "Architecture:	$(uname -m)"
utime=$(uptime)
echo "Uptime:           ${utime:7:21}00}"
echo "Number of logged in users:	$(who | wc -l)"
echo "IP Addresses:"
ifconfig | awk '
/^[a-zA-Z0-9]/ {
	interface = $1
}
/inet / && $1 == "inet" {
	print interface " 	" $2
}
'
count=$(grep -v '^#' /etc/passwd | cut -d: -f1 | wc -l | tr -d ' ')
echo "User Accounts ($count total):"
grep -v '^#' /etc/passwd | cut -d: -f1 | paste -sd, -
echo ""
echo "=== CPU HEALTH ==="
load_avg=$(uptime | awk -F'load averages: ' '{print $2}' | awk '{print $1 " / " $2 " / " $3}' )
echo "Load Average (1m / 5m / 15m): $load_avg"
echo "CPU Cores: $(sysctl -n hw.logicalcpu)"
onemincheck=$(echo "$load_avg" | awk '{print $1}')
cores=$(sysctl -n hw.logicalcpu)
if [ "$(echo "$onemincheck > $cores" | bc)" -eq 1  ]; then
	((warning_counter++))
	echo "[WARNING] CPU load is high (load: $onemincheck, cores: $(sysctl -n hw.logicalcpu))"
else
	echo "CPU load is normal"
fi
echo ""
echo "Top 5 Processes By CPU:"
echo "PID     CPU%   COMMAND"

top -l 2 -o cpu | awk '
/^PID[[:space:]]+/ {
    pid_header++
    next
}

pid_header == 2 && /^[[:space:]]*[0-9]+[[:space:]]+/ && count < 5 {
    printf "%5s   %5s   %s\n", $1, $3, $2
    count++
}'
echo ""
echo "=== MEMORY HEALTH ==="
total_bytes=$(sysctl -n hw.memsize)
total_mb=$((total_bytes / 1024 /1024))
echo "Total:	$total_mb MB"
page_size=$(sysctl -n vm.pagesize)
free_pages=$(vm_stat | awk '/Pages free/ {gsub("\\.", "", $3); print $3}')
free_mb=$((free_pages * page_size / 1024 / 1024))
used_mb=$((total_mb - $free_mb))
echo "Used:	$used_mb MB"
echo "Free:	$free_mb MB"
used_percent=$(awk "BEGIN {print $used_mb * 100 / $total_mb}")
echo "Usage:	$used_percent%"
if [[ "$used_percent" > 80 ]]; then
	exceeded_percent=$(awk "BEGIN {print $used_percent - 80}")
	((warning_counter++))
	echo "[WARNING] Memory usage is high ($exceeded_percent%)"
else
	echo "Memory usage is normal"
fi
total_swap=$(sysctl vm.swapusage | awk '{gsub(/[^0-9.]/, "", $4); sub(/\..*/, "", $4); print $4}')
swap_used=$(sysctl vm.swapusage | awk '{gsub(/[^0-9.]/, "", $7); sub(/\..*/, "", $7); print $7}')
swap_percent=$(($swap_used * 100 / $total_swap))
echo "Swap:	Total = $total_swap MB, Used = $swap_used MB ($swap_percent%)"
if [[ "$swap_percent" > 50 ]]; then
	((warning_counter++))
	echo "[WARNING] Swap usage is high"
else
	echo "Swap usage is normal"
fi
echo ""
echo "Top 5 processes by Memory:"
echo "PID     MEM    COMMAND"

top -l 1 -o mem -stats pid,mem,command | awk '
/^PID/ { start=1; next }

start == 1 && /^[[:space:]]*[0-9]+/ && count < 5 {
    printf "%5s   %6s   %s\n", $1, $2, $3
    count++
}'
echo ""
echo "=== DISK HEALTH ==="
df -h | awk '
NR == 1 {
    printf "%-25s %-8s %-8s %-8s %-8s %s\n", "Filesystem", "Size", "Used", "Avail", "Capacity", "Mounted on"
    next
}

$1 !~ /^(devfs|tmpfs|map)$/ {
    printf "%-25s %-8s %-8s %-8s %-8s %s\n", $1, $2, $3, $4, $5, $9
}'
echo ""
echo "=== PROCESS HEALTH ==="
total_processes=$(ps -ax | wc -l)
echo "Total Processes:	$total_processes"
ps aux | awk -v warning_counter="$warning_counter" '
NR==1 {
  for (i=1; i<=NF; i++) if ($i=="STAT") stat=i
  next
}
$stat ~ /^Z/ {count++}
END {
  if (count == 0)
    print "No zombie processes"
  else
	warning_counter++
    print "[WARNING] " count " zombie process(es) detected"
}
'
echo ""
echo "=== HEALTH SUMMARY ==="
if [ "$warning_counter" == 0 ]; then
	echo "All health checks passed"
else
	echo "$warning_counter warning(s) found. Review the sections above."
fi

