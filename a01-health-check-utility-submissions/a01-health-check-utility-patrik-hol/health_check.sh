#!/bin/bash
warnings=0
echo "=== System Information ==="
echo "Hostname: $(hostname)"
echo "OS name and version: $(uname -s), $(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')"
echo "Kernel version: $(uname -r)"
echo "CPU architecture: $(uname -m)"
echo "Uptime: $(uptime -p)"
echo "Number of users currently logged in: $(who | wc -l)"
echo
echo "IP address on each network interface:"
echo "$(ip -o -4 addr | awk '{print $2 ": " $4}' | cut -d/ -f1)"
echo
echo "All user accounts on the machine:"
echo "$(cut -d: -f1 /etc/passwd)"
echo
echo "=== CPU Health ==="
# 2.
LOAD_LINE=$(uptime | awk -F'load average[s]*: ' '{print $2}')
echo "1m, 5m, 15m load averages: $LOAD_LINE"
# 3.
echo "Number of CPU cores: $(nproc)"
# 4.
load_1m=$(echo "$LOAD_LINE" | awk '{print $1}' | tr -d ',' | awk '{print int($1 * 100)}')
cores_int=$(echo "$(nproc)" | awk '{print int($1 * 100)}')
if [ "$load_1m" -gt "$cores_int" ]; then
    echo "[WARNING] CPU load is high ..."
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi
echo "Top 5 processes by CPU:"
ps -eo pid,pcpu,comm --sort=-pcpu | head -n 6
echo
echo "=== Memory Health ==="
# 1.
echo "Total RAM: $(free -h | awk '/^Mem:/ {print $2}')"
echo "Used RAM: $(free -h | awk '/^Mem:/ {print $3}')"
echo "Free RAM: $(free -h | awk '/^Mem:/ {print $4}')"
# 2.
total_ram=$(free -m | awk '/^Mem:/ {print $2}')
used_ram=$(free -m | awk '/^Mem:/ {print $3}')
memory_usage=$(awk "BEGIN {printf \"%.1f\", $used_ram/$total_ram*100}")
echo "Memory usage: $memory_usage%"
# 3.
mem_pct=$(echo "$memory_usage" | awk '{print int($1*10)}')
if [ "$mem_pct" -gt 800 ]; then
    echo "[WARNING] Memory usage is high ($memory_usage%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi

# 4.
swap_total=$(free -m | awk '/^Swap:/ {print $2}')
swap_used=$(free -m | awk '/^Swap:/ {print $3}')
if [ "$swap_total" -eq 0 ]; then
    echo "No swap in use"
else
    swap_percent=$(awk -v u="$swap_used" -v t="$swap_total" 'BEGIN {printf "%.1f", u/t*100}')
    echo "Swap: total = $swap_total MB, used = $swap_used MB ($swap_percent%)"

    swap_int=$(echo "$swap_percent" | awk '{print int($1 * 10)}')
    if [ "$swap_int" -gt 500 ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
fi
# 5.
echo "Top 5 processes by memory:"
ps -eo pid,pmem,comm --sort=-pmem | head -n 6
echo
echo "=== Disk Health ==="
# 1.
DF=$(df -h)
echo "$DF"
# 2.
while read line; do
    used_percent=$(echo "$line" | awk '{print $5}')
    mount=$(echo "$line" | awk '{print $6}')
    used_percent_int=$(echo "$used_percent" | tr -d '%')
    if [ "$used_percent_int" -gt 80 ]; then
        echo "[WARNING] Disk space low on $mount ($used_percent)"
        warnings=$((warnings + 1))
    fi
done <<< "$(echo "$DF" | tail -n +2)"
echo
echo "=== Process Health ==="
# 1.
echo "Total number of running processes: $(ps -eo pid | wc -l)"
# 2.
zombies_count=$(ps aux | awk '$8 ~ /Z/' | wc -l)
echo "Zombies: $zombies_count"
# 3.
if [ "$zombies_count" -gt 0 ]; then
    echo "[WARNING] $zombies_count zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
echo
echo "=== Health Summary ==="
if [ "$warnings" -gt 0 ]; then
    echo "$warnings warning(s) found. Review the sections above."
else
    echo "All checks passed."
fi
