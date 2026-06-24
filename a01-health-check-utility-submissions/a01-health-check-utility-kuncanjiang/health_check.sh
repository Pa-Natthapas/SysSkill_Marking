#!/bin/bash

warnings=0
echo "=== System Information ==="
echo "Hostname:        $(hostname)"
echo "OS:              $(grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2 | tr -d '"')"
echo "Kernel:          $(uname -r)"
echo "Architecture:    $(uname -m)"
echo "Uptime:          $(uptime -p)"
logged_users=$(who | wc -l | tr -d ' ')
echo "Logged-in users: $logged_users"

echo "IP addresses:"
ip -o -4 addr show up | awk '{print "  " $2 ": " $4}' | sed 's|/.*||'

user_count=$(cut -d: -f1 /etc/passwd | wc -l | tr -d ' ')
echo "User accounts ($user_count total):"
cut -d: -f1 /etc/passwd | paste -sd, - | fold -w 70 | sed 's/^/  /'
echo ""

echo "=== CPU Health ==="
loads=$(uptime | awk -F'load average[s]*: ' '{print $2}')
l1=$(echo "$loads" | awk '{print $1}' | tr -d ',')
l5=$(echo "$loads" | awk '{print $2}' | tr -d ',')
l15=$(echo "$loads" | awk '{print $3}' | tr -d ',')
cores=$(nproc)

echo "Load average (1m / 5m / 15m): $l1 / $l5 / $l15"
echo "CPU cores: $cores"

l1_int=$(echo "$l1" | awk '{print int($1 * 100)}')
cores_int=$(( cores * 100 ))

if [ "$l1_int" -gt "$cores_int" ]; then
    echo "[WARNING] CPU load is high (load: $l1, cores: $cores)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi

echo ""
echo "Top 5 processes by CPU:"
echo "PID     CPU%   COMMAND"
ps aux --sort=-%cpu | awk 'NR>1 {printf "%-7s %-6s %s\n", $2, $3, $11}' | head -5
echo ""

echo "=== Memory Health ==="
mem_total=$(free -m | awk '/^Mem:/ {print $2}')
mem_used=$(free -m | awk '/^Mem:/ {print $3}')
mem_free=$(free -m | awk '/^Mem:/ {print $4}')

mem_pct=$(awk "BEGIN {printf \"%.1f\", ($mem_used / $mem_total) * 100}")

echo "Total:  $mem_total MB"
echo "Used:   $mem_used MB"
echo "Free:   $mem_free MB"
echo "Usage:  $mem_pct%"

mem_threshold=$(( mem_total * 80 / 100 ))
if [ "$mem_used" -gt "$mem_threshold" ]; then
    echo "[WARNING] Memory usage is high ($mem_pct%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi

swap_total=$(free -m | awk '/^Swap:/ {print $2}')
swap_used=$(free -m | awk '/^Swap:/ {print $3}')

if [ "$swap_total" -eq 0 ]; then
    echo "No swap in use"
else
    swap_pct=$(awk "BEGIN {printf \"%.1f\", ($swap_used / $swap_total) * 100}")
    echo "Swap:   total = $swap_total MB, used = $swap_used MB ($swap_pct%)"
    
    swap_threshold=$(( swap_total * 50 / 100 ))
    if [ "$swap_used" -gt "$swap_threshold" ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
fi

echo ""
echo "Top 5 processes by memory:"
echo "PID     MEM%   COMMAND"
ps aux --sort=-%mem | awk 'NR>1 {printf "%-7s %-6s %s\n", $2, $4, $11}' | head -5
echo ""

echo "=== Disk Health ==="
df -h | awk 'NR==1 || (/^\/dev\// && !/loop/)'

DF_OUTPUT=$(df -h | awk '/^\/dev\// && !/loop/')

while read -r line; do
    usage_pct=$(echo "$line" | awk '{print $5}' | sed 's/%//')
    mount_point=$(echo "$line" | awk '{print $6}')
    
    if [ "$usage_pct" -eq "$usage_pct" ] 2>/dev/null; then
        if [ "$usage_pct" -gt 80 ]; then
            echo "[WARNING] Disk space low on $mount_point (${usage_pct}%)"
            warnings=$((warnings + 1))
        fi
    fi
done <<< "$DF_OUTPUT"
echo ""

echo "=== Process Health ==="
tot_procs=$(ps aux | awk 'NR>1' | wc -l | tr -d ' ')
echo "Total processes: $tot_procs"

zombies=$(ps aux | awk '$8 ~ /Z/' | wc -l | tr -d ' ')

if [ "$zombies" -gt 0 ]; then
    echo "[WARNING] $zombies zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
echo ""

echo "=== Network Connections ==="
tcp_count=$(ss -ntH state established 2>/dev/null | wc -l | tr -d ' ' || netstat -ant 2>/dev/null | grep -c ESTABLISHED)

echo "Active TCP connections: $tcp_count"

if [ "$tcp_count" -gt 50 ]; then
    echo "[WARNING] Active TCP connections exceed 50 ($tcp_count)"
    warnings=$((warnings + 1))
fi
echo ""

echo "=== Health Summary ==="
if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi
