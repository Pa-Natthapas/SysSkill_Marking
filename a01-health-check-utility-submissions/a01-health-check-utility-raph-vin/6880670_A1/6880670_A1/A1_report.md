Raphaelle Vincent 6880670 
ICCS 121 Assignment 1 Report

Platform: macOS 26.4 on M5 MacBook Pro

## Section A: How to Use the Script

### 1. How to make the script executable and run it

After creating the script, we make it executable by using **chmod +x health_check.sh** 
This adds the execute permissions for everyone (user/owner, group and others) 
To run the script, we write ./health_check.sh into the terminal

### 2. What each section tells you

Section 1 (System Information):
This section displays information about the machine including the local name, OS name and version, how long the computer has been running and so on. This is important because, for example, knowing the OS and Kernel allows a user to know what software or hardware will be compatible with their machine. Also, knowing the uptime can help decide whether a restart is needed.

Section 2 (CPU Health):
This section displays CPU health related information including load average times, whether
CPU load is normal or high and the top processes consuming the CPU. This is important because knowing whether the CPU usage is high can allow a user to troubleshoot before it affects the computer's performance.

Section 3 (Memory Health):
This section displays memory health related information such as memory usage percentage and swap usage percentage. This is important because high memory usage and swap usage can affect the system's performance. Virtual memory is slow and high swap usage would mean too much reliance on virtual memory, leading to a slow system. 

Section 4 (Disk Health):
This section displays information about disk space usage and availability. Knowing disk space usage is important because space running out on a filesystem could cause performance issues and even lead to data loss.

Section 5 (Process Health):
This section displays how many processes are currently running on the machine and also reveals how many zombie processes there are, if any. This is useful to know because there could be more processes than usual, such as unimportant background processes that take up CPU and RAM. Knowing this allows the user to investigate and terminate those unecessary processes. It is also important to know about zombie processes as too many can indicate issues with the parent process and can consume process IDs, which limits the creations of new processses.

Section 6 (Health Summary):
This section tells you how many warnings you have had in total. If you have no warnings the message "All checks passed" is displayed and this is an indication that the machine is working efficiently and normally. However, if you do have at least one warning, a message is displayed that tells you how many total warnings there have been. This is important because more warnings may indicate the machine has current or will have potential issues which should be investigated. 

### 3. What each warning means

Each warning does not necessarily means there are serious issues with the machine. The warnings serve as an indication that continued activity could lead to issues so the user may want to troubleshoot causes.

**[WARNING] CPU load is high** : 1 minute load average is the number of processes using or waiting to be processed by the CPU over 60 seconds. This warning is displayed when the 1 minute load average is greater than the number of CPU cores on the system. This could mean that too many processes are competing for the CPU's time (known as CPU overload). This could happen when multiple programs are running.

**[WARNING] Memory usage is high** : Memory usage refers to how much RAM is being used at a given time. This warning is displayed when memory usage is greater than 80%. A high memory usage may lead to the system utilising virtual memory which is slower than RAM. This could occur when multiple programs are running and taking up a lot of RAM.

**[WARNING] Swap usage is high** : Swap usage refers to how much swap space is being used at a given time. Swap space is part of virtual memory; when RAM is almost full, the OS will use swap space on disk. This warning is displayed when swap usage is greater than 50%. High swap usage could occur when there is limited memory in RAM such as having multiple web browser tabs open.

**[WARNING] Disk space is low on \<mount\>** : Filesystems are contained in partitions on the machine's drive and the mount is where a filesystem is attached. Low disk space means the available space within the partition for that filesystem is running low. This warning is displayed when the disk usage for particular filesystems is greater than 80%. Low disk space could happen when multiple or large files are in the recycle bin/trash and the user has not permanently deleted those files.

**[WARNING] X zombie process(es) detected** : Zombie processes are processes that have finished execution but are still in the process table because the parent process has not called wait(). The warning is displayed when there are is least 1 zombie process. A small nuber of zombie processes are usually fine but a large amount can indicate issues with the parent process. This could occur when using a buggy application - the code fails to read a child's process's exit status. 

### 4. One concrete scenario where the script would be used

A situation from my life: as a CS student who recently got a new MacBook, I would use this script to quickly check for any warnings about my computer as I want to presere it's ability to function efficiently for as long as possible. If any warnings do arise, I would investigate them further and if there are any hardware issues, I could identity them early and get them resolved before any long-lasting damage is done. 

## Section B: Command Reference Table

| Command/tool | What it does | Key flag(s) | Line # | Sample output |
| ------------ | ------------ | ----------- | ------ | ------------- |
| `awk` | processes text and scans for patterns | / | 10,11,12,40,45,57,67,68,76,77,110,126,129,140 | From line #45 : Load average (1m / 5m / 15m): 1.70 / 1.51 / 1.46 |
| `bc` | performs calculations on floating point numbers | / | 47,94 | From line #47: `echo "$one_minute_load > $no_cores" \| bc` will evaluate to either 0 or 1. (one_minute_load is a floating point number) |
| `cat` | concatenate; prints lines of a file | / | 17,43,81,121,143 | === System Information === ... |
| `cut` | takes out specific parts of each line of a file | `-d` uses a specified character as the field delimiter `-f` returns the specified field | 31 | From line #28 User accounts (132 total): nobody, root, daemon, ... |
| `df` | displays statistics about free disk space on filesystems | `-h` makes the output "human-readable" `-l` shows only local filesystems | 117 | First non-header line: /dev/disk3s1s1   926Gi    23Gi   765Gi     3%    458k  4.3G    0%   / | 
| `echo` | writes arguments, like text or variable values, to standard output | / | 11,12,14,30,47,49,52,89,92,94,96,99,102,105,126,129,132,148,151,159,162,164 | CPU load is normal |
| `grep` | searches lines for matching patterns | `-E` enables Extended Regular Expression `-B` prints the matching line and also n lines before `-v` invert match | 9,11,12,31,38 | `echo "$ip_lines" \| grep "inet "` : inet 127... inet 10... |
| `grep -B` | prints the matching line and also n lines before the match | / | 9 | lo0: ... inet ... en0: ... inet ... |
| `grep -v` | invert match; prints the lines that do not match the pattern | / | 31 | `cut -d: -f1 /etc/passwd \| grep -v "^#"` : nobody root daemon ... (separate lines) |
| `hostname` | prints the name of the current host | / | 19 | Hostname: Raphaelles-Macbook-Pro.local |
| `ifconfig` | Displays the configuration of network interfaces (Interface names, IP addresses, MAC addresses, etc.) | / | 9 | 1st line: lo0: flags=8049<UP,LOOPBACK,RUNNING,MULTICAST> mtu 16384 | 
| `ps aux` | `ps` shows information about processes in the current terminal session `aux` will display all processes for all users | `-r` sorts by CPU usage, `-m` sorts by memory usage | 57,110,140,145 | From line #53 (1st line): 406 2.7 /System/... |
| `head -n` | displays the n first lines of a file | `-5` will show the first 5 lines | 57,110 | From line #53: 406 ... 1469 ... 902 ... 376 ... 946 ... (top 5 processess) |
| `read` | takes a line of input and stores it to a variable | `-r` read the input literally | 124 | From line 124: `read -r line` takes input and assigns it to variable line |
| `sed` | stream editor; modifies input in some way and writes it to standard output | `-n` used to print certain lines | 24,27,28,31,38,76,77,126,140,145 | `sysctl -n vm.swapusage \| awk '{print $3}' \| sed 's/M//'`: 0.00 (replaces M with a blank space)|
| `sw_vers` | prints OS version information | `--productName --productVersion` | 20 | OS: macOS 26.4.1 | 
| `sysctl -n` | displays or sets kernel state | `-n` prints the value without the variable name | 39,63,64,76,77 | CPU cores: 15 |
| `tail -n` | displays the last n lines of a file | `-n +2` skips the first line | 132 | `df -h -l \| tail -n +2` shows the first line as /dev/disk3s1s1   926Gi    23Gi   764Gi     3%    458k  4.3G    0%   / excluding the header |
| `uname` | displays system information | `-r` shows kernel release `-m` shows CPU architecture | 21,22 | CPU Architecture: arm64 | 
| `uptime` | displays how long the system has been running| / | 23 | Uptime:15:34  up  3:41, 2 users, load averages: 1.65 1.46 1.44 |
| `vm_stat` | shows the system's virtual memory statistics | / | 67,68 | From line #63 if we use `echo $ACTIVE` : 585160 |
| `wc` | displays the no. lines, words, and bytes | `-l` counts the no. lines | 14,24,31,140,145 | Users logged in: 2 | 
| `who` | shows users that are logged in | / | 24 | 1st line: mac-donalds      console      May 23 11:53 |


## Section C: Conditional Logic Walkthrough

### `If` block #1, line 47

checks if the 1 minute average load time exceeds number of cores

`if [ 1 -eq "$(echo "$one_minute_load > $no_cores" | bc)" ] 
then
	echo "[WARNING] CPU load is high"
else
    echo "CPU load is normal"
fi`

Condition: compares 1 to the value of one_minute_load no_cores. The condition evaluates to 1 (true) if one_minute_load is greater than no_cores.

True branch: the script prints a warning message about the CPU load

False branch: the script prints the message "the CPU load is normal"

Trigger example: If one_minute_load = 5.6 and no_cores = 4. This could trigger if multiple streaming service applications are running on the machine. This would mean many proccesses would simultaenously compete for CPU time leading to many processes having to wait. 

### `If` block #2, line 87

checks if memory usage exceeds 80%

`if [ $MEM_USAGE -gt 80 ] 
then
	echo "[WARNING] Memory usage is high ($MEM_USAGE%)"
else
	echo "Memory usage is normal"
fi`

Condition: compares the value of MEM_USAGE to 80. The condition evaluates to 1 if MEM_USAGE is greater than 80.

True branch: the script prints a warning message about memory usage

False branch: the script prints the message "Memory usage is normal"

