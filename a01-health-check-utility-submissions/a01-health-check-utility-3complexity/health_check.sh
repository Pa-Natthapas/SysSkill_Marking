#!/bin/bash
# Platform: Linux (Ubuntu 24.04)

warnings=0

# Section 1: System Info
echo "=== System Information ==="

HOSTNAME=$(hostname)
echo "Hostname:        $HOSTNAME"

OS_VERSION=$(grep -w "PRETTY_NAME" /etc/os-release | cut -d'"' -f2)
echo "OS:              $OS_VERSION"

KERNEL=$(uname -r)
echo "Kernel:          $KERNEL"

ARCH=$(uname -m)
echo "Architecture:    $ARCH"

UPTIME_STR=$(uptime -p)
echo "Uptime:          $UPTIME_STR"

LOGGED_IN=$(who | wc -l)
echo "Logged-in users: $LOGGED_IN"

echo "IP addresses:"
if command -v ip &>/dev/null; then
    ip -o -4 addr show | awk '{print $2 ": " $4}' | sed 's|/.*||' | while read -r line; do
        echo "  $line"
    done
elif command -v ifconfig &>/dev/null; then
    ifconfig | awk '
        /^[a-z]/ { iface=$1; sub(":","",iface) }
        /inet / { print "  " iface ": " $2 }
    '
else
    echo "  $(hostname -I | awk '{print "eth0: " $1}')"
fi

USER_LIST=$(cut -d: -f1 /etc/passwd)
USER_COUNT=$(echo "$USER_LIST" | wc -l)
echo "User accounts ($USER_COUNT total):"
echo "$USER_LIST" | tr '\n' ',' | sed 's/,$/\n/' | fold -s -w 70 | sed 's/^/  /'

echo ""

# Section 2: CPU Health
echo "=== CPU Health ==="

LOAD_RAW=$(uptime | awk -F'load average: ' '{print $2}')
LOAD_1=$(echo "$LOAD_RAW" | awk -F', ' '{print $1}')
LOAD_5=$(echo "$LOAD_RAW" | awk -F', ' '{print $2}')
LOAD_15=$(echo "$LOAD_RAW" | awk -F', ' '{print $3}')
echo "Load average (1m / 5m / 15m): $LOAD_1 / $LOAD_5 / $LOAD_15"

CPU_CORES=$(nproc)
echo "CPU cores: $CPU_CORES"

LOAD_INT=$(echo "$LOAD_1" | awk '{printf "%d", $1 * 100}')
CORE_INT=$((CPU_CORES * 100))

if [ "$LOAD_INT" -gt "$CORE_INT" ]; then
    echo "[WARNING] CPU load is high (load: $LOAD_1, cores: $CPU_CORES)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi

echo "Top 5 processes by CPU:"
printf "%-8s %-8s %s\n" "PID" "CPU%" "COMMAND"
ps aux --sort=-%cpu | awk 'NR>1 {printf "%-8s %-8s %s\n", $2, $3, $11}' | head -5

echo ""

# Section 3: Memory Health
echo "=== Memory Health ==="

FREE_OUTPUT=$(free -m)
TOTAL_MB=$(echo "$FREE_OUTPUT" | awk '/^Mem:/ {print $2}')
USED_MB=$(echo "$FREE_OUTPUT" | awk '/^Mem:/ {print $3}')
FREE_MB=$(echo "$FREE_OUTPUT" | awk '/^Mem:/ {print $4}')

echo "Total:  $TOTAL_MB MB"
echo "Used:   $USED_MB MB"
echo "Free:   $FREE_MB MB"

USAGE_PCT=$(awk "BEGIN {printf \"%.1f\", ($USED_MB / $TOTAL_MB) * 100}")
echo "Usage:  ${USAGE_PCT}%"

USAGE_INT=$(echo "$USAGE_PCT" | awk '{printf "%d", $1}')
if [ "$USAGE_INT" -gt 80 ]; then
    echo "[WARNING] Memory usage is high (${USAGE_PCT}%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi

SWAP_TOTAL=$(echo "$FREE_OUTPUT" | awk '/^Swap:/ {print $2}')
SWAP_USED=$(echo "$FREE_OUTPUT" | awk '/^Swap:/ {print $3}')

if [ "$SWAP_TOTAL" -gt 0 ] 2>/dev/null; then
    SWAP_PCT=$(awk "BEGIN {printf \"%.1f\", ($SWAP_USED / $SWAP_TOTAL) * 100}")
    echo "Swap:   total = $SWAP_TOTAL MB, used = $SWAP_USED MB (${SWAP_PCT}%)"
    SWAP_INT=$(echo "$SWAP_PCT" | awk '{printf "%d", $1}')
    if [ "$SWAP_INT" -gt 50 ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
else
    echo "No swap in use"
fi

echo "Top 5 processes by memory:"
printf "%-8s %-8s %s\n" "PID" "MEM%" "COMMAND"
ps aux --sort=-%mem | awk 'NR>1 {printf "%-8s %-8s %s\n", $2, $4, $11}' | head -5

echo ""

# Section 4: Disk Health
echo "=== Disk Health ==="

DF_OUTPUT=$(df -h | grep -vE "^(tmpfs|devtmpfs|udev|overlay|none|rclone)")

echo "$DF_OUTPUT"

DF_BODY=$(echo "$DF_OUTPUT" | tail -n +2)
while read -r filesystem size used avail usepct mounted rest; do
    DISK_INT=$(echo "$usepct" | sed 's/%//')
    if [ -n "$DISK_INT" ] && [ "$DISK_INT" -gt 80 ] 2>/dev/null; then
        echo "[WARNING] Disk space low on $mounted (${usepct})"
        warnings=$((warnings + 1))
    fi
done <<< "$DF_BODY"

echo ""

# Section 5: Process Health
echo "=== Process Health ==="

TOTAL_PROCS=$(ps aux | awk 'NR>1' | wc -l)
echo "Total processes: $TOTAL_PROCS"

ZOMBIE_COUNT=$(ps aux | awk '$8 ~ /^Z/' | grep -vc grep)

if [ "$ZOMBIE_COUNT" -gt 0 ]; then
    echo "[WARNING] $ZOMBIE_COUNT zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi

echo ""

# Section 7: Network Connections
echo "=== Network Connections ==="

if command -v ss &>/dev/null; then
    TCP_COUNT=$(ss -t state established 2>/dev/null | tail -n +2 | wc -l)
elif command -v netstat &>/dev/null; then
    TCP_COUNT=$(netstat -tn 2>/dev/null | awk '/^tcp/ && /ESTABLISHED/' | wc -l)
else
    TCP_COUNT=0
    echo "  (ss/netstat not available — skipping)"
fi

echo "Active TCP connections: $TCP_COUNT"

if [ "$TCP_COUNT" -gt 50 ]; then
    echo "[WARNING] High number of TCP connections ($TCP_COUNT)"
    warnings=$((warnings + 1))
else
    echo "TCP connection count is normal"
fi

echo ""

# Section 6: Health Summary
echo "=== Health Summary ==="

if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi
