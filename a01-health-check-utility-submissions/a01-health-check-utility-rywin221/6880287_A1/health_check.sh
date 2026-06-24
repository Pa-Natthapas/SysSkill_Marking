
#!/bin/bash

warnings=0
#section1
echo === System Information ===
Hostname=$(hostname)
echo "Hostname: $Hostname"
OS=$(uname -s)
echo "OS: $OS"
Kernel_ver=$(uname -r)
echo "Kernel: $Kernel_ver"
Architec_cpu=$(uname -m)
echo "Architecture: $Architec_cpu"
Uptime=$(uptime -p)
echo "Uptime: $Uptime"
Logged_in_users=$(who | wc -l)
echo "Logged-in users: $Logged_in_users"
IP=$(ip -o addr | awk '{print $2 ": " $4}' | sed 's|/.*||')
printf "IP addresses: \n$IP\n"
User_acc=$(cut -d: -f1 /etc/passwd | paste -sd,-)
printf "User accounts: \n$User_acc\n"

echo

#section2
echo === CPU Health ===
Load_avg=$(uptime | awk -F'load average[s]*: ' '{print $2}' | awk -F', ' '{print $1 " / " $2 " / " $3}')
echo "Load average (1m / 5m / 15m): $Load_avg"
Nproc=$(nproc)
echo "CPU cores: $Nproc"
Nproc_times_hundred=$(echo "$Nproc" | awk '{print $1*100}')
onem_normal=$(echo "$Load_avg" | awk -F' / ' '{print $1}')
onem_load=$(echo "$Load_avg" | awk -F' / ' '{print $1*100}')
if [ "$onem_load" -gt "$Nproc_times_hundred" ]; then
	warnings=$((warnings + 1))
	echo "[WARNING] CPU load is high (load: $onem_normal, cores: $Nproc)"
else
	echo "CPU load is normal"
fi
echo
Top_five_cpu=$(ps aux --sort=-%cpu | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $3, $11}' | head -5)
echo "Top 5 processes by CPU:"
printf "%-6s %-6s %s\n" "PID" "CPU%" "COMMAND"
echo "$Top_five_cpu"

echo

#section3
echo === Memory Health ===
ram=$(free -m)
#echo "$ram"
ram_total=$(echo "$ram" | grep "Mem:" | awk '{print $2}')
echo "Total: $ram_total MB"
ram_used=$(echo "$ram" | grep "Mem:" | awk '{print $3}')
echo "Used:   $ram_used MB"
ram_free=$(echo "$ram" | grep "Mem:" | awk '{print $4}')
echo "free:   $ram_free MB"
percen_usage=$(echo "$ram" | grep "Mem:" | awk '{printf "%.1f", $3/$2*100}')
echo "Usage: $percen_usage%"
#multiply by 10
percen_usage_x10=$( echo $percen_usage | awk '{print $1*10}')
if [ $percen_usage_x10 -gt 800 ]; then
	warnings=$((warnings + 1))
	echo "[WARNING] Memory usage is high ($percen_usage%)"
else
	echo "Memory usage is normal"
fi
swap_total=$(echo "$ram" | grep "Swap:" | awk '{print $2}')
swap_used=$(echo "$ram" | grep "Swap:" | awk '{print $3}')
swap_usage=$(echo "$ram" | grep "Swap:" | awk '{printf "%.1f", $3/$2*100}')
echo "Swap:  total = $swap_total MB, used = $swap_used MB ($swap_usage%)"
#multiply by 10 for swap
swap_usage_x10=$(echo $swap_usage | awk '{print $1*10}')
if [ $swap_usage_x10 -gt 500 ]; then
	warnings=$((warnings + 1))
	echo "[WARNING] Swap usage is high"
else
	echo "Swap usage is normal"
fi
Top_five_memory=$(ps aux --sort=-%mem | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $4, $11}' | head -5)
echo
echo "Top 5 processes by Memory:"
printf "%-6s %-6s %s\n"  "PID" "MEM%" "COMMAND"
echo "$Top_five_memory"

echo

#section4
echo === Disk Health ===
disk=$(df -h)
echo "$disk"
DF_OUTPUT=$(df -h | grep -v "Use%")
while read line; do
	usage=$( echo "$line" | awk '{print $5}' | awk -F'%' '{print $1}')
	mount_point=$(echo "$line" | awk '{print $6}')
	if [ $usage -gt 80 ]; then
		echo "[WARNING] Disk space low on $mount_point ($usage)"
		warnings=$((warnings + 1))
	fi
done <<< "$DF_OUTPUT"

echo

#section5
echo === Process Health ===
rp=$( ps aux | grep -v "USER" | wc -l )
echo "Total processes: $rp"
zp=$(ps aux | awk '$8 ~ /Z/' | wc -l)
if [ "$zp" -gt 0 ]; then
	warnings=$((warnings + 1))
	echo "[WARNING] $zp zombie process(es) detected"
else
	echo "No zombie processes"
fi

echo

#section6
echo === Health Summary ===
if [ $warnings -gt 0 ]; then
	echo "$warnings warning(s) found. Review the sections above."
else
	echo "All checks passed."
fi
