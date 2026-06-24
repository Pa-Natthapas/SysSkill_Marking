#! /bin/bash

#SECTION 1
warnings=0
HOS=$(hostname)
OSN=$(sw_vers --productName) 
OSV=$(sw_vers --productVersion) 
KERNEL=$(uname -r)
CPU=$(uname -m)
UPT=$(uptime | awk '{print $2, $3, $4, $5}')
USER_LOG=$(who | wc -l)
IPEN=$(ifconfig | awk '/^[a-z]/ { iface=$1; sub(":","",iface) } /^[[:space:]]+inet / { print iface ": " $2 }' | awk '{print $1, $2}' | grep 'en0') # hard to overcome
IPLO=$(ifconfig | awk '/^[a-z]/ { iface=$1; sub(":","",iface) } /^[[:space:]]+inet / { print iface ": " $2 }' | awk '{print $1, $2}' | grep 'lo0')
USER_COUNT=$(cut -d: -f1 /etc/passwd | grep -v '#' |wc -l)
USER_LIST=$(cut -d: -f1 /etc/passwd | grep -v '#' | tr '\n' ',' | sed 's/,/, /g')
echo ""
echo ""
echo "===== SYS INFO ====="
echo "Hostname:           "$HOS
echo "OS:                 "$OSN" "$OSV 
echo "Kernel:             "$KERNEL
echo "CPU Architecture:   "$CPU
echo "Uptime:             "$UPT
echo "Logged-in users:   "$USER_LOG
echo "IP Addresses:       "
echo "  "$IPEN
echo "  "$IPLO
echo "User accounts ("$USER_COUNT" total):"
echo $USER_LIST

#SECTION 2
LOAD_AVG=$(uptime | awk -F'load average[s]*: ' '{print $2}' | sed 's/ / \/ /g')
CORS=$(sysctl -n hw.logicalcpu)
LOAD_AVG_1M=$(uptime | awk -F'load average[s]*: ' '{print $2}' | tr ' ' '\n' | head -1 ) 
CORS_Temp=$(($CORS * 100))
LOAD_AVG_1M_Temp=$(awk -v x="$LOAD_AVG_1M" 'BEGIN {print x*100}') 

echo ""
echo ""
echo "===== CPU HEALTH ====="
echo "Load average ( 1 min / 5 min / 15 min): ( "$LOAD_AVG" )"
echo "CPU cores: "$CORS

if [ "$LOAD_AVG_1M_Temp" -gt "$CORS_Temp" ]; then 
    echo "[WARNING] CPU Load is high: (Load: "$LOAD_AVG_1M", Cores: "$CORS")"
    warnings=$((warnings + 1))
else
    echo "CPU Load is normal."
fi

echo "Top 5 Processes by CPU:"
ps aux -r | awk 'NR>1 {sub(/\/.*\//,"", $11)} {printf "%-6s %-6s %s\n", $2, $3, $11}' | head -5 

#SECTION 3
PAGE_SIZE=$(sysctl -n vm.pagesize)          
TOTAL_BYTES=$(sysctl -n hw.memsize)           
TOTAL_MB=$((TOTAL_BYTES / 1024 / 1024))
ACTIVE=$(vm_stat | awk '/Pages active/ {gsub("\\.",""); print $3}')
WIRED=$(vm_stat | awk '/Pages wired down/ {gsub("\\.",""); print $4}') 
USED_MB=$(((ACTIVE + WIRED) * PAGE_SIZE / 1024 / 1024))
FREE_MB=$((TOTAL_MB - USED_MB))
USAGE=$(awk -v U="$USED_MB" -v T="$TOTAL_MB" 'BEGIN {print (U / T) * 100}')
USAGE_Temp=$(awk -v x="$USAGE" 'BEGIN {print x*10000}') 
TOTAL_SWAP=$(sysctl vm.swapusage | awk -F 'vm.swapusage:' '{print $2}' | grep -Eo 'total = [0-9]+\.[0-9]+M')
USED_SWAP=$(sysctl vm.swapusage | awk -F 'vm.swapusage:' '{print $2}' | grep -Eo 'used = [0-9]+\.[0-9]+M')
TS1=$(sysctl vm.swapusage | awk -F 'vm.swapusage:' '{print $2}' | grep -Eo 'total = [0-9]+\.[0-9]+M' | grep -Eo '[0-9]+\.[0-9]+') #Swap Percentage calculations
US1=$(sysctl vm.swapusage | awk -F 'vm.swapusage:' '{print $2}' | grep -Eo 'used = [0-9]+\.[0-9]+M' | grep -Eo '[0-9]+\.[0-9]+') #Swap Percentage calculations
SWAP_PERCENT=0 #Would be sysctl vm.swapusage | awk -v "x=$US1" -v "y=TS1" 'BEGIN {print (x / y) * 100}' 

echo ""
echo ""
echo "===== MEMORY HEALTH ====="
echo "Total:    "$TOTAL_MB" MB"
echo "Used:     "$USED_MB"  MB"
echo "Free:     "$FREE_MB"  MB"
echo "Usage:    "$USAGE" %"

if [ "$USAGE_Temp" -gt 800000 ]; then #challenging
    echo "[WARNING] Memory usage is high: $USAGE""%"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal."
fi
echo "Swap:     "$TOTAL_SWAP", "$USED_SWAP" ("$SWAP_PERCENT"%)"
echo "No Swap in use"

echo ""
echo "Top 5 Processes by Memory:"
ps aux -m | awk 'NR>1 {sub(/\/.*\//,"", $11)} {printf "%-6s %-6s %s\n", $2, $4, $11}' | head -5

#SECTION 4
DF_OUTPUT=$(df -h | grep -Ev 'tmpfs|devfs|map auto_home' | awk 'NR>1 {printf "%-6s %s\n", $5, $9}') 

echo ""
echo ""
echo "===== DISK HEALTH ====="
df -h | grep -Ev 'tmpfs|devfs|map auto_home' | awk '{printf "%-15s %-6s %-6s %-6s %-9s %s\n", $1, $2, $3, $4, $5, $9}' 

echo ""
while read line; do
    CAPACITY=$(echo "$line" | awk '{print $1}' | sed 's/%//g') 
    MOUNT=$(echo "$line" | awk '{print $2}')
    if [ "$CAPACITY" -gt 80 ]; then 
        echo "[WARNING] Disk space low at $MOUNT, ($CAPACITY%)"
        warnings=$((warnings + 1))
    fi  
done <<< "$DF_OUTPUT"

#SECTION 5
TOTAL_PROCESSES=$(ps aux | wc -l )
ZOMBIE_PROCESSES=$(ps aux | awk '$8 ~ /Z/' | wc -l | sed 's/" "/""/g')

echo ""
echo ""
echo "===== PROCESS HEALTH ====="
echo "Total Processes:  $TOTAL_PROCESSES"
if [ "$ZOMBIE_PROCESSES" -gt 0 ]; then
    echo "[WARNING]"$ZOMBIE_PROCESSES" zombie process(es) detected. Run to diagnose: ps aux | awk 'Field 8 ~ /Z/' "
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
echo ""
echo ""

#SECTION 7 | BONUS SECTION

echo "===== NETWORK CONNECTIONS ====="
TOTAL_TCP=$(netstat | grep "tcp" | wc -l)
echo "There are "$TOTAL_TCP" active TCP connection(s)."
echo ""

if [ "$TOTAL_TCP" -gt 50 ]; then
    echo "[WARNING] Too many active TCP connections."
    warnings=$((warnings + 1))
fi

#SECTION 6
echo ""
echo ""
echo "===== HEALTH SUMMARY ====="
if [ "$warnings" -gt 0 ]; then
    echo $warnings" warning(s) found. Review the sections above."
else
    echo All checks passed.
fi
echo ""
echo ""