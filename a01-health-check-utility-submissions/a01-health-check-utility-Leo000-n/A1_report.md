A1 Report — System Health Check Script
Platform: Ubuntu 22.04 LTS on WSL2 (Windows 11 host)

Section A - How to Use the Script
Make it executable and run it:

bashchmod +x health_check.sh
./health_check.sh

chmod +x gives execution permission. 
./ tells the shell to run it from the current directory.

What each section does:

Section 1 – System Information: Shows basic information about the machine: hostname, OS, kernel version, architecture, uptime, logged-in users, IP addresses, and all user accounts. Useful for quickly understanding what type of machine you are using.
Section 2: Shows load averages and core count. If load exceeds core count, the CPU is overwhelmed which is important because the user can know when it is appropriate to kill certain processes to take load off of the CPU. Lists top 5 processes by CPU usage, this lets the user know which processes are most CPU-hungry.
Section 3: Memory Health Shows RAM usage percentage. Warns if it is over 80%, this can let the user know when they are running too many processes simultaneously so they can kill certain ones. Also checks swap, which indicates how much data is leaking from the RAM to the hard disk. Lists top 5 memory-hungry processes.
Section 4: Disk Health Shows all filesystems and their usage. Warns on any filesystem over 80% full.
Section 5: Process Health: Counts total processes and detects zombies — processes that have exited but weren't closed by their parent process.
Section 6: Health Summary: Prints either "All checks passed." or how many warnings came up.

What each warning means:

CPU load is high: more processes are in queue than the CPU can handle right now.
Memory usage is high: over 80% of RAM is consumed - risk of slowdowns for all current processes.
Swap usage is high: over 50% of swap is used - system is spilling onto disk which means computer can slow down because retrieving memory from hard disk is much slower than from RAM.
Disk space low: a filesystem is over 80% full - risks crashing services that need to write files.
Zombie process(es) detected: a parent process is not closing its finished children processes. Zombie processes takes up PIDs so if there are a very large number of Zombie processes, the computer runs out of PIDs for new processes.

A realistic scenario I would use this:
If i am running a lot of applications/processes on my computer such as a browser with 20 tabs open, a game and a video editor and my computer starts noticeably slowing down. I can run the script and it will tell me whether there is too much load on the CPU or if my RAM usage is over 80%. In which case I can look at the Top 5 processes for CPU usage or RAM usage and then kill the processes that are causing the issue. 

Section B - Command Reference Table


Section C - Conditional Logic Walkthrough

If block #1 - Is CPU load higher than core count?

if [ "$load_1min_int" -gt "$cores_int" ]; then
    echo "[WARNING] CPU load is high (load: $load_1min, cores: $cores)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi

Condition: Load average × 100 greater than cores × 100 (multiplied to allow integer comparison instead of decimals).
True: Prints warning, increments warning counter.
False: Prints normal.
Trigger example: 4-core machine with load 5.20, 520 > 400 so warning printed.


If block #2 - Is memory usage over 80%?

if [ "$usage_int" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($usage_percent%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi

Condition: Integer memory usage percentage compared to 80.
True: Prints warning, increments warning counter.
False: Prints normal.
Trigger example: 7000 MB used of 8192 MB total. 85 > 80 so warning is printed.


If block #3 - Does swap exist, and is it over 50%? (nested)

if [ "$swap_total" -gt 0 ]; then
    echo "Swap: total = $swap_total MB, used = $swap_used MB"
    swap_int=$(awk "BEGIN {printf \"%d\", $swap_used/$swap_total*100}")
    if [ "$swap_int" -gt 50 ]; then
        echo "[WARNING] Swap usage is high"
        warnings=$((warnings + 1))
    else
        echo "Swap usage is normal"
    fi
else
    echo "No swap in use"
fi

Outer condition: Is swap usage greater than 0? If not, skip the nested condition.
Inner condition: Is swap usage over 50%?
True (inner): Prints warning, increments warning counter.
False (inner): Prints normal.
Trigger example: 2048 MB swap, 1100 MB used. 53 > 50 so warning fires.


If block #4 - Is any disk filesystem over 80%? (inside loop)

if [[ "$use" =~ ^[0-9]+$ ]] && [ "$use" -gt 80 ]; then
    echo "[WARNING] Disk space low on $mount ($use%)"
    warnings=$((warnings + 1))
fi

Condition: Value is a valid integer AND exceeds 80. The regex check guards against comparing the header line by making sure it is a number.
True: Prints warning for that mount location, increments warnings counter.
False: Nothing printed.
Trigger example: /home at 92%. 92 > 80 so warning prints.


If block #5 - Are there any zombie processes?

if [ $zombie -gt 0 ]; then
    echo "[WARNING] zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi

Condition: Zombie count is greater than 0.
True: Prints warning, increments  warning counter.
False: Prints that there are no zombie processes.
Trigger example: One process stuck in state Z → zombie=1 → 1 > 0 → warning fires.


If block #6 - Did any warnings fire?

if [ $warnings -gt 0 ]; then
    echo "$warnings warning(s) found. Review the sections above."
else
    echo "All checks passed."
fi

Condition: Warning counter is greater than 0.
True: Prints total warning count.
False: Prints that all checks were passed
Trigger example: Two warnings fired earlier -> warnings=2 → 2 > 0 so summary shows 2 warning(s) found.


Section D - Learning Log
What I was trying to do: Increment the warnings counter inside the disk while loop so the final summary would reflect any disk warnings.
What went wrong: The counter would not increase even though the condition statement was met and the warning message itself was output.
How I investigated: I added echo "warnings=$warnings" inside and after the loop. Inside, it incremented as it should. After done, it reset to 0. I looked at the hints section in the assignment description and found out that everything inside the while read runs in a 'subshell' which runs with a copy of all of the variables. So when the while loop closes, all changes to the copy variables are not saved.
The fix:
Before (broken)

df -h | grep -vE "tmpfs|none" | while read line; do
    warnings=$((warnings + 1))  # modifying the subshell copy
done

# After (fixed)

DF=$(df -h | grep -vE "tmpfs|none")
while read line; do
    warnings=$((warnings + 1))  # modifying the real variable
done <<< "$DF"

Saving the output to a variable and feeding it with <<< (a here-string) keeps the loop in the current shell, so the real warnings variable gets updated.
What I learned: A pipe (|) forks a child process. Any variable modified on the right side of a pipe is lost when that child process is closed. The <<< "$variable" pattern is the fix when you need to loop over output while also tracking state so that the