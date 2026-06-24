THE REPORT: MacOS 15.6

Section A:

1. How to make the script executable and run it: The following command makes the script executable:

							chmod +x health_check.sh
							./health_check.sh

						 The chmod command is used to change the permissions of the file and the +x means allow it to be executable.

2. What each of the six output sections tells you and why it matters:

	a. System Information: This section shows the basic setup of the computer, including the hostname, operating system, kernel version, architecture, uptime, logged-in users, IP addresses, and user accounts. It matters 	   because it gives a quick overview of what machine is being checked and whether the system details look normal. For example, uptime shows how long the computer has been running, IP addresses show network 			   connectivity, and user accounts help identify who or what exists on the system.

	b. CPU Health: This section shows how busy the processor is. The load average shows the average workload over the last 1, 5, and 15 minutes, and the number of CPU cores helps decide whether that load is high or normal. 	   It also lists the top 5 processes. This matters because high CPU usage can make the system slow, prone to crashes and overheating.

	c. Memory Health: This section shows how much RAM the device has, how much is used, how much is free, and the percentage of memory currently in use. It also checks swap usage, which is disk space used as backup memory 	   when RAM space is low. This matters because high memory usage can slow down the system, especially if swap usage becomes high. The top 5 memory-consuming processes help identify which applications are using the most 	   RAM.

	d. Disk Health: This section shows disk usage for the main system, including total size, used space, available space, usage percentage, and mount location. It matters because if a disk becomes too full, the system may 	   slow down and cause applications to crash. Checking disk space helps prevent storage problems.

	e. Process Health: This section shows the total number of running processes and checks for zombie processes. A process is a running program or task on the system. Zombie processes are processes that have finished 		   running but have not been properly cleaned up by their parent process. This matters because a few zombie processes may not be serious, but many zombies can indicate a problem with the parent process and may waste 	   process ID slots.

	f. Health Summary: This is the final result of the health check. This shows if any warnings were overlooked or not.

3. 

The CPU warning appears when the 1-minute load average is higher than the number of CPU cores. This means the system is under heavy working pressure and has tasks waiting than it can handle. 

The memory warning shows when RAM usage is above 80%. This means the computer is using most of its memory, which can cause it to slow down if more programs are opened.

The swap warning appears when more than 50% of swap is being used. This means the system is relying on disk storage as backup memory, which is slower than RAM.

4. I would use this script if I feel like my computer is freezing often. I would assume that it is either memory or cpu health that would be compromised so this check would be perfect to find out.



Section B:

| Command/tool           | What it does                                           | Key flag(s) you used                               | Line # in script | Sample output from you machine |
|------------------------|--------------------------------------------------------|----------------------------------------------------|------------------|--------------------------------|
| echo                   | It outputs the prompt within the "" marks following it |  none                                              | 3, 4, 5,...      | === SYSTEM INFORMATION ===     |
| hostname               | It outputs the host name of the user                   |  none                                              | 4                | Saarthaks-MacBook-Pro.local    |
| sw_vers -productName   | It outputs the OS details                              |  -productName flag outputs the name of the OS      | 6                | macOS                          |
| sw_vers -productVersion| It outputs the OS details                              |  -productVersion flag outputs the version of the OS| 6                | 15.6                           |
| uname -r               | It outputs the kernel version                          |  -r flag outputs the release version               | 7                | 24.6.0                         |
| uname -m               | It outputs the kernel architecture                     |  -m flag outputs the machine architecture          | 8                | arm64                          |
| uptime                 | It outputs the amount of time the computer has been running since last restart                  |  none     | 10               | up 28 days,  6:51, 3 00.       |
| who | wc -l            | It outputs number of logged in users.                  |  -l counts the lines                               | 11               | 3                              |
| ifconfig | awk ''      | It outputs the ip addresses as per the condition in the awk script                   |  none                | 13               | lo0: 	127.0.0.1.         |
| grep -v                | It outputs the values that does not match the patter in ''                  |  -v flag means values that doesn't match the pattern | 21| User Accounts (130 total):   |



