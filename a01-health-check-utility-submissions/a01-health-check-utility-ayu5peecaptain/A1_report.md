Platform: macOS 26.2 on M4 Macbook Air
=== **How to make the script executable and run it** ===
	
	In order to make the script executable and run it, we have to check if:
1. the syntax is correct
2. Adjust the permission with chmod +x healthCheck.sh
3. Run and test with echo to see if it outputs the expected result. <./healthCheck.sh>

=== **What each of the six output sections tells you and why it matters** ===
	
	Each section in health check is very useful when we want to diagnose our computer to see
if it is running just fine. Let's break down section by section:

	The first section: System Information. This section tells you what your machine's os is,
its version, numbers of users, IP address, and hostname. Basically, it shows the overview of the
system. This section is important because we need to know what our machine is first before creating
something to make it the most compatible for any program we build. For example, we cannot run a 
window program on macOS, that's why we need to check the machine's os first; therefore, we know 
what to make it work on this machine. 

	Secondly, "CPU Health". This section tells you about the load average of the CPU, how many
core it has, and to check if the CPU workload is normal. Moreover, it provides the top 5 most 
processes by the CPU to detect what process or what program is consuming most on our machine's
resources. I think this section is important in terms of the workload the CPU can do. Therefore, we
would know how heavy we can put to the machine, so that it can still run properly and optimal.

	Next is "Memory Health". After we check our CPU condition, checking memory is also important
part. Here, we display the overview of our memory's resources, such as its total size, total used 
memory, and free memory. There is also swap usage part or paging space. We can check over that part
as well; however, my machine does not have it; therefore, I cannot implement it to my script. Lastly,
it provides top 5 processes -- what consume most of our machine's memory. Its importance is that
we can be able to allocate processes to the memory in the most optimal way, meaning that we won't 
full load or leave it too much space so that might cause a bottleneck on our system. 

	The next section is "Disk Health". This is where we check the condition in our machine's 
storage. In this section, we can see if our storage has free space or is running out of space through
its capacity with percentage as an indicator from each filesystem. This is important in terms of 
the available space we create something on our system. We would not be able to store anything if
it has little space. 

	Last but not least, we have "Process Health", which is a section that we go through all the
processing unit on our machine. Moreover, we can check if there is a zombie process on our machine.
Additionally, zombie process is a process that is waiting for the parent to acknowledge. If there are
too many zombie process, so our machine is in a tight situation, meaning that it might run out of
space for any specific new processes. In my opinion, it's like a car park with limited slots. A new
car coming to park is a new process. And the zombie processes are the parked-broken car, which
cannotbe removed or kill it because it is already dead. If this car park full, OS won't be able to 
create new process. This is a matter section because we can monitor the number of processes on our 
machine. If there are too many processes running, our machine might be slow, or if there are too many
zombie processes, our machine is not running on its most optimal way. Therefore, we can optimize 
our creation based on this information. 

	Finally, we summarize in the final section if there is a warning appear in our script. In
addition, I added section 7, which is tcp connection. Basically, we count the number of active tcp 
connection on our machine and display it.

=== **What each warning means in practice -- under what real conditions would it fire** ==
	
	1. CPU load warning: it fires whens 1-minute load average exceeds the number of CPU cores. 
To illustrate, we can think of a machine running multiple heavy tasks simultaneously -- compiling
code, video rendering, or running a local server under heavy traffic. We cannot do any more process
if the load exceeds our CPU cores. It's like having 5 tasks to do , but there is only 2 people to 
perform at a time. 

	2. Memory warning: it fires when RAM usage exceeds 80%. For example, too many browser tabs 
open, running heavy IDEs, or memory leaks in a program -- system may start using slow swap space, 
which will make our machine runs slower that its usual. 

	3. Disk space warning: It fires when any disk partition exceeds 80% capacity. For instance, 
large log files accumulating, video/photo storage filling up -- app may crash and new files can't be
saved. We always need some space left for the program to run smoothly.

	4. Zombie process warning: It fires when any zombie process is detected. For example, poorly
