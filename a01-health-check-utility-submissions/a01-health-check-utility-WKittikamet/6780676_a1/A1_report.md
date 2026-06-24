Platform: Ubuntu 22.04.4 in VirtualBox on Windows 11 host

### Section A — How to Use the Script

1. How to make the script executable and run it

To run the script, type ./health_check.sh
If that does not work, type chmod 755 health_check.sh 
This will make the file executable. Now you are able to run the file.

2. What each of the six output sections tells you and why it matters

Section 1 displays:

**Hostname:** The network name of the computer. It is essential as sort of an ID for your computer when connecting remotely across servers.

**OS Name and Version:** The name and version of your operating system. Knowing this is needed for checking if modern software is compatible with your system.

**Kernel Version:** The version of the core system bridging hardware and software. If a major security vulnerability drops, you check this first to see if you need to upgrade.

**CPU Architecture:** The type of processor you are using. You need to know this to know what can run on your computer.

**Uptime:** How long your computer has been continuously running since its last reboot. Depending on how long your computer is running, it could mean that the server recently crashed/rebooted or you are missing critical updates that require a restart. 

**Number of Users Logged I:** A count of active, live terminal sessions. If you need to reboot the server for maintenance, this tells you how many people are about to get kicked off the server.

**IP Address on Network:** Interfaces: The routing addresses used to talk to the machine. You need this to configure firewalls, whitelist database access, or figure out why a web server is unreachable.

**All User Accounts:** A list of human and system accounts. To see who is active in the server or which automated services are installed.

Section 2 displays:

**1-Minute, 5-Minute, and 15-Minute Load Averages:** Average number of processes that are either actively using the CPU or waiting in line (queued) to use it over those time frames. It shows you the trend of your server's stress.

**Number of Logical CPU Cores:** The total number of parallel processing paths available to the operating system. Depending on how many cores you have, it defines the threshold for "overloaded" (exceeding the amount of tasks your machine can do currently). Meaning that if the 1-minute load average exceeds your core count, there are now tasks waiting in queue.

**Top 5 Processes by CPU Usage:** A snapshot of the heaviest tasks running right now. The load average tells you that the system is suffering; this table tells you who is causing the suffering.
 
Section 3 diplays:

**Total, Used, and Free RAM:** The raw physical memory (hardware) installed and currently occupied. Useful to know for knowing your hard limits on what you could load into memory.

**Memory Usage Percentage:** How much RAM is being used currently. Useful to know how much RAM you can use currently.

**Swap Space (Total and Used):** Designated file or partition on your physical hard drive (SSD/HDD) that the OS uses as "fake RAM" when it runs out of physical memory. Tracking swap space tells you if your machine ran out of physical memory to use. It can also indicate performance drops.

**Top 5 Processes by Memory Usage:** The list of the heaviest memory consumers. If memory is at 99%, you need to know who the culprit(s) is(are).

Section 4 displays:

**df -h Output:** A table showing the total size, used space, available space, and mount location for every drive attached to the machine. Knowing when RAM fills up can help prevent things from slowing down or processes getting killed.

Section 5 displays:

**Total Number of Currently Running Processes:** The total number of active, sleeping, or blocked tasks occupying slots in the Kernel's process table. Every OS has a strict, hard-coded ceiling for how many processes can exist at once. If this total count gets too close to that limit, the system runs out of available PIDs.

**Count of Zombie Processes:** The total number of zombie processes. Zombie processes still have PIDs attached to them, so its important to know what processes are zombies and can get rid of them in order to free up space for more processes.

3. What each warning means in practice — under what real conditions would it fire?

Section 2:

**[WARNING] CPU load is high (load: X, cores: Y):** Tells you if your CPU is overloaded and there are tasks are waiting in queue. A warning like this could fire when DDoS Attack happens: A web server (like Apache or Node.js) suddenly receives thousands of concurrent HTTP requests, thus giving the CPU more tasks than it can handle in real-time and can crash the server.

Section 3:

**[WARNING] Memory usage is high (X%):** Tells you that you don't have much usable memory left currently. Might fire when you run too many programs.

**[WARNING] Swap usage is high** Tells you that you don't have much usable swap space left currently. A memory leak could happen on a backend app, leading to both physical RAM and Swap space being consumed, possibly to the point where 50% or more of Swap space is used, thus triggering the warning.

Section 4:

**[WARNING] Disk space low on <mountpoint> (<use%>):** Tells you when a specific filesystem crosses the 80% capacity threshold. An example scenario for this warning triggering would be running a web server that logs every single time a user visits the page, but forgetting to deletes old logs leading to .log file that slowly grows in size eating up the disk space.

Section 5:

**[WARNING] X zombie process(es) detected:** Tells you how many zombie processes there are. A major application running on your server has a severe structural bug, causing processes to lingering and take up unintended process space.

