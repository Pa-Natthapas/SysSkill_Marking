#!/bin/bash

warnings=0

# =============================================================
# SECTION 1 — SYSTEM INFORMATION
# =============================================================
echo "=== System Information ==="

# Store basic system identity info
hostname=$(hostname)
os_type=$(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')
kernel_ver=$(uname -r)
archit=$(uname -m)
uptime_val=$(uptime -p)
logged_users=$(who | wc -l)

echo "Hostname:        ${hostname}"
echo "OS:              ${os_type}"
echo "Kernel:          ${kernel_ver}"
echo "Architecture:    ${archit}"
echo "Uptime:          ${uptime_val}"
echo "Logged-in users: ${logged_users}"

# Print IP address for each network interface
echo "IP addresses:"
ip -o -4 addr | awk '!seen[$2]++ {print "  " $2 ": " $4}' | sed 's|/.*||'

# Get all user accounts from /etc/passwd
user_list=$(cut -d: -f1 /etc/passwd | tr '\n' ',' | sed 's/,$//' | sed 's/,/, /g')
user_count=$(cut -d: -f1 /etc/passwd | wc -l)
echo "User accounts (${user_count} total):"
echo "  ${user_list}" | fold -s -w 72 | sed '2,$s/^/  /'

echo ""

# =============================================================
# SECTION 2 — CPU HEALTH
# =============================================================
echo "=== CPU Health ==="

# Extract load averages from uptime output
load_raw=$(uptime | awk -F'load average: ' '{print $2}')
load1=$(echo "${load_raw}" | awk -F'[, ]+' '{print $1}')
load5=$(echo "${load_raw}" | awk -F'[, ]+' '{print $2}')
load15=$(echo "${load_raw}" | awk -F'[, ]+' '{print $3}')
cores=$(nproc)

echo "Load average (1m / 5m / 15m): ${load1} / ${load5} / ${load15}"
echo "CPU cores: ${cores}"

# Bash can't compare floats so multiply by 100 to get integers
load1_int=$(echo "${load1}" | awk '{printf "%d", $1 * 100}')
cores_int=$((cores * 100))

# Warn if load exceeds core count
if [ "${load1_int}" -gt "${cores_int}" ]; then
    echo "[WARNING] CPU load is high (load: ${load1}, cores: ${cores})"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi

echo ""
echo "Top 5 processes by CPU:"
printf "%-8s %-6s %s\n" "PID" "CPU%" "COMMAND"
ps aux --sort=-%cpu | awk 'NR>1 {printf "%-8s %-6s %s\n", $2, $3, $11}' | head -5

echo ""

# =============================================================
# SECTION 3 — MEMORY HEALTH
# =============================================================
echo "=== Memory Health ==="

# Get memory stats in MB using free
total_mem=$(free -m | awk '/^Mem:/ {print $2}')
used_mem=$(free -m | awk '/^Mem:/ {print $3}')
free_mem=$(free -m | awk '/^Mem:/ {print $4}')
mem_pct=$(awk "BEGIN {printf \"%.1f\", ${used_mem} / ${total_mem} * 100}")

echo "Total:  ${total_mem} MB"
echo "Used:   ${used_mem} MB"
echo "Free:   ${free_mem} MB"
echo "Usage:  ${mem_pct}%"

# Warn if memory usage is over 80%
mem_pct_int=$(echo "${mem_pct}" | awk '{printf "%d", $1}')
if [ "${mem_pct_int}" -gt 80 ]; then
    echo "[WARNING] Memory usage is high (${mem_pct}%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi

# Check swap space
swap_total=$(free -m | awk '/^Swap:/ {print $2}')
swap_used=$(free -m | awk '/^Swap:/ {print $3}')

# Only check swap if it exists
if [ "${swap_total}" -gt 0 ]; then
    swap_pct=$(awk "BEGIN {printf \"%.1f\", ${swap_used} / ${swap_total} * 100}")
    echo "Swap:   total = ${swap_total} MB, used = ${swap_used} MB (${swap_pct}%)"
    swap_pct_int=$(echo "${swap_pct}" | awk '{printf "%d", $1}')
    if [ "${swap_pct_int}" -gt 50 ]; then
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
printf "%-8s %-6s %s\n" "PID" "MEM%" "COMMAND"
ps aux --sort=-%mem | awk 'NR>1 {printf "%-8s %-6s %s\n", $2, $4, $11}' | head -5

echo ""

# =============================================================
# SECTION 4 — DISK HEALTH
# =============================================================
echo "=== Disk Health ==="

# Store df output to avoid subshell issue with pipe
df_out=$(df -h | grep '^/dev/')
echo "${df_out}"
echo ""

# Loop through each filesystem and warn if usage over 80%
while read line; do
    use_pct=$(echo "${line}" | awk '{print $5}' | grep -E '^[0-9]+%$' | tr -d '%')
    mountpoint=$(echo "${line}" | awk '{print $6}')
    if [ -n "${use_pct}" ]; then
        if [ "${use_pct}" -gt 80 ]; then
            echo "[WARNING] Disk space low on ${mountpoint} (${use_pct}%)"
            warnings=$((warnings + 1))
        fi
    fi
done <<< "${df_out}"

echo ""

# =============================================================
# SECTION 5 — PROCESS HEALTH
# =============================================================
echo "=== Process Health ==="

# Count total processes and check for zombies
total_process=$(ps aux | tail -n +2 | wc -l)
echo "Total processes: ${total_process}"

zombie_count=$(ps aux | awk '$8 ~ /^Z/ {count++} END {print count+0}')

# Warn if any zombie processes found
if [ "${zombie_count}" -gt 0 ]; then
    echo "[WARNING] ${zombie_count} zombie process(es) detected"
    warnings=$((warnings + 1))
elif [ "${zombie_count}" -eq 0 ]; then
    echo "No zombie processes"
fi

echo ""

# =============================================================
# SECTION 6 — HEALTH SUMMARY
# =============================================================
echo "=== Health Summary ==="

if [ "${warnings}" -eq 0 ]; then
    echo "All checks passed."
else
    echo "${warnings} warning(s) found. Review the sections above."
fi
