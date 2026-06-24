#!/bin/zsh

# variable to keep track of the number of warnings
warnings=0

# Section 1

# IP Output
ip_lines=$(ifconfig | grep -E "^[a-zA-Z0-9]+|inet " | grep -B 1 "inet ")
#awk: https://www.geeksforgeeks.org/linux-unix/awk-command-unixlinux-examples/
interfaces=$(echo "$ip_lines" | grep -E "^[a-zA-Z0-9]" |awk '{print $1}') #https://www.geeksforgeeks.org/linux-unix/awk-command-unixlinux-examples/
ips=$(echo "$ip_lines" | grep "inet " |awk '{print $2}')

total_lines=$(echo "$interfaces" | wc -l)

# Displaying System Information
cat << SEC1 #https://www.youtube.com/watch?v=RMm-90X5AeU 
=== System Information ===
Hostname:         $(hostname)
OS:               $(sw_vers --productName) $(sw_vers --productVersion)
Kernel:           $(uname -r)
CPU Architecture: $(uname -m)
Uptime:           $(uptime)
Users logged in:  $(who | wc -l | sed 's/ //g')
IP addresses:      
$(for ((line=1; line<=total_lines; line++)); do #c-style loop to print interface and ips side-by-side https://www.cyberciti.biz/faq/linux-unix-applesox-bsd-bash-cstyle-for-loop/ 
	interface=$(sed -n "${line}p" <<< "$interfaces") # https://stackoverflow.com/questions/15777232/how-can-i-echo-print-specific-lines-from-a-bash-variable  
	match=$(sed -n "${line}p" <<< "$ips")
	echo "   $interface $match"
done)  	
User accounts ($(cut -d: -f1 /etc/passwd|grep -v "^#"|wc -l|sed 's/ //g') total): $(cut -d: -f1 /etc/passwd|grep -v "^#"|tr '\n' ' '|sed 's/ /, /g')  

SEC1

# Section 2

#Split uptime results into multiple lines and store the "load averages" line into load_line
load_line=$(uptime | sed 's/, /\n/g' | grep "load averages")
no_cores=$(sysctl -n hw.logicalcpu) #store the no. cores into no_cores
one_minute_load=$(awk '{print $3}' <<< "$load_line") #store the one minute load time into one_minute_load

# Displaying CPU Health
cat << SEC2
=== CPU Health ===
Load average (1m / 5m / 15m): $(awk '{print $3 " / " $4 " / " $5}' <<< "$load_line") 
CPU cores: $no_cores
$(if [ 1 -eq "$(echo "$one_minute_load > $no_cores" | bc)" ] #https://www.baeldung.com/linux/bash-compare-float
then
	echo "[WARNING] CPU load is high"
	warnings=$((warnings + 1)) #increment warnings variable
else
	echo "CPU load is normal"
fi)

Top 5 processes by CPU:
PID    %CPU    COMMAND
$(ps aux -r | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $3, $11}' | head -5)

SEC2

# Section 3
# Memory Math
PAGE_SIZE=$(sysctl -n vm.pagesize) # 16384 on Apple Silicon
TOTAL_BYTES=$(sysctl -n hw.memsize)           
TOTAL_MB=$(( TOTAL_BYTES / 1024 / 1024 ))

ACTIVE=$(vm_stat | awk '/Pages active/ {gsub("\\.",""); print $3}')
WIRED=$(vm_stat | awk '/Pages wired down/ {gsub("\\.",""); print $4}')

USED_MB=$(( (ACTIVE + WIRED) * PAGE_SIZE / 1024 / 1024 ))
FREE_MB=$(( TOTAL_MB - USED_MB ))

MEM_USAGE=$((USED_MB * 100 / TOTAL_MB)) #memory usage in %

# Swap Space variables
TOTAL_SWAP=$(sysctl -n vm.swapusage | awk '{print $3}' | sed 's/M//')
USED_SWAP=$(sysctl -n vm.swapusage | awk '{print $6}' | sed 's/M//')
SWAP_USAGE=$((USED_SWAP * 100 / TOTAL_SWAP)) #swap usage in %

# Displaying Memory Health
cat << SEC3
=== Memory Health ===
Total: $TOTAL_MB MB
Used:  $USED_MB MB
Free:  $FREE_MB MB
Usage: $MEM_USAGE%
$(if [ $MEM_USAGE -gt 80 ] #if memory usage exceeds 80%: warning
then
	echo "[WARNING] Memory usage is high ($MEM_USAGE%)"
	warnings=$((warnings + 1))
else
	echo "Memory usage is normal"
fi)
$(if [ 1 -eq "$(echo "$TOTAL_SWAP > 0" | bc)" ] #if swap space exists, display it and check usage
then
	echo "Swap: total = $TOTAL_SWAP MB, used = $USED_SWAP MB ($SWAP_USAGE%)"
	if [ $SWAP_USAGE -gt 50 ] #if swap usaged exceeds 50%: warning
	then
		echo "[WARNING] Swap usage is high"
		warnings=$((warnings + 1))
	else
		echo "Swap usage is normal"
	fi
else
	echo "No swap in use"
fi)

Top 5 processes by Memory:
PID	%MEM   COMMAND
$(ps aux -m | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $4, $11}' | head -5)

SEC3

# Section 4

# Displaying Disk Health
filesystem_info=$(df -h -l)
# -l flag for df because we only want local filesystems; some filesystems like "devfs" have 100% capacity and we don't want warnings for that

# reading line by line using while loop https://stackoverflow.com/questions/62668968/how-read-line-in-while-loop-works
cat << SEC4
=== Disk Health ===
$filesystem_info
$(while IFS= read -r line; 
do
	use_percent=$(echo $line | awk '{print $5}' | sed 's/%//')
	if [ $use_percent -gt 80 ]
	then
		echo "[WARNING] Disk space low on $(echo $line | awk '{print $9}') ($use_percent%)"
		warnings=$((warnings + 1))
	fi
done <<< "$(echo "$filesystem_info" | tail -n +2)") 
	
SEC4
# tail -n +2 skips first line https://stackoverflow.com/questions/31911179/ignoring-first-line-column-header-while-reading-a-file-in-bash

# Section 5

# Count zombie proccesses and store into zombie_count
zombie_count=$(ps aux | awk '$8 ~ /Z/' | wc -l | sed 's/ //g')

# Displaying Process Health
cat << SEC5
=== Process Health ===
Total processes: $(ps aux | wc -l | sed 's/ //g')  
$(if [ $zombie_count -gt 0 ]
then
	echo "[WARNING] $zombie_count zombie proccess(es) detected"
	warnings=$((warnings + 1))
else
	echo "No zombie proccesses"
fi)

SEC5
#sed to remove leading whitespace from wc result

# Section 6
# Health Summary
echo "=== Health Summary ==="
if [ $warnings -gt 0 ]
then 
	echo "$warnings warning(s) found. Review the sections above."
else
	echo "All checks passed."
fi









