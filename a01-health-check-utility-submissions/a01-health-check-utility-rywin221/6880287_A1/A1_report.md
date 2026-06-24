Platform: Ubuntu 24.04.1 LTS in WSL 2 on Windows 10 host 

#Section A:

How to make the script executable and run it:
	
	To get the script to work, you need to give health_check.sh permission to run on your computer fist.
	
		chmod +x health_check.sh 
	 
	The code above will set the permission so that it can be executed.
	Then run the code by typing
		
		./health_check.sh
	
	This will run the code.

What each of the six output sections tells you and why it matters:
	
	Section1: This section shows you the basic system information about your pc, such as the hostname, 
	the Operating System you are using, kernal version, CPU architecture, uptime, numbers of users currently logged in, 
	IP adress on each network interface, and the number of user accounts on the machine.
	This section is a great quick check about the machine that you are using. 

	Section2: This section shows information about your CPU, such as the load averages(1 minute, 5 minute, 15 minute) of your CPU,
	The amount of cores your CPU has, and your top 5 processes chart by CPU usage on your device. The Chart contains the PID,
	CPU usage in percentages and the command name of the processes.
	This section tells if your computer is under heavy stress, and have more tasks than what the CPU can currently handle.
	
	Section3: This section shows information about your device memory, such as the total, used, and free RAM in your device.
	The section displays the memory usage of RAM as percentages, and the toal, used, usage in percentages for your swap space.
	It also provides a top 5 processes by memory usage chart for you. The chart contains the PID, memory usage in percentages, 
	and the command name of the processes.This section will show if your device is heavily multitasking, 
	or running memory-heavy apps which can make your system slower.
	
	Section4: This section tells you about your device storage.It shows all your hard drives and mount points along with its names,
	sizes, used space, available space, where its mounted on, and usage in percentages. This section is useful because it shows
	the amount of spaces you have left in each drives and mount points. 
	
	Section5: This section shows information about processes in your device. It shows to total number of currently running processes,
	and the number of processes that are in zombie state. This section is great because it can catch software bugs,
	and can prevent the system from crashing due to the zombie processes consuming all the available PIDs. 

	Section6: This section collects any warnings from all other sections. It counts the warnings any displays how many are there. 
	This is a great quick section to look if everything in your system is great or not.
	
What each warning means in practice--under what real conditions would it fire:
	
	Section2: [WARNING] CPU load is high (load: X, cores: Y)
	This means your CPU is overloaded with more tasks than it can handle.
	This warning fires if your 1-minute load average exceeds the number of your CPU cores.

	Section3: [WARNING] Memory usage is high (X%)
	This means your computer is trying to run too many programs and is running out of room.
	This warning triggers when the memory usage as a percentage exceeds 80%.

		  [WARNING] Swap usage is high
	This means your swap space usage, your backup space,is more than what it should normally be.
	This warning triggers when swap usage is more than 50%.

	Section4: [WARNING] Disk space low on <mountpoint> (<use%>)
	This means your hard drive or mount point is low on space.
	This happens when the usage percentage exceeds of that drive or mount point exceeds 80%.

	Section5: [WARNING] X zombie process(es) detected
	This means that there are zombie processes detected (a dead child process that never got their PID cleared)
	This triggers when zombie process are detected after running "ps aux | awk '$8 ~ /Z/'
	
One concrete scenario in which you would actually use this script:
	
	Because I'm a Computer Science student, I have to write and test a lot of code on both my PC and MAC laptop.
	Sometimes if I accidentally write and run some kind of an infinite loop, I wouldn't notice anything and my device would starts 
	to slow down significantly. To fix the problem easily, I can just run this shell script to look for things that are slowing
	my pc down, like using a lot of RAM space or filling up my disk space. I also can use it to check if the program created
	zombie processes that might eventually freeze my computer.

#SectionB

	Command/Tool        What it does            Key flag(s) used        Line in script        Sample output

	echo	          print text in terminal         none                    6                === System Information ===
        hostname          give the system hostname       none                    7                DESKTOP-G2RQ5QR
	uname             give the OS name               -s                      9                Linux
	uname             give the CPU architecture      -m                      13               x86_64
	uptime            give human readable uptime     -p                      15               up 12 hours, 17 mins
	who               show logged-in users           none 	  	         17               none(i use a VM)
	wc                count lines                    -l                      17               0 
	ip                show ip adress info from addr  -o                      19               12:eth0: 192.163.1.415(really long) 
			  in one line                        
        awk               extracts fields using          -F                      28               0.52 / 0.58 / 0.59
			  seperator                    
	sed               remove the part after /        none                    19               etho: 192.163.1.415          
	paste             join lines using comma         -sd,-                   21               root,daemon-bin,sys-sync...               
	printf            print text                     none                    20               IP adress: 
	uptime            give system load averages      none                    28               Load average (1m /5m / 15m): 0.52/0.58/0.59
	nproc             give amount of CPU cores       none                    30               16
	awk               do the calculation             none                    32               1600
	head              show first 5 lines             -5                      42               Top 5 processes by CPU
					                                                          PID CPU% COMMAND
                                                                                                  59  0.0  /init
        free              show memory usage in MB        -m                      53               Total: 42900 MB
                                                                                                 (it went through grep and awk)     
	grep              find lines that have Mem:      none                    53               Mem: 42341 13424 ...      
	wc                count zombie process           -l                      109              0
	ps                list all running process       none                    107              Total process: 7 (went through wc -l)
	df                display disk usage human read  -h                      93               filesystem size used...
												  roots      201G 172G
	read              read line into variable        none                    94               none(it just puts those into the while loop)
	grep              remove the header line         -v                      107              Total processes: 7 
												  (if it includes the header it will be 8)
#SectionC

	if [ "$onem_load" -gt "$Nproc_times_hundred" ]; then
		warnings=$((warnings +1))
		echo "[WARNING] CPU load is high (load: $onem_normal, cores: $Nproc)"
	else
		echo "Cpu load is normal"
	fi
	
	Condition: It compares the 1-minute CPU load x100 and numbers of CPU cores x100
	True branch: print that the cpu load is high along with the 1 minute load avg and the amount of your cores and plus the warnings by 1
	False branch: print out that the cpu load avg is normal 
	Trigger example: If the 1-minute CPU load avg is 17(before x100) it would trigger for me because I have 16 cores.
	
	
	
	if [ $percen_usage_x10 -gt 800 ]; then
		warnings=$((warnings + 1))
		echo "[WARNING] Memory usage is high ($percen_usage%)"
	else
		echo "Memory usage is normal"
	fi
	
	Condition: It checks if the RAM usage in percentage is more than 80 (x10 on both sides to remove decimals)
	True branch: It warns the memory usage is high along with the percentage and plus the warnings by 1
	False branch: Print out that the memory usage is normal
	Trigger example: My memory usage is 89%, this will triggers and warns me.
	
	
	
	if [ $swap_usage_x10 -gt 500 ]; then 
		warnings=$((warnings + 1))
		echo "[WARNING] swap usage is high"
	else
		echo "swap usage is normal"
	fi

	Condition: It checks if the Swap usage exceeds 50 percent or not (x10 both sides)
	True branch: It warns that the swap usage is high and plus warnings by 1
	False brach: Print out that the swap usage is normal
	Trigger example: If the swap usage of my computer is 70%, this will trigger.
	
	
	if [ $usage -gt 80]; then
		echo "[WARNING] Disk space is low on $mount_point ($usage)"
		warnings=$((warnings + 1))
	fi
	
	Condition: It checks if the disk space for that specific disk is higher than 80% or not
	True branch: Triggers a warning that the disk space is low along with showing the percentages and the mount_point and plus warning by1
	False branch: nothing happens
	Trigger example: If my drive c: disk usage is 81%, this will trigger.
	
	
	if [ "$zp" -gt 0 ]; then
		warnings=$((warnings +1))
		echo "[WARNING] $zp zombie process(es) detected"
	else
		echo "No zombie proceses"
	fi
	
	Condition: It checks if there are any zombie processes
	True branch: warns the amount of zombie processes there are and plus the warnings by 1
	False branch: prints out no zombie processes
	Trigger example: if theres any zombie processes in my PC at all, this will trigger.
	
	
	if [ $warnings -gt 0 ]; then
		echo "$warnings warning(s) found. Review the sections above."
	else
		echo "All checks passed"
	fi
	
	Condition: It checks if there are any warnings in other section at all
	True branch: print out that there are warnings and print the exact amount of warnings.
	False branch: print out that its all passed.
	Trigger example: If I have 1 warning about my Disk space being low, this will trigger.


#SectionD
	
	One problem that I encountered was I did not know how I would extract out the information from the ram chart(free -m)
	At first when I tried to take it out my using
 
	ram_total=(echo $ram | awk {print $2}')
	
	but I noticed that the chart looks really weird because its in a straight line. When I tried printing the results are weird and 
	not accurate at all, sometimes the number will allign with what I put in $# and sometimes I will print out words like Total.
	I then look at slides and the code from hint and realized that maybe its inaccurate because I forgot to put in "". 
	After I fixed it, everything is in a easy to understand chart but I encountered another problem
	
	
	ram_total=$(echo "$ram" | awk '{print $2}')
		
	It gave me inputs like the header or things that I didnt want.
	
	I then went to look at the class slides and hints from the below and saw that maybe I can fix the problem by using grep -v
	which can be used to remove the line that we dont want and print everything else so i tried
	
	
	ram_total=$(echo "$ram" | grep "Mem:" | awk '{print $2}')

	I learned that "" is really important and should always be put for a variable because the output might totally be different 
	even though it looks like a small, uninportant mistake. I also learned that I can not only use grep to search and print what I want,
	but also search to filter it out.
