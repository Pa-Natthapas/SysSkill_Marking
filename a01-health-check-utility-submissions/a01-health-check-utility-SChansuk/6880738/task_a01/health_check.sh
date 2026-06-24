#!/bin/bash

warnings=0

echo "=== System Information ==="
hostname_val=$(uname -n)
os_val=$(grep '^PRETTY_NAME' /etc/os-release | cut -d= -f2 | tr -d '"')
kernel_val=$(uname -r)
arch_val=$(uname -m)
uptime_val=$(uptime -p)
users_val=$(who | wc -l)

echo "Hostname:        $hostname_val"
echo "OS:              $os_val"
echo "Kernel:          $kernel_val"
echo "Architecture:    $arch_val"
echo "Uptime:          $uptime_val"
echo "Logged-in users: $users_val"

echo "IP addresses:"
ip -o -4 addr | awk '{print "  " $2 ": " $4}' | sed 's|/[0-9]*$||'

user_list=$(cut -d: -f1 /etc/passwd | tr '\n' ',' | sed 's/,$//')
user_count=$(cut -d: -f1 /etc/passwd | wc -l)
echo "User accounts ($user_count total):"
echo "  $user_list"

echo ""
echo "=== CPU Health ==="
load_raw=$(uptime | awk -F'load average: ' '{print $2}')
load1=$(echo "$load_raw" | awk -F'[, ]+' '{print $1}')
load5=$(echo "$load_raw" | awk -F'[, ]+' '{print $2}')
load15=$(echo "$load_raw" | awk -F'[, ]+' '{print $3}')
cores=$(nproc)

echo "Load average (1m / 5m / 15m): $load1 / $load5 / $load15"
echo "CPU cores: $cores"

load1_int=$(echo "$load1" | awk '{printf "%d", $1 * 100}')
cores_int=$((cores * 100))

if [ "$load1_int" -gt "$cores_int" ]; then
    echo "[WARNING] CPU load is high (load: $load1, cores: $cores)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi

echo ""
echo "Top 5 processes by CPU:"
printf "%-8s %-6s %s\n" "PID" "CPU%" "COMMAND"
ps aux --sort=-%cpu | awk 'NR>1 {printf "%-8s %-6s %s\n", $2, $3, $11}' | head -5

echo ""
echo "=== Memory Health ==="
total_mem=$(free -m | awk '/^Mem:/ {print $2}')
used_mem=$(free -m | awk '/^Mem:/ {print $3}')
free_mem=$(free -m | awk '/^Mem:/ {print $4}')
usage_pct=$(awk "BEGIN {printf \"%.1f\", $used_mem / $total_mem * 100}")
usage_int=$(awk "BEGIN {printf \"%d\", $used_mem / $total_mem * 100}")

echo "Total:  $total_mem MB"
echo "Used:   $used_mem MB"
echo "Free:   $free_mem MB"
echo "Usage:  $usage_pct%"
if [ "$usage_int" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($usage_pct%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi
swap_total=$(free -m | awk '/^Swap:/ {print $2}')
swap_used=$(free -m | awk '/^Swap:/ {print $3}')
if [ "$swap_total" -gt 0 ]; then
    swap_pct=$(awk "BEGIN {printf \"%.1f\", $swap_used / $swap_total * 100}")
    swap_pct_int=$(awk "BEGIN {printf \"%d\", $swap_used / $swap_total * 100}")
    echo "Swap:   total = $swap_total MB, used = $swap_used MB ($swap_pct%)"
    if [ "$swap_pct_int" -gt 50 ]; then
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
echo "=== Disk Health ==="
df_output=$(df -h -x tmpfs -x devtmpfs -x efivarfs -x squashfs)
echo "$df_output"
while read -r line; do
    use_pct=$(echo "$line" | awk '{print $5}' | sed 's/%//')
    mountpoint=$(echo "$line" | awk '{print $6}')
    if echo "$use_pct" | grep -qE '^[0-9]+$'; then
        if [ "$use_pct" -gt 80 ]; then
            echo "[WARNING] Disk space low on $mountpoint ($use_pct%)"
            warnings=$((warnings + 1))
        fi
    fi
done <<< "$(echo "$df_output" | tail -n +2)"

echo ""
echo "=== Process Health ==="
total_procs=$(ps aux | tail -n +2 | wc -l)
zombie_count=$(ps aux | awk '$8 ~ /Z/ {count++} END {print count+0}')
echo "Total processes: $total_procs"
if [ "$zombie_count" -gt 0 ]; then
    echo "[WARNING] $zombie_count zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi

echo ""
echo "=== Network Connections ==="
tcp_count=$(ss -t state established | tail -n +2 | wc -l)
echo "Active TCP connections: $tcp_count"
if [ "$tcp_count" -gt 50 ]; then
    echo "[WARNING] High number of TCP connections ($tcp_count)"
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
