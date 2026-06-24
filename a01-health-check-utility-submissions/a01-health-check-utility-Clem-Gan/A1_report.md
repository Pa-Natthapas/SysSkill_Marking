you can use the chmod +x health_check.sh command to use this script.

What each of the six output sections tells you and why it matters
I did not complete one of the sections due to time
but section 1 is general system information that will tell you teh host's name, OS and verison, acrhitechture
uptime (how long the computer has been on for)
and how many logged in users there are currently

second section is cpu health
tells you load average over thrww spends of time 
then amount of cores
then if the CPU load is normal or overloaded.

section 3 gives memory health, it will say if the memory used is normal or not.

section 5 gives processs health, meaning if there are any zombie processes or not

section 6 is an overall summary that counts warnings and tells you so. 

Command / tool  What it does                                                  Key flag(s) used               Line #  Sample output from your machine

hostname        Prints the name of the current host/system                    None                           4       Clements-MacBook-Pro.local
sw_vers         Prints macOS operating system version information             -productName, -productVersion  6       macOS and 15.6
uname           Prints system information (kernel release/architecture)       -r, -m                         7, 8    24.6.0 and arm64
uptime          Shows how long the system has been running and load averages  None                           10, 31  up 2 days, 20:26 or 1.66 1.69 1.72
grep            Searches text using regular expressions                       -oE, -c, -v                    10, 11  up 2 days, 20:26 or 3
who             Shows who is logged into the system                           None                           11      clementgandossi ...
cut             Cuts out selected sections of each line from a file           -d, -f                         13      root
echo            Prints text and variables to the terminal                     -e                             16-22   === CPU Health ===
sysctl          Retrieves system architecture and hardware state variables    -n                             29, 32  10 or 17179869184
awk             Pattern scanning and processing language                      None                           32, 72  1600 or 310 0.0 UserEventAgent

