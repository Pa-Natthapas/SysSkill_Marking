#!/bin/bash
warnings=0
echo "=== System Information ==="
HOSTNAME=$(hostname)
OS_NAME=$(sw_vers -productName)
OS_VERSION=$(sw_vers -productVersion)
KERNEL=$(uname -r)
ARCH=$(uname -m)
LOGGED_IN=$(who | wc -l | tr -d ' ')
UPTIME_STR=$(uptime | awk -F'up ' '{print $2}' | awk -F', [0-9]+ user' '{print $1}')
echo "Hostname: $HOSTNAME"
echo "OS: $OS_NAME $OS_VERSION"
echo "Kernel: $KERNEL"
echo "Architecure: $ARCH"
echo "Uptime: up $UPTIME_STR"
echo "Logged in user: $LOGGED_IN"
echo "IP addresses:"
ifconfig | awk '/^[a-z]/ { iface = $1; sub(":", "", iface) } /inet / { print "  " iface ": " $2 }'
USER_ACCOUNTS=$(cut -d: -f1 /etc/passwd)
USER_COUNT=$(echo "$USER_ACCOUNTS" | wc -l | tr -d ' ')
echo "User accounts $USER_COUNT total:"
echo "$USER_ACCOUNTS" | sed 's/^/  /'
echo ""
echo "=== CPU Health ==="
LOAD_RAW=$(uptime | awk -F'load averages: ' '{print $2}')
LOAD1=$(echo "$LOAD_RAW" | awk '{print $1}')
LOAD5=$(echo "$LOAD_RAW" | awk '{print $2}')
LOAD15=$(echo "$LOAD_RAW" | awk '{print $3}')
CORES=$(sysctl -n hw.logicalcpu)
echo "Load average (1m / 5m / 15m): $LOAD1 / $LOAD5 / $LOAD15"
echo "CPU cores: $CORES"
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
ACTIVE=$(vm_stat | awk '/Pages active:/ {gsub(/\./, ""); print $3}')
WIRED=$(vm_stat | awk '/Pages wired down:/ {gsub(/\./, ""); print $4}')
USED_MB=$(( (ACTIVE + WIRED) * PAGE_SIZE / 1024 / 1024 ))
FREE_MB=$((TOTAL_MB - USED_MB))
USAGE_PCT=$(echo "$USED_MB $TOTAL_MB" | awk '{printf "%.1f", ($1 / $2) * 100}')
USAGE_INT=$(echo "$USED_MB $TOTAL_MB" | awk '{printf "%d", ($1 / $2) * 100}')
echo "Total:  $TOTAL_MB MB"
echo "Used:   $USED_MB MB"
echo "Free:   $FREE_MB MB"
echo "Usage:  $USAGE_PCT%"
if [ "$USAGE_INT" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($USAGE_PCT%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi
SWAP_LINE=$(sysctl vm.swapusage)
SWAP_TOTAL=$(echo "$SWAP_LINE" | awk '{gsub(/M/, "", $4); print $4}')
SWAP_USED=$(echo "$SWAP_LINE" | awk '{gsub(/M/, "", $7); print $7}')
SWAP_TOTAL_INT=$(echo "$SWAP_TOTAL" | awk '{printf "%d", $1}')
echo ""
if [ "$SWAP_TOTAL_INT" -eq 0 ]; then
    echo "No swap in use"
else
    SWAP_PCT=$(echo "$SWAP_USED $SWAP_TOTAL" | awk '{printf "%d", ($1 / $2) * 100}')
    echo "Swap: total = ${SWAP_TOTAL}M, used = ${SWAP_USED}M (${SWAP_PCT}%)"
    if [ "$SWAP_PCT" -gt 50 ]; then
        echo "[WARNING] Swap usage is high (${SWAP_PCT}%)"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
fi
echo ""
echo "Top 5 processes by memory:"
printf "%-8s %-6s %s\n" "PID" "MEM%" "COMMAND"
ps aux -m | awk 'NR>1 {printf "%-8s %-6s %s\n", $2, $4, $11}' | head -5
echo ""
echo "=== Disk Health ==="
DF_OUTPUT=$(df -h | grep -Ev '^devfs|^map |^none')
echo "$DF_OUTPUT" | head -1
DF_DATA=$(echo "$DF_OUTPUT" | tail -n +2)
while IFS= read -r line; do
    [ -z "$line" ] && continue
    echo "$line"
    USE_PCT=$(echo "$line" | awk '{gsub(/%/, "", $5); print $5 + 0}')
    MOUNT=$(echo "$line" | awk '{print $NF}')
    if [ "$USE_PCT" -gt 80 ] 2>/dev/null; then
        echo "[WARNING] Disk space low on $MOUNT (${USE_PCT}%)"
        warnings=$((warnings + 1))
    fi
done <<< "$DF_DATA"
echo ""
echo "=== Process Health ==="
TOTAL_PROCS=$(ps aux | tail -n +2 | wc -l | tr -d ' ')
echo "Total processes: $TOTAL_PROCS"
ZOMBIE_COUNT=$(ps aux | awk '$8 ~ /^Z/' | wc -l | tr -d ' ')
if [ "$ZOMBIE_COUNT" -gt 0 ]; then
    echo "[WARNING] $ZOMBIE_COUNT zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
echo ""
echo "=== Network Connections ==="
TCP_COUNT=$(netstat -an 2>/dev/null | grep -c ESTABLISHED)
echo "Active TCP connections: $TCP_COUNT"
if [ "$TCP_COUNT" -gt 50 ]; then
    echo "[WARNING] High number of TCP connections ($TCP_COUNT)"
    warnings=$((warnings + 1))
else
    echo "TCP connection count is normal"
fi
echo ""
echo "=== Health Summary ==="
if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi
