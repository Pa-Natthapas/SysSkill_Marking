# A1 Report — System Health Check Script
Platform: macOS 26.5 on Apple Silicon M1 MacBook Pro
Student ID: 6880233

## Section A — How to Use the Script

Firstly we have to set the script to chmod +x to give it executable permission, so that when ./health_check.sh runs when we use it. This ./ tells the terminal to look at the current folder. The section is the basic information about the system like the Operating System and its version who are logged in, how long it has been running. Section 2 contains the CPU information to check if the CPU is overloaded, and see how many tasks are in queue. Section 3 is to check if RAM is full, and if RAM is full it begins to use Virtual memory as storage from the disk acts as a temporary RAM, but is slower. Section 4 is to check how much of the hard drive is filled up. Section 5 is to check if there are any Zombie processes that are orphans and needs parents to come and be cleaned up. Section 6 is the network connection how much connections are made. Section 7, a run down summary of any problems found in any of the 6 sections. The swap warning fires when 50% or greater swap memory is at use, which happened today while testing because the Zen browser was using up a lot of RAM. The disk warning arises when a filesystem is over 80%, which was also fired because of 82% usage. I would run this code again next time if i ever feel like any processes are slow especially as I am transitioning from Google to Zen browser

## Section B - Command Reference Table

| Command | What it does | Key flag | Line # | Sample output |
|---|---|---|---|---|
| `hostname` | Prints the machine hostname | none | 5 | 192.168.0.103 |
| `sw_vers -productName` | Prints the macOS product name | `-productName` | 6 | macOS |
| `sw_vers -productVersion` | Prints the macOS version number | `-productVersion` | 7 | 26.5 |
| `uname -r` | Prints the kernel version | `-r` | 8 | 25.5.0 |
| `uname -m` | Prints the CPU architecture | `-m` | 9 | arm64 |
| `who` | Lists users currently logged in | none | 10 | shriramsrinivasan console |
| `wc -l` | Counts number of lines | `-l` | 10 | 2 |
| `uptime` | Shows how long system has been running and load averages | none | 13 | up 8 days, 5:10 |
| `sysctl -n hw.logicalcpu` | Prints number of CPU cores | `-n` | 21 | 8 |
| `sysctl -n hw.memsize` | Prints total RAM in bytes | `-n` | 31 | 8589934592 |
| `vm_stat` | Prints memory page counts | none | 35 | Pages active: 312948. |
| `sysctl vm.swapusage` | Prints swap total and used | none | 47 | total = 3072.00M used = 2463.88M |
| `ifconfig` | Lists network interfaces and IP addresses | none | 17 | en0: 192.168.0.103 |
| `cut -d: -f1` | Extracts first field from each line split by colon | `-d:` `-f1` | 19 | root |
| `awk` | Processes and extracts text fields | `-F` to set delimiter | multiple | varies |
| `sed` | Substitutes text patterns | `s/^/ /` | 20 | indented usernames |
| `grep -Ev` | Filters out lines matching a pattern | `-E` `-v` | 59 | filtered df output |
| `df -h` | Shows disk usage in human readable format | `-h` | 59 | 228Gi 146Gi 34Gi 82% |
| `ps aux -r` | Lists all processes sorted by CPU | `-r` | 27 | PID CPU% COMMAND |
| `netstat -an` | Lists all network connections | `-a` `-n` | 91 | tcp4 ESTABLISHED |


## Section C — Conditional Logic Walkthrough

There are 8 IF blocks 1 - checks if the 1 minute load average is greater than the number of cores in the CPU if True echos warning if false CPU load is normal 2 - Memory usage if the used up memory space is greater than 80% in my case was 82 it threw me a warning, so if usage over 80 is true warning, if false then normal usage 3 - If swap memory is existing or not if swap is 0 it skips IF loop 4 4 - Is swap memory usage greater than 50%, this will run if swap memory exists from the previous if, it checks if the more than 50% of swap memory is used it will signal a warning, in my. case it was at 80%, which i expected, I run a 8gig RAM computer in 2026 as a comp sci student lol. 5 - Disk usage over 80%, this will once for every filesystem in a loop for each one it will check if the capacity is over 80% it will warn, and in my case /System/Volumes/Data for me was at 82% I dont know what exactly that means but I think there is an issue there. 6 - Zombie processes, this checks if there any orphan processes that checks with awk - Z, if greater than 0 then warning is thrown, luckily no warning for me for Zombie process 7 - TCP connections over 50, if there were 50+ established connections it would throw a warning, if not no warning, mine was at 10 so no warning. 8 - Final Summary checks all the warnings from previous IFs, if it is 0 meaning no problems at all then it will say all passed, but if more than 0 it prints how many warnings were found, and in my case I think 2 warnings were found

## Section D — Learning Log
So when I was writing the ifconfig awk block for getting the IP addresses, I kept getting this error: unexpected EOF while looking for matching `"' unexpected end of file

I had no idea what was going on at first. The awk block was written across multiple lines in nano with single quotes and I thought it looked fine. I kept saving and running it over and over, trying to fix the quotes but the error just kept moving to a different line number every single time and I was super pissed.
I even got super frustrated and clicked cmd+k to delete everything and  retype the whole thing but nothing worked. Eventually I figured out that the problem was the single quotes continuing to multiple lines, bash gets confused about where the quote ends when it goes across multiple lines.
The fix was easy I just put the entire awk command on one single line instead of splitting it across multiple lines. That immediately fixed the error then it worked.
Bash is very strict about single quotes. Unlike double quotes, which can split a single quoted string across multiple lines without bash losing its mind. If I had known this earlier I would have written it on one line and saved a LOT of time.