Trigger example: If MEM_USAGE = 85 (%). This could trigger if multiple web browser tabs are open since RAM is temporary memory for frequently accessed data. 

### `If` block #3 and #4, line 94

checks if swap space exists. If swap space exists, it checks whether swap usage exceeds 50%

`if [ $TOTAL_SWAP -gt 0 ] 
then
	echo "Swap: total = $TOTAL_SWAP MB, used = $USED_SWAP MB ($SWAP_USAGE%)"
	if [ $SWAP_USAGE -gt 50 ] #if swap usaged exceeds 50%: warning
	then
		echo "[WARNING] Swap usage is high"
	else
		echo "Swap usage is normal"
	fi
else
	echo "No swap in use"
fi`

Condition: compares the value of TOTAL_SWAP to 0. If TOTAL_SWAP is greater than 0, the condition evaluates to 1 and execution moves to the next if-else block. Then SWAP_USAGE is compared to 50. The condition evaluates to 1 if SWAP_USAGE is greater than 50.

True branch: displays information relating to swap space and executes the nested if-else statement. In nested if-else: prints a warning message about swap usage.

False branch: prints "No swap in use". In nested if-else: prints the message "Swap usage is normal"

Trigger example: If TOTAL_SWAP is 4096.00 and SWAP_USAGE = 60 (%). This could happen when running AI models locally. Since running AI models typically take up a large amount of RAM, there may be limited available memory in RAM leading to the OS utilsing more swap space on disk.

### 'If' block #5, line 127

checks if disk space capacity for a particular filesystem exceeds 80%

`if [ $use_percent -gt 80 ]
then
	echo "[WARNING] Disk space low on $(echo $line | awk '{print $9}') ($use_percent%)"
	warnings=$((warnings + 1))
fi`

Condition: compares the value of use_percent to 80. If use_percent is greater than 80, the condition evaluates to 1 (true).

True branch: a warning message is displayed and the warnings variable is incremented by 1

False branch: nothing happens; the if block is skipped

Trigger example: If use_percent is 85. This could happen when multiple files in recycle bin/trash are not permanantly deleted and so are occupying storage space. 

### 'If' block #6, line 146

checks if there are any zombie processes

`if [ $zombie_count -gt 0 ]
then
	echo "[WARNING] $zombie_count zombie proccess(es) detected"
	warnings=$((warnings + 1))
else
	echo "No zombie proccesses"
fi`

Condition: compares the value of zombie_count to 0. If zombie_count is greater than 0, the condition evaluates to 1.

True branch: a warning message is displayed, specifying how many zombie processes there are, and the warnings variable is incremented by 1.

False branch: the message "No zombie processes" is output 

Trigger example: If zombie_processes = 5. This could happen when using a buggy application that causes the parent process to not collect a child's process exit code.

### 'If' block #7, line 160

checks if there have been any warnings

`if [ $warnings -gt 0 ]
then 
	echo "$warnings warning(s) found. Review the sections above."
else
	echo "All checks passed."
fi`

Condition: compares the value of warnings to 0. If warnings is greater than 0, the condition evaluates to 1.

True branch: the total number of warnings found is displayed.

False branch: the message "All checks passed." is displayed indicating that no warnings were found.

Trigger example: If warnings = 2. This could trigger when CPU load is high and memory usage is high so the warnings variable is incremented by 1 twice. 

## Section D: Learning Log

### What I was trying to do

I wanted to loop through each line from the results of `df -h -l /| tail -n +2`. The variable line each round of the loop should contain 9 different pieces of information so that I could use `awk '{print $5}'` and `awk '{print $9}'` to get the capacity and mount. 

### What went wrong

The loop that I tried implementing did not "read" the results line-by-line, instead it read it word-by-word meaning $5 and $9 did not exist. This resulted in multiple error messages to be displayed each time it tried getting the 5th word from line. 
![Error messages when running the script](./learning-log-screenshots/learning-log-error-messages.png)

### How I investigated it

I read the error messages and realised there was some issue with the `awk` part. I commented out the rest of the code within the loop and used `echo $line`. This is how I realised that what was being stored in line each time was not a full line from the results of `df -h -l /| tail -n +2` but that it was split off into individual words. 

### What the fix was

I did end up searching the web and came across https://stackoverflow.com/questions/62668968/how-read-line-in-while-loop-works 
The logic of my code remained the same but what changed was going from a for loop to a while loop in order to read each line. I read the manual for the `read` command in order to better understand what it does.  `read -r` means the the input is read line-by-line from the string/variable redirected by \<\<\< and stored into variable called line. I also decided to store the results of `df -h -l` into a variable filesystem_info to improve readability.

Before:
![Code before fix](./learning-log-screenshots/learning-log-before.png)
After:
![Code after fix](./learning-log-screenshots/learning-log-after.png)

### What I learned

I found that I should keep track of variable values in loops, for example by printing out the value each time, to help prevent errors when using commands. I also learned more about the `read` command and that the redirection symbol \<\<\< can be used to feed a string/variable into a loop.



 
