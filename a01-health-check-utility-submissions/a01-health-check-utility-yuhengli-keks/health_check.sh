#!/bin/bash

warnings=0
echo ""
echo "=== System Information ==="

echo "Hostname: $(hostname)"
echo "OS: $(uname -s)"
echo "Kernel: $(uname -r)"
echo "CPU architecture: $(uname -m)"
echo "Uptime: $(uptime)"
echo "Number of logged-in users: $(who | wc -l)"

echo "IP addresses:"
ifconfig | awk '
/^[a-z]/ { iface=$1; sub(/:$/, "", iface) }
/^[[:space:]]+inet / { print "  " iface ": " $2 }
'

user_count=$(grep -v "^#" /etc/passwd | cut -d: -f1 | wc -l | sed 's/ //g')
user_list=$(grep -v "^#" /etc/passwd | cut -d: -f1 | tr '\n' ',' | sed 's/,/, /g')
echo "User accounts ($user_count total): $user_list"

echo ""
echo "=== CPU Health ==="

load_avg=$(uptime | awk -F'load average[s]*: ' '{print $2}')

echo "Load average (1m / 5m / 15m): $load_avg"

cpu_cores=$(sysctl -n hw.logicalcpu)

echo "CPU cores: $cpu_cores"

load_int=$(echo "$load_avg" | cut -d' ' -f1 | sed 's/\.//')

cores_int=$((cpu_cores*100))

if [ "$load_int" -gt "$cores_int" ]; then
   echo "[WARNING] CPU load is high (load: $load_int, cores: $cpu_cores)"
   warnings=$((warnings + 1))
else 
   echo "CPU load is normal"
fi

echo ""
echo "Top 5 processes by CPU:"
echo "PID    CPU%   COMMAND"
ps aux -r | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $3, $11}' | head -5


echo ""
echo "=== Memory Health ==="
PAGE_SIZE=$(sysctl -n vm.pagesize)
TOTAL_BYTES=$(sysctl -n hw.memsize)
TOTAL_MB=$(( TOTAL_BYTES / 1024 / 1024))
ACTIVE=$(vm_stat | awk '/Pages active/ {gsub("\\.",""); print $3}')
WIRED=$(vm_stat | awk '/Pages wired down/ {gsub("\\.",""); print $4}')
USED_MB=$(( (ACTIVE + WIRED) * PAGE_SIZE / 1024 / 1024 ))
FREE_MB=$(( TOTAL_MB - USED_MB ))
USED_PERCENT_INT=$(( USED_MB * 1000 / TOTAL_MB ))
USED_PERCENT=$(( USED_PERCENT_INT / 10 )).$(( USED_PERCENT_INT % 10 ))

echo "Total: ${TOTAL_MB} MB"
echo "Used: ${USED_MB} MB"
echo "Free: ${FREE_MB} MB"
echo "Usage: ${USED_PERCENT}%"

if [ $(( USED_MB * 100 / TOTAL_MB )) -gt 80 ]; then
   echo "[WARNING] Memory usage is high ($USED_PERCENT%)"
   warnings=$((warnings + 1))
else
   echo "Memory usage is normal!"
fi

echo ""
swap_info=$(sysctl vm.swapusage)
swap_total=$(echo "$swap_info" | grep "total" | cut -d'=' -f2 | cut -d' ' -f2)
swap_used=$(echo "$swap_info" | grep "used" | cut -d'=' -f3 | cut -d' ' -f2)

if [ "$swap_total" = "0.00M" ] || [ "$swap_total" = "0.00G" ]; then
    echo "No swap in use"
else
    swap_total_num=$(echo "$swap_total" | sed 's/[A-Za-z]//g' | cut -d. -f1)
    swap_used_num=$(echo "$swap_used" | sed 's/[A-Za-z]//g' | cut -d. -f1)
    swap_percent=$(( swap_used_num * 100 / swap_total_num ))
    echo "Swap: total = $swap_total, used = $swap_used ($swap_percent%)"
    
    if [ $swap_percent -gt 50 ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
fi
echo ""
echo "Top 5 processes by memory:"
echo "PID      MEM%  COMMAND"
ps aux -m | awk 'NR>1 {printf "%6s %6s %s\n", $2, $4, $11}' | head -5


echo ""
echo "=== Disk Health ==="

DF_OUTPUT=$(df -h)

echo "$DF_OUTPUT"

while read line; do
     first_col=$(echo "$line" | tr -s ' ' | cut -d' ' -f1)

     if [ "$first_col" = "Filesystem" ]; then
         continue
     fi

     if [ "$first_col" = "devfs" ] || [ "$first_col" = "map" ] || [ "$first_col" = "/Users" ]; then
         continue
     fi
     
     if echo "$line" | grep ".app" > /dev/null; then
         continue
     fi

     use_percent=$(echo "$line" | tr -s ' ' | cut -d' ' -f5 | sed 's/%//g')
     mount_point=$(echo "$line" | tr -s ' ' | cut -d' ' -f9)
     if echo "$use_percent" | grep '^[0-9][0-9]*$' > /dev/null; then
        if [ "$use_percent" -gt 80 ]; then
           echo "[WARNING] Disk space low on $mount_point (${use_percent}%)"
           warnings=$((warnings + 1))
        fi
     fi

done <<< "$DF_OUTPUT"



echo ""
echo "=== Process Health ==="

total_processes=$(ps aux | tail -n +2 | wc -l | sed 's/ //g')
echo "Total processes: $total_processes"

zombie_count=$(ps aux | grep ' Z' | grep -v "grep" | wc -l | sed 's/ //g')

if [ "$zombie_count" -gt 0 ]; then
    echo "[WARNING] $zombie_count zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi



echo ""
echo "=== Health Summary ==="

if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi
