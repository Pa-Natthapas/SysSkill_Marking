Platform: macOS Tahoe 26.4.1 on M5 Macbook Air

### Section A - How to Use the Script
First, to make the script executable, you have to type chmod +x health_check.sh. It can then be executed with ./health_check.sh 
The script is divided into six sections. 
	The system info section simply displays general infomation about the computer, including the hostname, operating system, kernel, CPU architecture, uptime, logged in users, network addresses, and all user accounts. We atleast need to be aware of these device information since we already own one, and this session is useful for understanding the system configs.
	The CPU health section shows the load averages for the last 1,5 and 15 minutes, the number of logical CPU cores, and the five processes using the most CPU time. A warning will be displayed if the one-minute load average exceeds the number of CPU cores you have on your mac. This indicates that the processor may be overloaded.
	The memory health section displays total memory, used memory, free memory, memory usage percentage, swap usage, and the top five memory consuming processes. A warning will be displayed if usage exceeds 80% or if swap usage exceeds 50%. This will trigger in real situation, like while running many processes at a time, including google tabs, virtual machines or other memory intensive applications(video editing, 3d modeling).
	The disk health section displays the output of df -h and checks each filesystem for low disk space. A warning will be displayed if any filesystem exceeds 80%. For example, when the main storage drive becomes nearly full because o flarge videos, or project files. Then the warning will be triggered.
	The process health section displyas the total number of running processes and checkes for zombie processes. They are processes that have already finished execution but parent process has not collected them yet. A small number is harmless, as I had one warning trigger as 1 zombie process was detected while running.
	The health summary justs displays the total number of warnings detected.
	One realistic situation would be that if I had this script like a month ago, I could have used this to check myold laptop, which problems it had so I could just sell it without any problems or complain. Running this will gives me a quick overview of my laptops health, and this will help me identify potential performance problems. 

### Section B - Command Reference Table
hostname | displays the computer's hostname | none | PhoneThets-MacBook-Air.local
sw_vers  | displays macOS version information | --productName | macOS
sw_vers  |          -- - - - - - - - - -      | --productVersion | 26.4.1
uname    | displays kernal information        | -r | 25.4.0
uname    | displays system architecture       | -m | arm64
uptime   | displays uptime and load averages  | none | up 4 days, 8:56
who      | shows current logged in users      | none | list of users
wc       | counts lines, words, or characters | -l | 6
ifconfig | displays network interface information | none | en0: 192.168
grep     | searches or filters text | -v | inverted, removes the devfs 
tr       | translates or removes the characters | -d ' ' | removes spaces
sysctl   | displays kernel and hardware information | -n | 16384
vm_stat  | displays virtual memory stats      | none | Pages active:
sed      | perform text substitution          | s/%// | converts any numbers with % to just numbers(20% into 20)
ps	 | display running processes 	      | aux | process list 
ps	 | sorts processes by CPU usage	      | aux -r | highest CPU processes
ps 	 | sorts processes by memory usage    | aux -m | highest memory processes
head	 | displays first few lines of input  | -5 | top 5 processes
printf   | produces formatted output          | format specifiers like the alignment | aligned columns
awk      | splits uptime output using a custom field separator | -F 'up ' | 12 days, 4:28
awk      | formats CPU process table output | NR>1 | 170 39.8 daemon
awk      | finds zombie processes by checking the STAT column | 48 ~ /Z/ | zombie process count
awk      | performs arithmetic calculations for percentages | int() , BEGIN | 42.7


### Section C - Conditional Logic Walkthrough
8 if blocks

If block #1 - CPU load check

if [ "$load_int" -gt "$core_int" ]
then
	echo "[WARNING] CPU load is high (load: $load1, cores: $cores)"
	warnings=$(( warnings + 1 ))
else 
	echo "CPU load is normal"
fi
-it compares the one-minute load average with the number of CPU cores I have on my mac
-true branch, which the load average is greater than actual core, it will print out a warning, saying CPU load is high, then increment warning by 1  and then prints out the CPU loads
-false branch, which CPU load is not greater than CPU cores, it will print out a message, "CPU load is normal"
-trigger example: load_int is 12.4 and cores_int is 10

If bloack #2 - memory usage check

#warning check
usage_int=$(echo "$usage" | awk '{print int($1)}')

if [ "$usage_int" -gt 80 ]
then
	echo "[WARNING] Memory usage is high ($usage%)"
	warnings=$(( warnings + 1 ))
else
	echo "Memory usage is normal"
fi
-it checks whether the memory usage percentage is greater than 80% or not.
-true branch, when its greater than 80 it will print out a warning line, saying "memory usage is high" with the usage percentage and then increment warnings counter by 1.
-false branch, when its less than 80, it will just display a message "Memory usage is normal".
-trigger example: when usage_int=90%

If block #3 - swap exists check

if [ "$swap_total_int" -gt 0 ]
then 
	swap_percent=$(awk "BEGIN {printf \"%.1f\", ($swap_used/$swap_total) * 100}")
	swap_percent_int=$(printf "%.0f" "$swap_percent")
	
	echo "Swap: total = ${swap_total} MB, used = ${swap_used} MB (${swap_percent}%)"
	
	if [ "$swap_percent_int" -gt 50 ]
	then 
		echo "[WARNING] Swap usage is high"
		warnings=$(( warnings + 1 ))
	else 
		echo "Swap usage is normal"
	fi
else
	echo "No swap in use"
