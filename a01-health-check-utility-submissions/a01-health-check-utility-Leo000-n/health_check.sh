#!/bin/bash
warnings=0
echo "=== System Information ==="
echo "Hostname: $(hostname)"
echo "OS: $(uname -s)"
echo "Kernel version: $(uname -r)"
echo "CPU architecture: $(uname -m)"
echo "Uptime: $(uptime)"
echo "Users logged in: $(who | wc -l)"
echo "IP address: $(ip -o -4 addr | awk '{print $2 ": " $4}' | sed 's|/.*||')"
echo "user accounts: $(cut -d: -f1 /etc/passwd | tr '\n' ',')"
echo 
echo "=== CPU Health ==="
echo "Load average (1m / 5m / 15m): $(uptime | awk -F'load average: ' '{print $2}' | tr ',' '/')"
echo "CPU cores: $(nproc)"
load_1min=$(uptime | awk -F'load average: ' '{print $2}' | cut -d',' -f1)
load_1min_int=$(echo "$load_1min" | awk '{printf "%d", $1 * 100}') 
cores=$(nproc)
cores_int=$((cores * 100))

if [ "$load_1min_int" -gt "$cores_int" ]; then
    echo "[WARNING] CPU load is high (load: $load_1min, cores: $cores)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi
echo "Top 5 processes by CPU:"
echo "PID      CPU%     COMMAND"
ps aux --sort=-%cpu 2>/dev/null | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $3, $11}' | head -5 
echo 
echo "=== Memory Health ==="
total=$(free -m | awk 'NR==2 {print $2}')
used=$(free -m | awk 'NR==2 {print $3}')
free_mem=$(free -m | awk 'NR==2 {print $4}')
echo "Total:  $total MB"
echo "Used:   $used MB"
echo "Free:   $free_mem MB"
usage_percent=$(awk "BEGIN {printf \"%.1f\", $used/$total*100}")
echo "Usage: $usage_percent%"
usage_int=$(awk "BEGIN {printf \"%d\", $used/$total*100}")
if [ "$usage_int" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($usage_percent%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi
swap_total=$(free -m | awk 'NR==3 {print $2}')
swap_used=$(free -m | awk 'NR==3 {print $3}')

if [ "$swap_total" -gt 0 ]; then
    echo "Swap: total = $swap_total MB, used = $swap_used MB"
    swap_int=$(awk "BEGIN {printf \"%d\", $swap_used/$swap_total*100}")
    if [ "$swap_int" -gt 50 ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
else
    echo "No swap in use"
fi
echo "Top 5 processes by memory usage:"
echo "PID     MEM%   COMMAND"
ps -eo pid,%mem,comm --sort=-%mem | tail -n +2 | head -5
echo 
echo "=== Disk Health ==="
echo "$(df -h | grep -v 'none')"
DF=$(df -h | grep -vE "tmpfs|none")
while read line; do
    use=$(echo "$line" | awk '{print $5}' | sed 's/%//')
    mount=$(echo "$line" | awk '{print $6}')
    if [[ "$use" =~ ^[0-9]+$ ]] && [ "$use" -gt 80 ]; then
        echo "[WARNING] Disk space low on $mount ($use%)"
        warnings=$((warnings + 1))
    fi
done <<< "$DF"
echo
echo "=== Process Health ==="
echo "Total processes: $(ps aux | wc -l)"
zombie=$(ps aux | awk '$8 ~ /Z/' | wc -l)
if [ $zombie -gt 0 ]; then
    echo "[WARNING] zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
echo
echo "=== Health Summary ==="
if [ $warnings -gt 0 ]; then
    echo "$warnings warning(s) found. Review the sections above."
else
    echo "All checks passed."
fi





