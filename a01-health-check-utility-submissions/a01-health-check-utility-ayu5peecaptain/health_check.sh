#!/bin/bash
warningCount=0
# Section 1

echo -e  "=== System Information ==="

echo -en "Hostname:\t " ; hostname

sw_vers | cut -d ":" -f2 | sed 's/^[[:space:]]*//'| head -2  > os.txt
echo -en "OS:\t" ; paste -s -d' ' os.txt 

echo -en "Kernel:\t" ;  uname -r

echo -en "Architecture:\t" ; uname -m

echo -en "Uptime:\t" ; uptime

echo -en "Logged-in users:\t" ; who | wc -l  
 
echo "IP Address:" ; ifconfig -u | awk '/^[a-z0-9]/ {iface=$1} /inet / {print iface " " $2}'

totalUser=$(cut -d":" -f1 /etc/passwd | grep -c "^\w")
echo "User accounts ($totalUser total):"
cut -d":" -f1 /etc/passwd | grep "^\w" > user.txt

paste -s -d', ' user.txt
echo -e '\n'

# Section 2
echo -e "=== CPU Health ==="

# Load Average
uptime | cut -d',' -f3 | cut -d ":" -f2 | sed 's/^[[:space:]]*//' > avgload.txt
echo -en "Load average (1m/ 5m/ 15m): \t" ; sed 's/ /\//g' avgload.txt

# CPU Cores
echo -en "CPU Cores:\t" ; sysctl -n hw.logicalcpu

# Condition 
totalCore=$(sysctl -n hw.logicalcpu)
one_min_load=$(head -n 1 avgload.txt | cut -d ' ' -f1)
one_min_load_int=$(printf "%.0f\n" $one_min_load)
if [ $one_min_load_int -gt $totalCore ]; then
echo "[WARNING] CPU load is high (load: $one_min_load_int, cores: $totalCore)"
warningCount=$((warningCount + 1))
else
echo -e "CPU load is normal\n"
fi

# Top 5 Processes 
echo "Top 5 processes by CPU:"
ps -Arc -o pid,%cpu,command | sort -k2r | head -n6 
echo -e "\n"

# Section 3
echo "=== Memory Health ==="
# print total RAM, used RAM, Free RAM
totalRAM=$(($(sysctl -n hw.memsize) / 1024**3))
usedRAM=$(top -l 1 | grep -n PhysMem | awk '{print $2}' | tr -cd '0-9')
freeRAM=$(top -l 1 | grep -n PhysMem | awk '{print $8}' | tr -cd '0-9')
percentUsage=$((usedRAM * 100 / totalRAM)) 

echo -e "Total:\t $totalRAM GB"

echo -e "Used:\t $usedRAM" GB

echo -e "Free:\t $freeRAM" MB

echo -e "Usage: \t $percentUsage %"

# Condition
if [ $percentUsage -gt 80 ]; then 
    echo "[WARNING] Memory usage is high ($percentUsage %)"
    warningCount=$((warningCount + 1))
else 
    echo "Memory usage is normal"
fi

#No swap space on my machine 

# Top 5 processes by memory usage 
echo "Top 5 processes by memory" 
ps -Arc -o pid,%mem,command | sort -k2r | head -n6
echo -e '\n'

#Section 4
echo "=== Disk Health ==="
df -h | sed '/devfs/d' | sed '/map auto_home/d'
percentDISK=$(df -h |sed '/devfs/d'| sed '/map auto_home/d' | awk '{print $5}'| sort -n | sed '/Capacity/d' | sed 's/%/ /g' | sort -nr | head -n 1)
mountPoint=$(df -h |sed '/devfs/d'| sed '/map auto_home/d' | sort -n | sed 's/%/ /g' | grep '^[\/]' | sort -nr | head -n 1 | awk '{print $9}')

if [ $percentDISK -gt 80 ]; then
    echo "[WARNING] Disk space low on $mountPoint ($percentDISK %)"
    warningCount=$((warningCount + 1))
else 
    echo "Disk space is normal"
fi

echo -e '\n'
# Section 5 
echo "=== Process Heath ==="
zombieNum=$(ps aux | awk '{print $8}' | grep -c 'Z')
processNum=$(ps aux | wc -l)

echo "Total processes: $processNum"
if [ $zombieNum -gt 0 ]; then
    echo '[WARNING] $zombieNum zombie process(es) detected '
    $((warningCount+=zombieNum))
else 
    echo "No Zombie Process"
fi 
 
echo -e '\n'
# Section 6$
#echo "=== Health Summary ==="
#if [ $warningCount -gt 0 ]; then 
#    echo "$warningCount warning(s) found. Review the section above"
#else 
#    echo "All checks passed"
#fi 
#echo -e "\n"

# Section 7
echo "=== Active TCP Connection ==="
tcpCount=$(netstat | awk '{print $1}' | grep -c "tcp")
if [ $tcpCount -gt 50 ]; then 
    echo "[WARNING] TCP Connection exceed 50 connections ($tcpcount)"
    warningCount=$((warningCount + 1))
else 
    echo "TCP Connection is normal"
fi
echo -e '\n'
# Health Summary
echo "=== Health Summary ==="
if [ $warningCount -gt 0 ]; then
    echo "$warningCount warning(s) found. Review the section above"
else
    echo "All checks passed"
fi
echo -e "\n"

