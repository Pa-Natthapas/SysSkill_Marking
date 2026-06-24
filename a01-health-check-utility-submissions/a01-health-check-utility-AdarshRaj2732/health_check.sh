#!/bin/bash
# System Health Check Script - Working version for M4 Mac
EXIT_CODE=0

echo "=========================================="
echo "        SYSTEM HEALTH CHECK REPORT"
echo "=========================================="
echo ""

# Section 1: System Overview
echo "=== Section 1: System Overview ==="
echo "Hostname: $(scutil --get ComputerName)"
echo "Operating System: $(sw_vers -productName) $(sw_vers -productVersion)"
echo "Kernel: $(uname -r)"
UPTIME=$(uptime | awk -F 'up ' '{print $2}' | awk -F ',' '{print $1}')
echo "Uptime: $UPTIME"
echo ""

# Section 2: CPU & Load
echo "=== Section 2: CPU & Load ==="
echo "CPU Model: $(sysctl -n machdep.cpu.brand_string)"
echo "CPU Cores: $(sysctl -n hw.ncpu)"
LOAD=$(sysctl -n vm.loadavg | awk '{print $2" "$3" "$4}')
echo "Load Average (1, 5, 15 min): $LOAD"
echo ""

# Section 3: Memory Health
echo "=== Section 3: Memory Health ==="

# Get total memory in GB
MEM_TOTAL_GB=$(system_profiler SPHardwareDataType | grep "Memory:" | awk '{print $2}' | sed 's/GB//' 2>/dev/null)

# Get free memory in MB
MEM_FREE_MB=$(top -l 1 | grep PhysMem | awk '{print $6}' | sed 's/M//')

# Calculate used memory in GB
TOTAL_MB=$((MEM_TOTAL_GB * 1024))
USED_MB=$((TOTAL_MB - MEM_FREE_MB))
MEM_USED_GB=$((USED_MB / 1024))

# Calculate percentage
MEM_PERCENT=$((USED_MB * 100 / TOTAL_MB))

echo "Total RAM: ${MEM_TOTAL_GB} GB"
echo "Used RAM: ${MEM_USED_GB} GB"
echo "Free RAM: ${MEM_FREE_MB} MB"
echo "RAM Usage: ${MEM_PERCENT}%"

# Warning for high memory usage
if [ $MEM_PERCENT -gt 90 ]; then
    echo "[WARNING] Memory usage is at ${MEM_PERCENT}%"
    EXIT_CODE=1
fi

# Check swap usage
SWAP_USED=$(sysctl vm.swapusage 2>/dev/null | awk '{print $7}' | sed 's/M//' | cut -d. -f1)
if [ ! -z "$SWAP_USED" ] && [ "$SWAP_USED" != "0" ] && [ "$SWAP_USED" != "" ]; then
    echo "Swap Usage: ${SWAP_USED} MB"
    if [ "$SWAP_USED" -gt 1024 ] 2>/dev/null; then
        echo "[WARNING] High swap usage: ${SWAP_USED} MB"
        EXIT_CODE=1
    fi
else
    echo "Swap: Minimal or not in use"
fi

echo ""

# Section 4: Disk Health
echo "=== Section 4: Disk Health ==="

df -h | grep -v "devfs" | grep -v "map" | grep "^/" | while read line; do
    MOUNT=$(echo $line | awk '{print $9}')
    if [ -z "$MOUNT" ]; then
        MOUNT=$(echo $line | awk '{print $NF}')
    fi
    SIZE=$(echo $line | awk '{print $2}')
    USED=$(echo $line | awk '{print $3}')
    PERCENT=$(echo $line | awk '{print $5}')
    echo "$MOUNT: $USED used of $SIZE ($PERCENT free)"
    
    PERCENT_NUM=$(echo $PERCENT | sed 's/%//')
    if [ "$PERCENT_NUM" -gt 80 ] 2>/dev/null; then
        echo "[WARNING] $MOUNT is at $PERCENT capacity"
        EXIT_CODE=1
    fi
done
echo ""

# Section 5: Network Check
echo "=== Section 5: Network Check ==="

IP=$(ifconfig en0 2>/dev/null | grep "inet " | awk '{print $2}')
if [ -z "$IP" ]; then
    IP=$(ifconfig en1 2>/dev/null | grep "inet " | awk '{print $2}')
fi
echo "IP Address: ${IP:-Not connected}"

if ping -c 2 -t 2 8.8.8.8 > /dev/null 2>&1; then
    echo "Internet: Connected"
else
    echo "[WARNING] Cannot reach 8.8.8.8"
    EXIT_CODE=1
fi
echo ""

# Section 6: Process Check
echo "=== Section 6: Process Check ==="
echo "Top 5 CPU-consuming processes:"
ps -ax -o %cpu,comm -r | head -6 | tail -5 | awk '{printf "  %s%% - %s\n", $1, $2}'
echo ""
echo "Top 5 Memory-consuming processes:"
ps -ax -o %mem,comm -m | head -6 | tail -5 | awk '{printf "  %s%% - %s\n", $1, $2}'

echo ""
echo "=========================================="
exit $EXIT_CODE
