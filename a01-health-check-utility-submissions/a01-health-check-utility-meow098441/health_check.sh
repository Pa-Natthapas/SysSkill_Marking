#!/bin/bash
warnings=0

echo "=== System Information ==="

echo "Hostname:        $(hostname)"
echo "OS:              $(uname -s) $(uname -r)"
echo "Kernel:          $(uname -r)"
echo "Architecture:    $(uname -m)"
echo "Uptime:          $(uptime -p)"
echo "Logged-in users: $(who | wc -l)"

echo "IP addresses:"
ip -o -4 addr | awk '{print "  " $2 ": " $4}' | sed 's|/.*||'

echo "User accounts:"
cut -d: -f1 /etc/passwd | tr '\n' ',' | sed 's/,$/\n/'


echo ""
echo "=== CPU Health ==="
LOAD=$(uptime | awk -F'load average: ' '{print $2}')
LOAD1=$(echo $LOAD | awk -F',' '{print $1}' | tr -d ' ')
LOAD5=$(echo $LOAD | awk -F',' '{print $2}' | tr -d ' ')
LOAD15=$(echo $LOAD | awk -F',' '{print $3}' | tr -d ' ')
echo "Load average (1m / 5m / 15m): $LOAD1 / $LOAD5 / $LOAD15"

CORES=$(nproc)
echo "CPU cores: $CORES"

LOAD1_INT=$(echo "$LOAD1" | awk '{printf "%d", $1 * 100}')
CORES_INT=$(echo "$CORES" | awk '{printf "%d", $1 * 100}')

if [ "$LOAD1_INT" -gt "$CORES_INT" ]; then
    echo "[WARNING] CPU load is high (load: $LOAD1, cores: $CORES)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi


echo ""
echo "Top 5 processes by CPU:"
printf "%-8s %-8s %s\n" "PID" "CPU%" "COMMAND"
ps aux --sort=-%cpu | awk 'NR>1 {printf "%-8s %-8s %s\n", $2, $3, $11}' | head -5
echo "My Vmware is too laggy atp, I tried every methods in google but none work, Duh"


echo ""
echo "=== Memory Health ==="

read total used free <<< $(free -m | awk 'NR==2 {print $2, $3, $4}')
MEM_PCT=$(awk "BEGIN {printf \"%.1f\", $used / $total * 100}")
echo "Total:  $total MB"
echo "Used:   $used MB"
echo "Free:   $free MB"
echo "Usage:  $MEM_PCT%"

MEM_PCT_INT=$(echo "$MEM_PCT" | awk '{printf "%d", $1}')
if [ "$MEM_PCT_INT" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($MEM_PCT%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi

SWAP_TOTAL=$(free -m | awk 'NR==3 {print $2}')
SWAP_USED=$(free -m  | awk 'NR==3 {print $3}')

if [ "$SWAP_TOTAL" -gt 0 ]; then

    SWAP_PCT=$(awk "BEGIN {printf \"%.1f\", $SWAP_USED / $SWAP_TOTAL * 100}")
     echo "Swap:   total = $SWAP_TOTAL MB, used = $SWAP_USED MB ($SWAP_PCT%)"

    SWAP_PCT_INT=$(echo "$SWAP_PCT" | awk '{printf "%d", $1}')

    if [ "$SWAP_PCT_INT" -gt 50 ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi

else
    echo "No swap in use"
fi

echo ""
echo "Top 5 processes by memory:"
printf "%-8s %-8s %s\n" "PID" "MEM%" "COMMAND"

ps aux --sort=-%mem |
    awk 'NR>1 {printf "%-8s %-8s %s\n", $2, $4, $11}' |

    head -5



echo ""
echo "=== Disk Health ==="

DF_OUTPUT=$(df -h | grep '^/dev/')
echo "$DF_OUTPUT"
echo ""

while read line; do
    USE_PCT=$(echo "$line" | awk '{print $5}' | tr -d '%')
    MOUNT=$(echo "$line" | awk '{print $6}')
    if [ "$USE_PCT" -gt 80 ]; then
        echo "[WARNING] Disk space low on $MOUNT ($USE_PCT% used)"
        warnings=$((warnings + 1))
    fi
done <<< "$DF_OUTPUT"

echo ""
echo "=== Process Health ==="


TOTAL_PROCS=$(ps aux | wc -l)
TOTAL_PROCS=$((TOTAL_PROCS - 1))
echo "Total processes: $TOTAL_PROCS"

ZOMBIES=$(ps aux | awk '$8 ~ /Z/' | wc -l)

if [ "$ZOMBIES" -gt 0 ]; then
    echo "[WARNING] $ZOMBIES zombie process(es) detected"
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
