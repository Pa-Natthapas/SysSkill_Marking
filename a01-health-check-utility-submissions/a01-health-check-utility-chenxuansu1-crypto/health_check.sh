#!/bin/bash

warnings=0

echo "==================================  System Information ================================== " #part1
echo "Hostname: $(hostname)"
echo "OS name and version: $(uname -s) and $(cat /etc/os-release | head -1 | cut -d'=' -f2) "
echo "Kernel version: $(uname -r)"
echo "CPU architecture: $(uname -m)"
echo "Uptime: $(uptime | cut -d' ' -f2)"
echo "Number of users currently logged in $(who | wc -l)"
echo "IP address on each network interface:"
echo "$(ip -o addr )"
echo "All user accounts on the machine: $(cut -d: -f1 /etc/passwd | tr '\n' ', ')"
echo -e "\n"

echo "==================================  CPU Health ==================================" #part2
load_avg=$(uptime | grep -o 'load average:.*' | sed 's/load average://g')
load1=$(echo "$load_avg" | cut -d',' -f1)
load5=$(echo "$load_avg" | cut -d',' -f2)
load15=$(echo "$load_avg" | cut -d',' -f3)
echo "1-minute load averages is $load1"
echo "5-minute load averages is $load5"
echo "15-minute load averages is $load15"
num_CPU=$(nproc)
echo "The number of logical CPU cores: $num_CPU"
load1_int=$(echo "$load1 * 100" | bc | cut -d. -f1)
echo "$load1_int"
if [ load1_int -gt num_CPU ]; then         #integer expression expected
        echo "[WARNING] CPU load is high (load: $load1, cores: $num_CPU)"
        warnings=$((warnings + 1))
else
        echo "CPU load is normal"
fi
echo "the top 5 processes by CPU usage in a table with columns:"
echo " $(ps aux | head -6 | tr -s ' ' | cut -d' ' -f1,3,11)"
echo -e "\n"

echo "==================================  Memory Health ================================== " #part3
memory_total=$(free -m | grep "Men*" | tr -s ' ' | cut -d' ' -f2)
memory_used=$(free -m | grep "Men*" | tr -s ' ' | cut -d' ' -f3)
memory_free=$(free -m | grep "Men*" | tr -s ' ' | cut -d' ' -f4)
echo "The total memory is $memory_total MB"
echo "The used memory is $memory_used MB"
echo "The free memory is $memory_free MB"
memory_usage=$((memory_used*100/memory_total))
echo "The memory usage is $memory_usage %"
if [ "$memory_usage" -gt 80 ];then
        echo "[WARNING] Memory usage is high (X%)"
        warnings=$((warnings + 1))
else
echo "Memory usage is normal"
fi
swap_total=$(free -m | grep "Swap*" | tr -s ' ' | cut -d' ' -f2)
swap_used=$(free -m | grep "Swap*" | tr -s ' ' | cut -d' ' -f3)
swap_usage=$((swap_used*100/swap_total))
if [ "$swap_usage" -gt 0 -a "$swap_usage" -lt 50 ];then       #[: missing
        echo "The total memory is $swap_total MB"
        echo "The used memory is $swap_used MB"
elif [ "$swap_usage" -gt 50 ];then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
fi
echo "Top 5 CPU processes:"
echo " $(ps aux | head -6 | tr -s ' ' | cut -d' ' -f1,4,11)"
echo -e "\n"

echo "================================== Disk Health ==================================" #part4
disk=$(df -h | grep -vE 'tmpfs*')
echo "$disk"
while IFS= read -r line; do
        if echo "$line" | grep -q 'Filesystem*';then
                continue
        fi
        usage=$(echo "$line" | tr -s ' ' | cut -d' ' -f5 | sed 's/%//')
        mount=$(echo "$line" | tr -s ' ' | cut -d' ' -f6)
        if [ "$usage" -gt  80 ];then
                echo "[WARNING] Disk space low on $mount ($usage%)"
                warnings=$((warnings + 1))
        else
                echo "The usage is $usage %"
        fi
done <<< "$disk"
echo -e "\n"

echo "================================== Process Health ==================================" #part5
total_process=$(ps aux | wc -l)
echo "The totoal process is $total_process ."
zobi_total=$(ps aux | awk '{print$8}' | grep 'Z' | wc -l)
if [ "$zobi_total" -gt 0 ];then
        echo "[WARNING] $zobi_total zombie process(es) detected"
        warnings=$((warnings + 1))
else
        echo "No zombie processes"
fi
echo -e "\n"

echo "================================== Recent system errors =================================="
error=$(journalctl | tail -5 | grep "[eE]rror")
if [ -n "$error" ];then
        echo "Recent system errors:"
        echo "$error"
else
        echo "There was no errors recently "
fi
echo -e "\n"

echo "================================== Health Summary =================================="
echo "All checks passed."
if [ "$warnings" -gt 0 ];then
        echo "$warnings warning(s) found. Review the sections above."
else
        echo "There is nothing warnings in your computer."
fi