written programs that create child processes but never call wait() -- too many zombies fill up the 
PID table. If there is a hugh of number of zombie processes, OS can not create any new process.

	5. TCP connection warning: It fires when active TCP connection exceed 50. For instance, too 
many browser tabs opened, running a local dev server under load, or a possible DDoS attack -- 
connections left open without closing. 

== **One concrete scenario in which you would actually use this script** == 
	
	I think we will need to use this script when we need to run a certain program we created on
a certain remote server. Because each machine has their own different spec, OS, capacity. Therefore, 
this script will be helpful to inspect the remote server's machine we are trying to test on.   

=== Command Reference Table === 
1. echo
Lines: 	      5, 7, 10, 12, 14, 16, 18, 20, 23, 27, 30, 34, 44, 47, 51, 53, 56, 63, 65, 67, 69, 73, 76, 82, 84, 87, 96, 99, 101, 105, 107, 110, 113, 124, 127, 130, 132, 134, 136, 138, 140
What it does: Prints text to the terminal. Used throughout the script to display labels, section headers, and status messages
Key flags:    -e enable escape sequences like \n / -n no trailing newline (keeps output on same line)
Sample output:=== System Information === / Hostname:  MacBook-Air

2. hostname
Lines: 		7
What it does:   Prints the name of the current machine on the network
Key flags:	-
Sample output:  MacBook-Air.local

3. sw_vers
Lines: 		9
What it does:	Mac-specific command that prints the OS version information including product name and version number
Key flags:	None used — output piped to cut and sed
Sample output:	macOS / 14.5

4. cut
Lines: 		9, 22, 24, 33, 41
What it does:	Extracts specific fields or characters from each line of input using a delimiter
Key flags:	-d set delimiter (e.g. : or ,) / -f select field number
Sample output:	root / daemon / nobody / _spotlight

5. sed
Lines: 		9, 33, 34, 88, 89, 90
What it does:	Stream editor — finds and replaces text patterns, or deletes lines matching a pattern
Key flags:	s/old/new/g substitute / /pattern/d delete matching lines
Sample output:	1.23/4.56/7.89

6. head
Lines: 		9, 41, 52, 83, 89, 90
What it does:	Displays the first N lines of a file or input stream 
Key flags:	-n specify number of lines to show
Sample output:  PID  %CPU COMMAND /   123  45.2 Chrome /   456  12.1 Spotify

7. paste
Lines: 		10, 26
What it does:	Merges lines from files or stdin. In serial mode, joins all lines into one single line with a delimiter
Key flags:	-s serial mode (merge all lines into one) / -d set delimiter between merged lines
Sample output:	macOS 14.5 / root, daemon, nobody, _spotlight

8. uname
Lines: 		12, 14
What it does:	Prints system information about the kernel and hardware architecture
Key flags:	-r kernel release version / -m machine hardware architecture
Sample output:	23.4.0 / arm64

9. uptime
Lines: 		16, 33
What it does:	Shows how long the system has been running, number of users, and CPU load averages for 1, 5, and 15 minutes
Key flags:	None used — raw output piped to cut and sed
Sample output:	10:09 up 2 days, 3:42, 2 users, load averages: 1.23 4.56 7.89

10. who
Lines: 		18
What it does:	Lists all users currently logged into the system with their login time and terminal
Key flags:	None used — output piped to wc -l to count users
Sample output:	thatchaphon console May 14 08:00

11. wc
Lines: 		18, 103
What it does:	Word count utility — counts lines, words, or characters in input
Key flags:	-l count lines only
Sample output:	2 / 187

12. ifconfig
Lines: 		20
What it does:	Displays network interface configuration including IP addresses for all active network adapters
Key flags:	-u show only active (up) interfaces
Sample output:	en0 192.168.1.10 / lo0 127.0.0.1

13. awk
Lines: 		20, 59, 60, 89, 90, 102, 125
What it does:	Pattern scanning and text processing tool — processes input line by line and extracts or transforms specific fields
Key flags:	{print $N} print field N / /pattern/ match lines by pattern
Sample output:  en0 192.168.1.10 / PhysMem 8192M