Section C

If block #1 checks if the 1-minute load average is greater than the number of cores

```bash
if [ "$(echo "$onemincheck > $cores" | bc)" -eq 1  ]; then
	((warning_counter++))
	echo "[WARNING] CPU load is high (load: $onemincheck, cores: $(sysctl -n hw.logicalcpu))"
else
	echo "CPU load is normal"
fi
```
It uses the basic calculator (bc) to determine which of the two is higher and then -eq to check the output is equal to 1.

If the branch is true, it prints the warning message and increments the warning counter

If the branch is false, it prints the normal message

If the number of logical CPUs was 10 and the average load was 10.33, bc would be true, which would be equal to 1, which would cause it to go down the true branch



If block #2 checks if the percentage of memory used is above 80%

```bash
if [[ "$used_percent" > 80 ]]; then
	exceeded_percent=$(awk "BEGIN {print $used_percent - 80}")
	((warning_counter++))
	echo "[WARNING] Memory usage is high ($exceeded_percent%)"
else
	echo "Memory usage is normal"
fi
```
It compares the used percentage with 80, returning true if the used percentage is higher

If the branch is true, it prints the warning message and increments the warning counter

If the branch is false, it prints the normal message

If the percentage were 61.5657, that would be greater than 80, which would cause it to go down the true branch



If block #3 checks if the percentage of swap space used is above 80%

```bash
if [[ "$swap_percent" > 50 ]]; then
	((warning_counter++))
	echo "[WARNING] Swap usage is high"
else
	echo "Swap usage is normal"
fi
```
It compares the swap space percentage with 50, returning true if it is higher

If the branch is true, it prints the warning message and increments the warning counter

If the branch is false, it prints the normal message

If the percentage were 31, that would be greater than 50, which would cause it to go down the true branch



If block #4 checks if you have any zombie processes

```bash
$stat ~ /^Z/ {count++}
END {
  if (count == 0)
    print "No zombie processes."
  else
	warning_counter++
    print "[WARNING] " count " zombie process(es) detected"
}
```
It compares the total number of zombie processes detected with 0, returning true if they are equal

If the branch is true, it prints the normal message

If the branch is false, it prints the warning message and increments the warning counter

If the count of zombie processes were 0, that would be equal to 0, which would cause it to go down the true branch




If block #5 checks if you have any zombie processes

```bash
if [ "$warning_counter" == 0 ]; then
	echo "All health checks passed"
else
	echo "$warning_counter warning(s) found. Review the sections above."
fi
```
It compares the value of the warning counter detected with 0, returning true if they are equal

If the branch is true, it prints the normal message

If the branch is false, it prints the warning message and tells the user to review the sections above

If the count of the warning counter was 0, that would be equal to 0, which would cause it to go down the true branch


Section D:

The main problem I ran into when writing the script was outputting the processes by the CPU in a tabular format. 
I tried to use the normal echo command to just output them in a table but it was very messy. It kept misaligning with the columns when I tried to output it.
I looked through a YouTube video on how to use awk scripts and pipeline them to the commands. I used the top command to get the top 5 processes, initialized PID header variable to 2 because 1 is the date and used regex to print the exact PID, CPU% and COMMAND in a clean tabular format until the count loop ran from 2 to 5.

Faulty output:
PID CPU% COMMAND
9473   9.0   top
1204    6.7     WindowServer
3014     3.1      launchd
2871   2.4   Google Chrome
745   1.8    kernel_task

Correct Output:
Top 5 Processes By CPU:
PID     CPU%   COMMAND
94765     9.0   top
  382     3.4   WindowServer
    0     2.8   kernel_task
94766     0.5   awk
93567     0.4   screencaptureui

I learned that using awk scripts make text manipulation and output much cleaner as well as decimal point calculations. It seemed unintuitive at the start but then I slowly understood the concepts and applied it thoroughly.