4. One concrete scenario in which you would actually use this script (not a hypothetical — describe a realistic situation from your life as a student or developer)

A student runs this script to check on their remote university lab server before running a heavy physics simulation. The script immediately alerts them that the server is currently unusable because another student's crashed program has left disk space completely full at 100% and leaked 50 zombie processes.

---

### Section B — Command Reference Table

| Command / tool | What it does | Key flag(s) you used | Line # in script | Sample output from your machine |
|---|---|---|---|---|
| 'hostname' | Prints the name of system host | | 5 | ThrashMachine |
| 'name -s' | Prints the OS kernel name | '-s' prints kernel name only | 6 | Linux |
| 'tr -s ' '' | Replace every sequence of whitespace characters with a single space | '-s' specifies repeated characters | 6 | |
| 'lsb_release -r' | lists the release version of the current Linux distribution | '-r' for version release | 6 | Release:        24.04 |
| 'cut -d: -f2' | Prints the second column of a line split between every ':' | '-d:' to designate where to cut, '-f2' for column 2 | 6 | |
| 'uname -r' | Prints the kernel version | '-r' prints kernel version only | 7 | 6.6.87.2-microsoft-standard-WSL2 |
| 'uname -m' | Prints CPU architecture | '-m' prints CPU architecture only | 8 | x86_64 |
| 'uptime' | Prints 1,5,15 minute load averages | | 9 | 15:12:10 up 55 min,  1 user,  load average: 0.00, 0.00, 0.00 |
| 'who' | Prints users who are currently logged in | | 10 | trash    pts/1        2026-05-23 14:14 |
| 'wc -l' | Prints the amount of lines of file/output | '-l' prints the the number of lines | 10 | 1 |
| 'echo -e' | Prints a message | '-e' allows special characters to be printed | 11 | |
| 'ip -o addr' | Prints IP address on each network interface | '-o' prints each address on a single line, 'addr' prints addresses | 11 | |
| 'cut -d: -f1 /etc/passwd' | Prints all user accounts on the machine | '-d:' labels ':' as the delineater, '-f1' prints column one | 12 | |
| 'cut -d, -f3-' | separates the line by each ',' and prints column three and onward | '-d,' labels ',' as the delineater, '-f3-' prints columns three and onward | 20 | |
| 'cut -d, -f$i' | separates the line by each ',' and prints the i-th column | '-d,' labels ':' as the delineater,, '-f$i' prints the i-th column | 20 | |
| 'nproc' | Prints the number of logical CPU cores | | 22 | 20 |
| 'cut -d. -f1' | separates the line by each '.' and prints the first column | '-d.', '-f3-'  | 24 | |
| 'ps -eo pid,%cpu,args --sort -%cpu' | Prints a list of processes with PID, CPU% and COMMAND sorted by CPU% | '-eo' prints all processes and enables custom format, '--sort' enables sorting the list | 33 | |
| 'head -6' | Prints the first 6 lines of an output/file | '-6' sets the number of lines printed | 33 | |
| 'free -m' | Prints total, used, annd free RAM and swap space | '-m' displays the amount of RAM and swap space in MB  | 37 | |
| 'sed -n 2p' | Prints the second line of an output/file | '-n 2p' prints only the second line  | 37 | 7773 |
| 'cut -d ' ' -f2' | separates the line by each ' ' and prints column two | '-d ' '' labels ' ' as the delineater, '-f2' prints column two | 37 | |
| 'bc' | Enables mathematical calculation | | 43 | |
| 'df -h' | Prints the amount of disk space available | '-h' prints in a human-readable output | 70 | |
| 'sort -hr -k 5' | Sorts output by human readable numbers, starting from the largest, on column 5 | '-hr' specifies human readable sizes and a reverse sort, '-k 5' sorts from column 5  | 71 | |
| 'sed -n "${i}p"' | Prints the i-th line of an output/file | '-n "${i}p"' prints only the i-th line | 74 | |
| 'tr -d '%'' | Deletes all patterns of '%' | '-d' deletes patterns | 74 | |
| 'ps aux' | Prints every process of the system | 'aux' displays every process of the system | 84 |  |

### Section C — Conditional Logic Walkthrough

---

**If block #1 — \<Checks whether the 1-minute load average exceeds the number of CPU cores in the system\>**

```bash
if (( X > Y )); then
	echo -e "[WARNING] CPU load is high (load: $X, cores: $Y)\n"
	(( warnings += 1))
else
	echo -e "CPU load is normal\n"
fi
```

- **Condition:** We are comparing the 1-minute load average (X) and the number of CPU cores in my system (Y). 'true' means that the 1-minute load average is more than the number of CPU cores in my system.
- **True branch:** Warns the user that the CPU is being "overwhelmed" and task are in queue. The total number of warnings then increase by 1.
- **False branch:** Informs the user that the CPU load is normal.

------