14. grep
Lines: 		22, 24, 59, 60, 102, 125
What it does:	Searches input for lines matching a pattern and prints or counts them
Key flags:	-c count matching lines / -n show line numbers
Sample output:	42 / 0

15. sysctl
Lines: 		37, 40, 58
What it does:	Reads kernel parameters — used here to get CPU core count and total RAM size
Key flags:	-n print value only (no key name)
Sample output:	8 / 17179869184

16. printf
Lines: 		42
What it does:	Formats and prints output with precise control — here used to round a float to nearest integer
Key flags:	%.0f format as float with 0 decimal places (rounds)
Sample output:	2

17. ps
Lines: 		52, 83, 102, 103
What it does:	Lists currently running processes with details like PID, CPU usage, memory usage, and status
Key flags:	-A all processes / -r sort by CPU / -c command name only / -o custom output columns / aux all users verbose
Sample output:  PID  %CPU COMMAND /   891  23.4 Chrome /   234   8.1 Python

18. top
Lines: 		59, 60
What it does:	Real-time process monitor — here used in non-interactive mode to get a single snapshot of memory usage
Key flags:	-l 1 run only 1 iteration (non-interactive snapshot)
Sample output:	PhysMem: 8192M used, 4096M unused

19. tr
Lines:		59, 60
What it does:	Translates or deletes characters from input — here used to strip non-numeric characters
Key flags:	-c complement (invert selection) / -d delete matching characters
Sample output:	8192 / 4096

20. df
Lines: 		88, 89, 90
What it does:	Displays disk space usage for all mounted filesystems including total, used, available, and percentage
Key flags:	-h human-readable sizes (KB, MB, GB)
Sample output:	Filesystem  Size  Used  Avail  Use% / /dev/disk1  500G  320G  180G  64%

21. sort
Lines: 		89, 90
What it does:	Sorts lines of text input numerically or alphabetically in ascending or descending order
Key flags:	-n numeric sort / -r reverse (descending) / -nr numeric descending
Sample output:	64 / 32 / 12

22. netstat
Lines: 		125
What it does:	Displays active network connections, routing tables, and interface statistics
Key flags:	None used — raw output piped to awk and grep to count TCP connections
Sample output:	tcp4  0  0  192.168.1.10.52341 / tcp4  0  0  192.168.1.10.52342

=== **Conditional Logic Walkthrough** ===
--- 1st condition from Section 2 ---

totalCore=$(sysctl -n hw.logicalcpu)
one_min_load=$(head -n 1 avgload.txt | cut -d ' ' -f1)
one_min_load_int=$(printf "%.0f\n" $one_min_load)
if [ $one_min_load_int -gt $totalCore ]; then
echo "[WARNING] CPU load is high (load: $one_min_load_int, cores: $totalCore)"
$((warningCount ++))
else
echo -e "CPU load is normal\n"
fi

In this conditional statement, we try to check if the amount of workload exceeds our CPU core. 
If it is true, it will fire warning that CPU load is high. On the other hand, if it is false, it will
print that CPU load is normal. For example, if our CPU has 8 cores, but the amount of workload exceeds
total CPU cores like 8.5 or 9 (one minute load) such as running a AAA game and Blender rendering
simultaneously, it will fire a warning. 

--- 2nd condition from Section 3 ---