fi
-it checks if swap exists or not by comparing swap total with 0 MB.
-true branch, when its greater than 0, it will calculate the swap percentage, and it will display the swap infomation such as, swap total and used swap. And there another action it will perform if the condition swap percentage greater tahn 50 occurs. 
-false branch, it will display a message "No swap in use".
-trigger example: swap_total_int is 2020 MB

If block #4 - swap usage check

	 if [ "$swap_percent_int" -gt 50 ]
        then
                echo "[WARNING] Swap usage is high"
                warnings=$(( warnings + 1 ))
        else
                echo "Swap usage is normal"
        fi
-it checks if the swap usage percentage is greater than 50 percent.
-true branch, if the swap percent is greater than 50, then it will print out a warning message while also incrementing the warnings variable by 1
-false branch, if its not greater than 50, it will just print out "Swap usage is normal".
-trigger example: swap_percent_int is 70%

If block #5 - Filesystem percentage format check

usep=$(echo "$line" | awk '{print $5}')
if [[ "$usep" == *% ]]
then
	percent=$(echo "$usep" | sed 's/%//')
	mount=$(echo "$line" | awk '{print $9}') #mount is on 9th column
		
	if [ "$percent" -gt 80 ]
	then 
		echo "[WARNING] Disk space low on $mount ($usep)"
		warnings=$(( warnings + 1 ))
	fi
fi
-it verifies that the value stored in usep ends with the % character. 
-true branch, the script removes the % symbol, get the mount point with conditions, and then if the percent usage is greater than 80, it will print out a warning message, and increment the value of warnings.
-false branch, it will skip a line and will not do any calculations
-trigger example: if usep is 19%, so it ends with %, it checks out and then it later checks if its greater than 80% or not.

If block #6 - Disk space warning check

        if [ "$percent" -gt 80 ]
        then
                echo "[WARNING] Disk space low on $mount ($usep)"
                warnings=$(( warnings + 1 ))
        fi
-it checks whether the file system usage percent is greater than 80% or not.
-true branch, it will print out the warning and increment by 1.
-false branch, it will skip a line and do nothing.
-trigger example: when percent is 90%

If block #7 - Zombie process check

if [ "$zombies" -gt 0 ]
then 
	echo "[WARNING] $zombies zombie process(es) detected"
	warnings=$(( warnings + 1 ))
else
	echo "No zombie processes"
fi
-this checks whether number of zombie processes is greater than zero or not
-true branch, it will print out a warning line and increment warnings by 1
-false branch, will print out "No zombie processes"
-trigger example: 1 zombie process like I had during my code run.

If block #8 - Heath summary check

if [ "$warnings" -eq 0 ]
then
	echo "All checks passed."
else
	echo "$warnings warning(s) found. Review the sections above."
fi
-checks whether the numbers of warnings is equal to 0.
-true branch, it will print "All checks passed"
-false branch, it will print the number of warnings with a message to review the sections above
-trigger example: when warnings=2

### Section D - Learning Log
A problem I encountered and took quite a time was when I was extracting swap usage information. At first, I tried to take out the output of "sysctl vm.swapusage" by using "awk" field seperator, -F. But the first time, I was unable to seperate them or maybe Iwas wrong. Then later, I just used the "awk '{print $position}, then I got my answer. I had to first look at the output of "sysctl vm.swapusage" in my terminal and when I knew which position to get, I just went with the positional awk and it worked! 
Before: swap_total=$(sysctl vm.swapusage | awk -F'total = |M used =''{print $2}')
error message:
./health_check.sh: line 120: printf: 0.00M used = 0.00M free = 0.00M (encrypted): invalid number 
After: swap_total=$(sysctl vm.swapusage | awk '{print $4}' | sed 's/M//')
making this change, I learnt that by outputting the actual line first and then checking the actual postion we need, is way easier than just splitting the line into two.  

### Bonus 
Recent system errors: This searches the macOS system logs for the five most recent entries containing "error". System logs by apps, drivers, and the OS itself. This will help identifying software crashes, network issues and hardware problems.
This can be used for troubleshooting since it gives out a quick overview of recent system problems.

What the code means
- log show -- last 12h --style compact
   This shows system logs from the last 12 hours
- 2>/dev/null
   Hides permission related messages
- grep "error"
   Finds lines containing error
- tail -5
   only 5 recent matches
- -n "$errors"
   checks whether lines were found

############################

section 1 note
Most of the command given in the script.md is just straight forward so far. The cpu load script given in the hint session was just perfect. I only had to check in the manual, what each command does what.
I just look for its functionality by checking man "command" and directly apply in my bash script. 
In section A, the additional built in feature I used is that, "grep -v '^#' for the user section. 
What it does is that it will search for lines that start with comments in my /etc/passwd directory so that when I try 
to output my users, it won't include the comments from my device.
Also the command "tr -d ' '" also helped me in aesthetics by removing extra spaces for my total users.
So far, the only struggle I am having right now is the "TABing" the answers so that they align each other perfectly :).
Later, I found out that printf is a lot more useful than echo since we can align the texts. I just have to put how much
I want to indent. 

section 2 note
For cpu load average, there was a hint in the session that we have to use uptime. When I ran uptime, the time and up to 11 days ... showed up. Then also in the hint, to use "awk -F", i just had to man awk and I found that awk is a very
useful command for cutting string. "-F" split the line whenever the given string comes up. in bash float cannot be used to compare, thats why we have to
convert them into integrs to compare with our cpu cores. To be honest, I had a hard time getting short command, first it was showing the whole path for
that process. It took a lot of time to fix it.
