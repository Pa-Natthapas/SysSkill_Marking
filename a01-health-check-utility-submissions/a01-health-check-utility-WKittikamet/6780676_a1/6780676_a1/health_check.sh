#!/bin/bash
warnings=0
# Section 1 — System Information
echo "=== System Information ==="
echo "Hostname:			$(hostname)"
echo "OS:			$(uname -s | tr -s ' ')$(lsb_release -r | cut -d: -f2 | tr -s ' ')"
echo "Kernel version:		$(uname -r)"
echo "CPU architecture:		$(uname -m)"
echo "Uptime:			$(uptime)"
echo "Logged-in users:		$(who | wc -l)"
echo -e "IP addresses:\n$(ip -o addr)"
echo -e "User accounts:\n$(cut -d: -f1 /etc/passwd)\n"

# Section 2 — CPU Health
echo "=== CPU Health ==="
echo "Load average (1m / 5m / 15m): "

for i in 1 2 3;
do 
	uptime | cut -d, -f3- | cut -d: -f2 | cut -d, -f$i # for loop and a series of cuts to get each load average
done
echo "CPU cores: $(nproc)"

X=$(uptime | cut -d, -f3- | cut -d: -f2 | cut -d, -f1 | cut -d. -f1) # same series of cuts, but just for 1-minute load average
Y=$(nproc)
if (( X > Y )); then
	echo -e "[WARNING] CPU load is high (load: $X, cores: $Y)\n"
	(( warnings += 1))
else
	echo -e "CPU load is normal\n"
fi
echo "Top 5 processes by CPU:"
ps -eo pid,%cpu,args --sort -%cpu | head -6 # displays process PID, CPU, and COMMAND sorted by CPU

# Section 3 — Memory Health
echo -e "\n=== Memory Health ==="
total_ram=$(free -m | sed -n 2p | tr -s ' ' | cut -d ' ' -f2) # displays the second line, replace all repeated instances of whitespace with a single whitespace, and then split.
used_ram=$(free -m | sed -n 2p | tr -s ' ' | cut -d ' ' -f3)
free_ram=$(free -m | sed -n 2p | tr -s ' ' | cut -d ' ' -f4)
echo "Total: $total_ram MB"
echo "Used:  $used_ram MB"
echo "Free:  $free_ram MB"
mem_use=$(echo "scale=2; $used_ram / $total_ram * 100" | bc) # bc used for math calculation, scale for functioning calculation
echo -e "Usage: $mem_use%"
mem_use_int=$(echo "$mem_use" | cut -d. -f1) # cut out the decimal point
if (( mem_use_int > 80 )); then
	echo -e "[WARNING] Memory usage is high ($mem_use%)"
	(( warnings += 1))
else
	echo "Memory usage is normal"
fi
total_swap=$(free -m | sed -n 3p | tr -s ' ' | cut -d ' ' -f2) # same commands that were used on RAM
used_swap=$(free -m | sed -n 3p | tr -s ' ' | cut -d ' ' -f3)
echo "Swap Total: $total_swap MB"
echo "Swap Used:  $used_swap MB"
swap_use=$(echo "scale=2; $used_swap / $total_swap * 100" | bc)
echo -e "Usage: $swap_use%"
swap_use_int=$(echo "$swap_use" | cut -d. -f1)
if (( swap_use_int > 50 )); then
        echo -e "[WARNING] Swap usage is high\n"
	(( warnings += 1))
else
        echo -e "Swap usage is normal\n"
fi
echo "Top 5 processes by memory:"
ps -eo pid,%mem,args --sort -%mem | head -6 # displays process PID, MEM, and COMMAND sorted by MEM

# Section 4 — Disk Health
echo -e "\n=== Disk Health ==="
df -h | sed -n 1p
df -h | sort -hr -k 5 # sort by human readable numbers, starting from the largest, on column 5 (Capacity)
lines=$(df -h | wc -l) # count the lines in the output of df -h
for ((i=2; i<lines+1; i++)); do
	usage=$(df -h | sed -n "${i}p" | tr -s ' ' | cut -d ' ' -f5 | tr -d '%') # get disk usage by line selecting, whitespace trimming and cutting, and deleting % for conditionals
	mount=$(df -h | sed -n "${i}p" | tr -s ' ' | cut -d ' ' -f6 | tr -d '%') # get mounts by same methods
	if (( usage > 80 )); then
		echo -e "[WARNING] Disk space low on $mount ($usage%)"
		(( warnings += 1))
	fi
done

# Section 5 — Process Health
echo -e "\n=== Process Health ==="
ps_lines=$(ps aux | wc -l)
(( ps_lines -= 1 )) # subtract one to exclude the header
for ((i=2; i<ps_lines+2; i++)); do
        stat=$(ps aux | sed -n "${i}p" | tr -s ' ' | cut -d ' ' -f8)
        if [ "$stat" = "Z" ]; then
                (( zomb +=1 ))
        fi
done
echo "Total processes: $ps_lines"
if (( zomb > 0 )); then
	echo "[WARNING] $zomb zombie process(es) detected"
	(( warnings += 1))
else
	echo "No zombie processes"
fi

# Section 6 — Health Summary
echo -e "\n=== Health Summary ==="
if (( warnings > 0 )); then
	echo -e "$warnings warning(s) found. Review the sections above."
else
	echo -e "All checks passed."
fi
