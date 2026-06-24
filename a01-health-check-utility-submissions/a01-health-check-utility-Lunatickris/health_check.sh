#!/bin/bash

warnings=0

OS_VERSION=$(grep -E "PRETTY" /etc/os-release | sed 's/PRETTY_NAME=//' | sed 's/"//g')

ip_en=$(ifconfig | awk '{print $1}' | grep -E '^en')
ip_lo=$(ifconfig | awk '{print $1}' | grep -E -m 1 '^lo')
ip_en2=$(ifconfig | grep -E 'inet ' | head -1)
ip_lo2=$(ifconfig | grep -E 'inet ' | tail -1)

usercount=$(cut -d: -f1 /etc/passwd | grep '' --count)
userlist=$(cut -d: -f1 /etc/passwd | paste -sd, - | sed 's/,/, /g' | fmt -w 70 | sed 's/^/  /g')

echo === System Information ===
echo "Hostname:		$HOSTNAME"
echo "OS:			$(uname -s) $OS_VERSION"
echo "Kernal:			$(uname -r)"
echo "Architecture:		$(uname -m)"
echo "Uptime:			$(uptime -p)"
echo "Logged-in users:	$(who | wc -l)"
echo "IP addresses:
  $ip_en	$ip_en2
  $ip_lo		$ip_lo2"
echo "User accounts ($usercount total):"
echo "$userlist"
echo ''

LoadAverage=$(uptime | awk -F'load average: ' '{print $2}' | sed 's/,/ \//g')

echo === CPU Health ===
echo "Load average (1m / 5m / 15m): $LoadAverage"
echo "CPU core: $(nproc)"

CPUcore=$(nproc)
FirstLoadAvg=$(echo $LoadAverage | tr -d '/' | awk '{print $1 *100}')
CpuThreshold=$(echo $(nproc) | awk '{print $1 * 100}')

if [ "$FirstLoadAvg" -gt "$CpuThreshold" ]; then
        echo "[WARNING] CPU load is too high"
        warnings=$((warnings+1))
else
	echo "CPU load is normal"
fi

CpuTOP5=$(ps aux --sort=-%cpu | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $3, $11}' | head -5)

echo ''
echo "Top 5 processes by CPU"
echo "PID	CPU%	COMMAND"
echo "$CpuTOP5"


memory=$(free -m)

totalmem=$(echo "$memory" | grep -E 'Mem' | awk '{print $2}')
usedmem=$(echo "$memory" | grep -E 'Mem' | awk '{print $3}')
usagemem=$(awk  "BEGIN {printf \"%.1f%%\", ($usedmem/$totalmem)*100}")
echo ''

echo === Memory Health ===
echo "Total:	$totalmem MB"
echo "Used:	$usedmem MB"
echo "Freed:	$(echo "$memory" | grep -E 'Mem' | awk '{print $4}') MB"
echo "Usage:	$usagemem"

M_compared_value=$(awk  "BEGIN {printf \"%.0f\", ($usedmem/$totalmem)*1000}")
if [ $M_compared_value -gt 800 ]; then
	echo "[WARNING] Memory usage is high ($usagemem)"
        warnings=$((warnings+1))
else
	echo Memory usage is normal
fi

totalswap=$(echo "$memory" | grep -E 'Swap' | awk '{print $2}')
usedswap=$(echo "$memory" | grep -E 'Swap' | awk '{print $3}')
usageswap=$(awk  "BEGIN {printf \"%.1f%%\", ($usedswap/$totalswap)*100}")
echo "Swap:	total = $totalswap MB, used = $usedswap MB ($usageswap)"

S_compared_value=$(awk  "BEGIN {printf \"%.0f\", ($usedswap/$totalswap)*1000}")
if [ $S_compared_value -gt 500 ]; then
        echo "[WARNING] Swap usage is high ($usageswap)"
        warnings=$((warnings+1))
else
        echo Swap usage is normal
fi
echo ''


MemTOP5=$(ps aux --sort=-%mem | awk 'NR>1 {printf "%-6s %-6s %s\n", $2, $4, $11}' | head -5)

echo "Top 5 processes by memory"
echo "PID       MEM%    COMMAND"
echo "$MemTOP5"
echo ''

Disk=$(df -h)
DiskNoHeader=$(df -h | grep -v 'tmp'| tail -n +2)
echo === Disk Health ===
echo "$Disk"| grep -v 'tmp'

while IFS= read -r line; do
	currentSpace=$(echo $line | awk '{print $5}' | tr -d '%')
	currentLocation=$(echo $line | awk '{print $6}')
	if [ $currentSpace -gt 80 ]; then
		echo "[WARNING] Disk space low on $currentLocation ("$currentSpace"%)"
        warnings=$((warnings+1))
	fi
done <<< $DiskNoHeader
echo ''

echo === Process Health ===
echo Total processes: $(echo "$(ps aux)" | tail -n +2 | grep -c '')
zombie=$(ps aux | awk '$8 ~ /Z/' | grep -c '')
if [ $zombie -gt 0 ]; then
	echo "[WARNING] $zombie zombie process(es) detected"
        warnings=$((warnings+1))
else
	echo No zombie processes
fi
echo ''

echo === Health Summary ===
if [ $warnings -gt 0 ]; then
	echo "$warnings warning(s) found. Review the sections above."
else
	echo "All checks passed"
fi

