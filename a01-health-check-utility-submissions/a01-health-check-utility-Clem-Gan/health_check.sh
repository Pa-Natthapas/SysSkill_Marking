#!/bin/bash

##start of the vers for section 1
NAMEHOST=$(hostname)
##have to put brackets there??
NAME_AND_OS=$"(sw_vers -productName) $(sw_vers -productVersion)"
KERNELVERS=$(uname -r)
ARCHVERS=$(uname -m)
## take first part and cut out the start before word up then leave the rest in
UPTIME=$(uptime | grep -oE 'up ([0-9]+ days?, )?[0-9]{1,2}:[0-9]{2}')
USER_LOGGED_AMOUNT=$(who | grep -c .)

USERS=$(cut -d: -f1 /etc/passwd | grep -v '^#')


echo "=== System Information ==="
echo "Hostname:             $NAMEHOST"
echo "OS:                   $NAME_AND_OS"
echo "Kernel:               $KERNELVERS"
echo "Architechture:        $ARCHVERS"
echo "Uptime:               $UPTIME"
echo "Logged-in users:      $USER_LOGGED_AMOUNT"
echo " "

# for warnings
WARNINGS=0

##--------------------------------------
#sec 2 
echo "=== CPU Health ==="
CORESAMOUNT=$(sysctl -n hw.logicalcpu)

#uptime and then just take the exact numebrs at the end pray its not any different on other 
CPU_LOAD=$(uptime | grep -oE '[0-9.]+[, ]+[0-9.]+[, ]+[0-9.]+$'| tr -d ',')
TOTAL_CPU_MATH=$(sysctl -n hw.logicalcpu | awk '{print $1 * 100}')

#WITH THE DOT 
LOAD_1MIN_DOT=$(echo "$CPU_LOAD" | grep -oE '^[0-9.]+')

# taking away the . so I can calculate with it later :p
LOAD_1MIN_CHECK=$(( $(echo "$CPU_LOAD" | grep -oE '^[0-9.]+' | tr -d '.') ))

echo "Load average (1m / 5m / 15m): $CPU_LOAD"
echo "CPU cores: $CORESAMOUNT"

#look at load look at cores, bc is for true false being 1 and 0
if [ "$(echo "$LOAD_1MIN_DOT > $CORESAMOUNT" | bc)" -eq 1 ]; then
    echo "[WARNING] CPU load is high (load: $LOAD_1MIN_DOT, cores: $CORESAMOUNT)"
    ((WARNINGS+=1))
    echo "$WARNINGS"
else
    echo "CPU load is normal"
fi


echo " "

echo -e "Top 5 processes by CPU: \nPID    CPU% COMMAND"

top -l 1 -o cpu -stats pid,cpu,command | sed -n '/PID/,$p' |tail -n 5


##--------------------------------------
# sec 3


echo " "

echo "=== Memory Health ==="

TOTAL_BYTES=$(sysctl -n hw.memsize)
TOTAL_MB=$(( TOTAL_BYTES / 1024 / 1024 ))



#pages mess bruh

PAGE_SIZE=$(sysctl -n vm.pagesize)

#have to do $3 in awk because it takes the numbers after PAGES ACTIVe the two words count as anothera part in output yea
PAGES_ACTIVE=$(vm_stat | grep "Pages active" | tr -d '.' | awk '{print $3}')

#same thing here but with 3 words so $4
PAGES_WIRED=$(vm_stat | grep "Pages wired down" | sed 's/\.//' | awk '{print $4}')

USED_MB=$(( (PAGES_ACTIVE + PAGES_WIRED) * PAGE_SIZE / 1024 / 1024 ))


# bc is basic calculator and kt allows for presicion oh yeah it defaults to 1 decimal point boo yah
PERC_MEM_USED=$(echo "scale=1; ($USED_MB * 100) / $TOTAL_MB" | bc)

PERC_MEM_USED_NODECIMAL=$(( (USED_MB * 100) / TOTAL_MB ))

#checking warning too high mem
if [ "$PERC_MEM_USED_NODECIMAL" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($MEM_PERCENT%)"
    ((WARNINGS+=1))
else
    echo "Memory usage is normal"
fi

#mem used same as the other one
#OH MY GD I JUST SAW THE HINTS AT THE BOTTOM OF THE PAGE 
echo -e "Top 5 processes by memory:\nPID     MEM%    COMMAND"

ps aux -m | awk 'NR>1 {printf "%-7s %-6s %s\n", $2, $4, $11}' | head -5


##--------------------------------------
echo " "
echo "=== Process Health ==="
#sec 5 uhhhhh

# -1 just to get the top of the line off
TOTAL_PROCSESSES=$(( $(ps aux | wc -l) - 1 ))

#getting the 8th section and only the ones with Z in them
ZOMBIE_PROCESSES=$(ps aux | awk '$8 ~ /Z/' | wc -l )
echo "$ZOMBIE_PROCESSES"

if [ "$ZOMBIE_PROCESSES" -gt 0 ]; then
    echo "[WARNING] $ZOMBIE_PROCESSES zombie processes found"
    ((WARNINGS+=1))
else
    echo "No zombie processes!"
fi


##--------------------------------------
echo " "
echo "=== Health Summary ==="
#sec 6 health summary

if [ "$WARNINGS" -gt 0 ]; then
    echo "$WARNINGS warning(s) found. Review the sections above."
else
    echo "All checks passed."
fi





