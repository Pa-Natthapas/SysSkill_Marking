#!/bin/bash

# warnings counter
warnings=0

echo "=== System Information ==="

# SECTION 1: System information.

host_name=$(hostname)
echo "Hostname: $host_name"
os_name="$(sw_vers -productName) $(sw_vers -productVersion)"
echo "OS: $os_name"
kernel_ver=$(uname -r)
echo "Kernel: $kernel_ver"
arch_type=$(uname -m)
echo "Architecture: $arch_type"

# using -p  for cleaner formatting
up_time=$(uptime | sed 's/.*up \([^,]*\),.*/\1/' | xargs)
echo "Uptime: $up_time"

# count how many people are logged in
logged_in=$(who | wc -l)
echo "Logged-in users: $logged_in"
echo "IP addresses:"

# using -4 to only get IPv4 addresses
ifconfig | awk '/^[a-z0-9]+:/ {sub(/:/, "", $1); dev=$1} /inet / {print "  " dev ": " $2}'
echo "User accounts:"
cat /etc/passwd | cut -d: -f1 | tr '\n' ',' | sed 's/,/, /g'
echo ""
echo ""

# SECTION 2: CPU Health.

echo "=== CPU Health ==="

# loading uptimes into an array
loads=( $(uptime | awk '{print $(NF-2), $(NF-1), $NF}' | tr -d ',') )
load_1m=${loads[0]}
load_5m=${loads[1]}
load_15m=${loads[2]}
echo "Load average (1m / 5m / 15m): $load_1m / $load_5m / $load_15m"
num_cores=$(sysctl -n hw.ncpu)
echo "CPU cores: $num_cores"

# cutting off the decimal points
load_1m_whole=$(echo "$load_1m" | cut -d. -f1)

if [ "$load_1m_whole" -gt "$num_cores" ]; then

    # warning if the 1 minute load is more than the avaliable cores
    echo "[WARNING] CPU load is high (load: $load_1m, cores: $num_cores)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi

echo ""
echo "Top 5 processes by CPU:"
echo "PID     CPU%   COMMAND"

# sort and take the top (head) 5
ps aux | sort -nrk 3,3 | head -n 5 | awk '{print " " $2 "    " $3 "   " $11}'
echo ""

# SECTION 3: Memory Health.
echo "=== Memory Health ==="

# get usage by running free 
total_ram=$(sysctl -n hw.memsize | awk '{print int($1/1024/1024)}')
free_ram=$(vm_stat | awk -v ps="$(pagesize)" '/Pages free:/ {print int($3*ps/1024/1024)}')
used_ram=$((total_ram - free_ram))
echo "Total:  ${total_ram} MB"
echo "Used:   ${used_ram} MB"
echo "Free:   ${free_ram} MB"

# awk so there aint no decimal points
mem_percent=$(awk "BEGIN {printf \"%.1f\", (${used_ram}/${total_ram})*100}")
echo "Usage:  ${mem_percent}%"

# chop off decimal points once again
mem_percent_whole=$(echo "$mem_percent" | cut -d. -f1)

if [ "$mem_percent_whole" -gt 80 ]; then
    echo "[WARNING] Memory usage is high (${mem_percent}%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi

swap_total=$(sysctl vm.swapusage | awk '{print int($3)}')
swap_used=$(sysctl vm.swapusage | awk '{print int($6)}')

if [ "$swap_total" -gt 0 ]; then
    swap_percent=$(awk "BEGIN {printf \"%.1f\", (${swap_used}/${swap_total})*100}")
    echo "Swap:   total = ${swap_total} MB, used = ${swap_used} MB (${swap_percent}%)"
    swap_percent_whole=$(echo "$swap_percent" | cut -d. -f1)

    if [ "$swap_percent_whole" -gt 50 ]; then
        echo "[WARNING] Swap usage is high."
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi

else
    # check swap if none
    echo "Swap:   total = 0 MB, used = 0 MB"
    echo "Swap usage is normal"
fi

echo ""
echo "Top 5 processes by memory:"
echo "PID     MEM%   COMMAND"
ps aux | sort -nrk 4,4 | head -n 5 | awk '{print " " $2 "    " $4 "   " $11}'
echo ""

# SECTION 4: Disc Health
echo "=== Disk Health ==="

# saving the following into a tmp file
df -h > /tmp/disk_health.txt
cat /tmp/disk_health.txt
echo ""

# skip header
tail -n +2 /tmp/disk_health.txt > /tmp/disk_health_no_header.txt

while read -r line; do
    usage_str=$(echo "$line" | awk '{print $5}')
    mount_pt=$(echo "$line" | awk '{print $6}')
    usage_num=$(echo "$usage_str" | sed 's/%//')
    
    if [ "$usage_num" -gt 80 ]; then
        echo "[WARNING] Disk space low on $mount_pt ($usage_str)"
        warnings=$((warnings + 1))
    fi

done < /tmp/disk_health_no_header.txt

# clean up temp files
rm -f /tmp/disk_health.txt /tmp/disk_health_no_header.txt
echo ""

# SECTION 5: Process Health

echo "=== Process Health ==="
total_processes=$(ps aux | wc -l)

# removing header
total_processes=$((total_processes - 1))
echo "Total processes: $total_processes"

# zombie count
zombie_count=$(ps aux | awk '$8 ~ /Z/' | wc -l)

if [ "$zombie_count" -gt 0 ]; then
    echo "[WARNING] $zombie_count zombie process(es) detected."
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi

echo ""

# SECTION 6: Health SUmmary

echo "=== Health Summary ==="

# warning check
if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi