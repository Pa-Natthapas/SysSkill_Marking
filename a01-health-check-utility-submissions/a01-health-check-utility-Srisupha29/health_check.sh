#!/bin/bash

warnings=0

echo "=== System Information ==="

HOSTNAME=$(hostname)
echo "Hostname:        $HOSTNAME"

OS=$(sw_vers -productName 2>/dev/null)
OS_VER=$(sw_vers -productVersion 2>/dev/null)
echo "OS:              $OS $OS_VER"

echo "Kernel:          $(uname -r)"
echo "Architecture:    $(uname -m)"

echo "Uptime:          $(uptime | awk -F'up ' '{print $2}' | awk -F',' '{print $1","$2}' | sed 's/^ *//')"

USER_COUNT=$(who | wc -l | tr -d ' ')
echo "Logged-in users: $USER_COUNT"

# IP address for MAC
echo "IP addresses:"
ifconfig | awk '
    /^[a-z]/ { iface=$1; sub(":","",iface) }
    /^[[:space:]]+inet / { print "  " iface ": " $2 }
'


ALL_USERS=$(cut -d: -f1 /etc/passwd)
USER_TOTAL=$(echo "$ALL_USERS" | wc -l | tr -d ' ')
echo "User accounts ($USER_TOTAL total):"
echo "$ALL_USERS" | tr '\n' ',' | sed 's/,/, /g' | sed 's/, $/\n/'

echo ""

echo "=== CPU Health ==="

# Getting raw uptime output and extracting load averages
LOAD_RAW=$(uptime | awk -F'load average[s]*: ' '{print $2}')

LOAD1=$(echo "$LOAD_RAW" | awk '{print $1}' | tr -d ',')
LOAD5=$(echo "$LOAD_RAW" | awk '{print $2}' | tr -d ',')
LOAD15=$(echo "$LOAD_RAW" | awk '{print $3}' | tr -d ',')

echo "Load average (1m / 5m / 15m): $LOAD1 / $LOAD5 / $LOAD15"

CORES=$(sysctl -n hw.logicalcpu)
echo "CPU cores: $CORES"

# Compare load to cores but since bash can't compare floats, we have to multiply by 100
LOAD1_INT=$(echo "$LOAD1" | awk '{printf "%d", $1 * 100}')
CORES_INT=$((CORES * 100))

if [ "$LOAD1_INT" -gt "$CORES_INT" ]; then
    echo "[WARNING] CPU load is high (load: $LOAD1, cores: $CORES)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi

echo ""
echo "Top 5 processes by CPU:"
printf "%-8s %-6s %s\n" "PID" "CPU%" "COMMAND"
ps aux -r | awk 'NR>1 {printf "%-8s %-6s %s\n", $2, $3, $11}' | head -5

echo ""

echo "=== Memory Health ==="

PAGE_SIZE=$(sysctl -n vm.pagesize)
TOTAL_BYTES=$(sysctl -n hw.memsize)
TOTAL_MB=$((TOTAL_BYTES / 1024 / 1024))

# vm_stat gives page counts, so stripping the trailing period from each number 
ACTIVE=$(vm_stat | awk '/Pages active/ {gsub("\\.",""); print $3}')
WIRED=$(vm_stat | awk '/Pages wired down/ {gsub("\\.",""); print $4}')

USED_MB=$(( (ACTIVE + WIRED) * PAGE_SIZE / 1024 / 1024 ))
FREE_MB=$((TOTAL_MB - USED_MB))

echo "Total:  $TOTAL_MB MB"
echo "Used:   $USED_MB MB"
echo "Free:   $FREE_MB MB"

# Using awk to calculate percentages since Bash cant do decimals, apparently
USAGE_PCT=$(awk "BEGIN {printf \"%.1f\", $USED_MB / $TOTAL_MB * 100}")
echo "Usage:  $USAGE_PCT%"

USAGE_INT=$(awk "BEGIN {printf \"%d\", $USED_MB / $TOTAL_MB * 100}")

if [ "$USAGE_INT" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($USAGE_PCT%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi

SWAP_RAW=$(sysctl vm.swapusage 2>/dev/null)
SWAP_TOTAL=$(echo "$SWAP_RAW" | awk '{print $4}' | tr -d 'M')
SWAP_USED=$(echo "$SWAP_RAW" | awk '{print $7}' | tr -d 'M')

if [ -z "$SWAP_TOTAL" ] || [ "$SWAP_TOTAL" = "0.00" ]; then
    echo "No swap in use, lol"
else
    echo "Swap: total = ${SWAP_TOTAL}MB, used = ${SWAP_USED}MB"
    SWAP_TOTAL_INT=$(awk "BEGIN {printf \"%d\", $SWAP_TOTAL}")
    SWAP_USED_INT=$(awk "BEGIN {printf \"%d\", $SWAP_USED}")
    if [ "$SWAP_USED_INT" -gt "$((SWAP_TOTAL_INT / 2))" ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is quiet normal. Yay!"
    fi
fi

echo ""
echo "Top 5 processes by memory:"
printf "%-8s %-6s %s\n" "PID" "MEM%" "COMMAND"
ps aux -m | awk 'NR>1 {printf "%-8s %-6s %s\n", $2, $4, $11}' | head -5

echo ""

echo "=== Disk Health ==="

# (piping creates a subshell where $warnings changes are lost)
DF_OUTPUT=$(df -h | grep '^/dev/')

echo "$DF_OUTPUT" | awk 'BEGIN {printf "%-16s %-6s %-6s %-6s %-10s %s\n", "Filesystem","Size","Used","Avail","Capacity","Mounted on"} {printf "%-16s %-6s %-6s %-6s %-10s %s\n", $1,$2,$3,$4,$5,$6}'

echo ""

# Loop using here-string which runs in current shell, so $warnings updates correctly
while read -r line; do
    echo "$line" | grep -q '^/dev/' || continue

    MOUNT=$(echo "$line" | awk '{print $6}')
    USE_RAW=$(echo "$line" | awk '{print $5}')
    USE_INT=$(echo "$USE_RAW" | tr -d '%')  

    if [ "$USE_INT" -gt 80 ]; then
        echo "[WARNING] Disk space low on $MOUNT ($USE_RAW)"
        warnings=$((warnings + 1))
    fi
done <<< "$DF_OUTPUT"
# pipe version will only cause the child copy to change, causing the loop to end when the changes vanish
#  <<< "$DF_OUTPUT" better to update warnings in real time (yay!)

echo ""

echo "=== Process Health ==="

# getting the total processes count
TOTAL_PROCS=$(ps aux | tail -n +2 | wc -l | tr -d ' ')
echo "Total processes: $TOTAL_PROCS"

# zombie count — field 8 is STAT column in ps aux
# using grep -v grep to exclude the grep process from counting itself
ZOMBIE_COUNT=$(ps aux | awk '$8 ~ /Z/' | grep -v grep | wc -l | tr -d ' ')

if [ "$ZOMBIE_COUNT" -gt 0 ]; then
    echo "[WARNING] $ZOMBIE_COUNT zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi

echo ""

echo "=== Health Summary ==="

if [ "$warnings" -eq 0 ]; then
    echo "All checks passed. Yay! :)"
else
    echo "$warnings warning(s) found. Review the sections above. No Yay! :("
fi