if [ $percentUsage -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($percentUsage %)"
    $((warningCount ++))
else
    echo "Memory usage is normal"
fi

In this conditional statement, we check if the number of RAM usage exceeds 80%, it will trigger a
warning. If not, it will say Memory usage is normal. For example, we opened many browser tabs, which
consume a lot of memory, it might exceed RAM usage (>80%), so that our condition triggers a warning.
  
--- 3rd condition from section 4 ---

if [ $percentDISK -gt 80 ]; then
    echo "[WARNING] Disk space low on $mountPoint ($percentDISK %)"
    $((warningCount ++))
else
    echo "Disk space is normal"
fi

This condition is similar to the 2nd condition. We are trying to check if the disk usage exceeds 80%.
If true, it will trigger a warning. If not, it will just print "Disk sapce is normal". For example, 
we may have stored a lot of hefty files on our machine, such as games or video files. If the storage
is over 80% consumed, it will trigger the warning.

--- 4th condition from section 5 ---
 
if [ $zombieNum -gt 0 ]; then
    echo '[WARNING] $zombieNum zombie process(es) detected '
    $((warningCount += zombieNum))
else
    echo "No Zombie Process"
fi 

In this condition, we are trying to detect zombie processes. If there is at least one zombie process,
it will trigger the warning. If no zombie process detected, it will print "No Zombie Process". For 
instance, in PID column, there is a status call "Z", which is a zombie process. If it has been found,
it fires a warning. 

--- 5th condition from section 6
 
#if [ $warningCount -gt 0 ]; then
#    echo "$warningCount warning(s) found. Review the section above"
#else
#    echo "All checks passed"
#fi

In this condition, we are checking if there is a warning triggered in our script. If there is at least
one of them, the number of warning will be printed. If false, it will approve that all checks are passed.
It's basically a summary to our health check script. To illustrate, we might find one zombie process
on our machine, that causes a warning, and will make the first condition true and print the number 
of warning on the screen to let the user inspect where it occurs.

--- 6th from section 7 ---
if [ $tcpCount -gt 50 ]; then
    echo "[WARNING] TCP Connection exceed 50 connections ($tcpcount)"
    $((warningCount ++))
else
    echo "TCP Connection is normal"
fi


In this condition, we are checking the number of active tcp connection. If it exceeds 50, it will trigger
the warning. If not, it will print "TCP connection is normal". For example, if we connect to too many
server, which might exceed the specified max tcp connection [50], it will fire a warning.

  
=== **Learning Log** ===
So, in this bash script, I'm trying to check all the machine's condition, such as the system information to see:

- what the hostname is
- what the OS is
- what the kernel version is
- the architecture of the CPU
- how long it has been running

Moreover, we also want to see:
- the number of user log in
- the IP address
- the number of user accounts

The rest are CPU health, like how heavy the CPU loading, what are the top 5 processes. We are also trying to check the memory health to see:
- the total RAM 
- how much has been used
- how much free space is left to use

For the next one, we are trying to check our disk health to see how much capacity is left on our machine.
We are trying to summarize the total processes on our machine,
and check if there is a zombie process. 
Moreover, we are also checking the number of active TCP connections on our machine. 
Lastly, we summarize if our overall machine condition is all passed. If not, it will print out a warning so that we can inspect what seems to be wrong in our system.

Most of the errors I have run into were syntax errors 
because sometimes I use the wrong key flags or I pipe it to a wrong command 
that doesn't give the output that I was expecting for.
Moreover, as I need to output the very detailed information from a specific command, it requires a lot of pipe commands to use in this script. 
As I don't know every command, it's really a big hiccup that I need to overcome by  myself. 

The approach I used to investigate it is that I use a website called GeeksforGeeks to inspect or
read the documentation about specific commands. That really helps me a lot in terms of trying to connect every command together. 
At the end of the day, I manage myself to not use AI but to be able to learn each command by myself based on the information on the Internet.

Speaking of the fix I tried to solve earlier, there was a problem (actually every section) in an output that I was expecting. 
I couldn't make it right because I didn't know what the specific bash command to use or the specific key flags I need to use.
So I go on the Internet, especially that website I mentioned earlier, 
GeeksforGeeks, and I try to connect it all together in order to get the expected output. Consequently, I was able to give or print the correct output
using any command I know, especially AWK or SED or TR. They are very useful in order to get the output that really requires a lot of Specification.

At the end of the day, I was able to write a bash script that can work properly without the need to use AI to write code for me. 
And that really made me surprised because I thought that I would never get it done without using AI, but This assignment really proved to me that I'm wrong. 
And I learned a lot from this assignment, so really thanks to the professor for specifying this condition not to use AI. 
One most important thing that I have learned is that I cannot make or learn hard topics at a fast pace, because in reality it makes my learning process become slower if I want to make it faster. 
So, going slow, read through the documentation thoroughly. That might be a lot slower, but it makes me learn faster in the long run. 

- Thatchaphon Panyajamorn 6781573 

    