**If block #2 — \<Checks whether memory usage is high (>80%)\>**

```bash
if (( mem_use_int > 80 )); then
	echo -e "[WARNING] Memory usage is high ($mem_use%)"
	(( warnings += 1))
else
	echo "Memory usage is normal"
fi
```

- **Condition:** We are checking if memory usage is above 80%. 'true' means memory usage is above 80%.
- **True branch:** Warns the user that they are using a high amount of memory. The total number of warnings then increase by 1.
- **False branch:** Informs the user that the amount of memory currently being used is at a normal level.

---

**If block #3 — \<Checks whether swap space usage is high (>50%)\>**

```bash
if (( swap_use_int > 50 )); then
        echo -e "[WARNING] Swap usage is high\n"
	(( warnings += 1))
else
        echo -e "Swap usage is normal\n"
fi
```

- **Condition:** We are checking if swap space usage is above 50%. 'true' means swap space usage is above 50%
- **True branch:** Warns the user that the system is using a high amount of swap space. The total number of warnings then increase by 1.
- **False branch:** Informs the user that the swap space usage is at a normal level.

---

**If block #4 — \<Checks the amount of disk space used/left\>**

```bash
if (( usage > 80 )); then
	echo -e "[WARNING] Disk space low on $mount ($usage%)"
	(( warnings += 1))
fi
```

- **Condition:** We are checking if disk space usage is above 80%. 'true' means that a high amount (>80%) is being used.
- **True branch:** Warns the user that disk space is low, and then shows how much disk space is being used. The total number of warnings then increase by 1.
- **False branch:** Does nothing.

---

**If block #5 — \<Checks if the i-th process is in a zombie state\>**

```bash
stat=$(ps aux | sed -n "${i}p" | tr -s ' ' | cut -d ' ' -f8)
if [ "$stat" = "Z" ]; then
                (( zomb +=1 ))
        fi
```

- **Condition:** We are checking if the current state of the i-th process is equal to "Z": zombie state. 'true' means that the i-th process is in a zombie state.
- **True branch:** We increment the amount of zombie processes by 1.
- **False branch:** Does nothing.

---

**If block #6 — \<Checks if there are any zombie processes\>**

```bash
if (( zomb > 0 )); then
	echo "[WARNING] $zomb zombie process(es) detected"
	(( warnings += 1))
else
	echo "No zombie processes"
fi
```

- **Condition:** We are checking if the amount of zombie processes (zomb) is greater than 0. 'true' means that the system has zombie processes.
- **True branch:** Warns the user that their system as an amount (zomb) of zombie process in their system. The total number of warnings then increase by 1.
- **False branch:** Informs the uset that there are no zombie processes.

---

**If block #7 — \<Checks if there were any warnings after the health check\>**

```bash
if (( warnings > 0 )); then
	echo -e "$warnings warning(s) found. Review the sections above."
else
	echo -e "All checks passed."
fi
```

- **Condition:** We are checking if the amount of warnings received by the health check is greater than 0. 'true' means that the health check has detected some problems about your system.
- **True branch:** Informs the user that they have an amount (warnings) of warnings according to the health check.
- **False branch:** Informs the user that their system has passed the health check with no warnings.

---

### Section D — Learning Log

In this assignment, I was tasked to create a script that would inspect my own machine and provided a health report of my machine.

This assignment was, for lack of a better term, a "baptism in fire" for shell scripting for me.

Comapred to Python and Java, which I've learned before, this language was way more arcaic and nonsensical (at least from my persepctive).

It is especially infuriating to me how so many things require very specific formatting. Making variables was so annoying as you had to have no spaces between the name, =, and $

Aside from that, it's quite hard to remember what commands to use as its so confusing sometimes trying to memorize what the names mean and what each key flag signify.

The main, and most of the, errors during this assignment were syntax related. Aside from the aformentioned troubles I had with variables, there were also troubles with math related functions.

Conditionals like '(( mem_use_int > 80 ))' or math functions like scale=2; or bc either had me confused on what i did wrong or how i was going to be able to pull this off.

Thankfully it was somewhat easy to find commands used for calculation by some simple google searches and reading manpages. Checking for exceeds of certain percentages was kind of tricky, as i had no idea how to take a decimal and put it into something usable for the conditional I previously provided.

I ended up using what I knew before I just used cut. Before the fix, I was using the raw mem_use value like this: (( mem_use > 80 )). Then I thought I had to give 80 the same amount of decimal places as mem_use, so I did this (( mem_use > 80.00 )). After that didn't work, I thought it would be easier to just cut off the decimal point in mem_use.

So I did mem_use_int=$(echo "$mem_use" | cut -d. -f1) and made the conditional like this: if (( mem_use_int > 80 )); then 

Overall, while I did find discovering how to tackle each section a little more fun than annoying, it was nevertheless tedious at some parts given the arcaic nature of shell scripts.
 
