Section A: How to use script
Before running health_check.sh, the Linux kernel requires explicit permission to execute the file as a program. 
By default, new text files are created with read and write permissions only. To grant execution privileges, run the following command in your shell:
'chmod +x health_check.sh'
Once configured, initiate the utility tool by targeting its explicit relative path within your active working directory:
'./health_check.sh'
the Six Output Blocks:
System Information: Gathers machine configurations such as your hostname, distribution version, kernel release, and logged-in accounts. 
This provides structural context before troubleshooting performance anomalies.

CPU Health: Details processing loads across 1, 5, and 15-minute intervals alongside available logical processing cores. 
This is vital for detecting application thread bottlenecks.

Memory Health: Monitors your random-access memory (RAM) allocation and swap partitions. 
It reveals whether background software packages are running out of physical memory overhead.

Disk Health: Evaluates storage utilization across your non-volatile storage sectors. 
Keeping tabs here prevents structural database corruption caused by zero-byte storage capacity blocks.

Process Health: Aggregates active tracking IDs and counts dead "zombie" elements to detect broken process parent-child lifecycles.

Health Summary: Collects and parses the script's absolute metric logs into a swift, single-line pass/fail diagnostic layout.

Warning Analysis and Threshold Triggers:
CPU Load Warning: Dispatches when the 1-minute load threshold scales higher than your active processing core count. 
In practice, this means your operating system threads are stalling inside an execution waiting queue.

Memory Usage Warning: Fires when RAM consumption breaks past 80.0%. This indicates that your system is on the verge of resource starvation, 
which could trigger the kernel's Out-Of-Memory (OOM) Killer to abruptly force-close running programs.

Swap Space Warning: Logs an alert when disk-cached swap spaces overflow past 50.0%. 
This warning is a major red flag, indicating that your slow storage drive is processing operations intended for high-speed RAM, which drastically slows down performance.

Disk Space Warning: Triggers when a primary mounted sector consumes more than 80% of its available blocks. This protects systems from sudden write failures.

Zombie Process Warning: Signals when any dead process stalls inside the system tree without being properly reaped.

Real-World Developer Scenario:
As a student running Kali Linux inside a Virtual Machine for coursework assignments, system resources are strictly capped. 
While compiling a large piece of software, running multi-threaded network security scans, or testing custom automation loops, the VM can easily experience sudden slowdowns. 
Instead of guessing whether the host machine is struggling or the VM's disk space is full, executing this lightweight diagnostic script instantly reveals the exact bottleneck—whether it's an overloaded CPU core queue, a bloated RAM allocation, or an unpinned background loop filling up storage.

Section B: Command Reference Table


Section C: Conditional Logic Walkthrough	

If Block #1 — OS Identity File Fallback Verification
Condition: Checks if the standard target configuration file /etc/os-release physically exists on the disk layout (-f). True means the system follows modern systemd standards.
True branch: Parses the human-readable distribution name line directly out of the identity file.
False branch: Queries the basic uname -s tool as a fallback choice, returning generic output like Linux.
Trigger example: Evaluates to True on any modern standard Kali or Ubuntu machine.

If Block #2 — CPU Load Boundary Assessment
Condition: Checks whether the integer result of the awk float evaluation variable ($is_high) is exactly equal to 1. True means the system's 1-minute load average exceeds its total logical processing cores.
True branch: Prints a descriptive [WARNING] alert block and increments the global $warnings counter by 1.
False branch: Prints CPU load is normal..
Trigger example: If $load_1min scales to 4.50 on a machine with only 4 available $cpu_cores.

If Block #3 — Physical RAM Threshold Check
Condition: Checks if the RAM utilization flag variable $is_ram_high is equal to 1. True means computed RAM allocation has moved past 80.0%.
True branch: Prints a [WARNING] notification complete with the exact usage percentage and increments the tracking counter.
False branch: Logs a message stating that memory allocation is running within normal limits.
Trigger example: If a system consumes 7.2 GB out of a restricted 8 GB RAM pool, the percentage hits 90.0%, triggering the warning.

If Block #4 — Dynamic Swap Allocation Check
Condition: Evaluates whether your system's total configured swap space metric ($swap_total) is an integer greater than 0. True means a swap file or partition is active.
True branch: Calculates swap usage percentages and evaluates secondary warning thresholds.
False branch: Skips processing to avoid a division-by-zero math crash, logging that no swap space is active.
Trigger example: On cloud containers or environments with a standard 2048 MB active swap partition.

If Block #5 — Swap Overfill Assessment
Condition: Evaluates if the computed swap resource calculation variable $is_swap_high matches integer 1. True means more than 50.0% of your swap space is full.
True branch: Prints a critical system warning string and updates the tracking counter register.
False branch: Does nothing, allowing the script to pass through silently.
Trigger example: If a machine with 2048MB of swap fills up past 1025MB due to severe RAM starvation.

If Block #6 — Storage Space Loop Scanner
Condition: Checks whether the stripped filesystem storage tracking metric integer ($fs_pct_num) is strictly greater than 80. True means that specific hard drive mount point has filled up past 80%.
True branch: Prints a disk warning identifying the low-space mount point and increments the $warnings counter.
False branch: Prints a message stating that storage levels are normal for that mount point.
Trigger example: If your root mount (/) fills up to 85% capacity.

If Block #7 — Zombie Process Identification
Condition: Checks if the pipeline counting variable $zombie_count is an integer greater than 0. True means dead processes are lingering in the system tree.
True branch: Prints an explicit count of the stale zombie processes and increments the tracking counter.
False branch: Prints No zombie processes..
Trigger example: A broken parent application forks off a background task but fails to call its cleanup wrapper, leaving behind 1 or more zombie processes.

If Block #8 — Final Master Health Assessment
Condition: Evaluates whether your cumulative script tracker variable ($warnings) holds an integer value greater than 0. True means one or more resource thresholds were breached during execution.
True branch: Displays the final tally of warnings discovered during execution.
False branch: Prints All checks passed..
Trigger example: If either the disk space or physical RAM checks trigger warnings, the counter equals 2, prompting a full system review notice.

Section D: Learning Log

1. What I Was Trying to Do
During Section 2 and Section 3 development loops, I needed to parse raw CPU load values (like 0.15) and RAM percentage numbers (like 12.5%) 
to run automated system performance checks against my threshold criteria.

2. What Went Wrong
When I initially ran the conditional tests using standard shell rules, Bash crashed completely and threw clear errors across my terminal interface:

./health_check.sh: line 49: [: 0.15: integer expression expected
I quickly realized that the Bash interpreter cannot handle floating-point math or parse decimals out of the box. 
Trying to compare 0.15 against 4 broke the script because Bash only understands whole numbers.

3. How I Investigated It
I opened up the system manual pages (man bash) and searched online documentation for handling decimals in Linux scripts. 
I discovered that shell scripts handle floating-point math by passing calculations to external tools like bc (basic calculator) or awk. 
Since awk was already being used in my pipelines, I decided to leverage its internal engine to run my calculations safely.

4. What the Fix Was
Instead of trying to run math operations directly inside a standard Bash evaluation block, I moved the logic into an independent awk sandbox using variable flags (-v).

Before (Broken):

load_1min=$(uptime | awk -F'load average:' '{print $2}' | cut -d, -f1 | tr -d ' ')
if [ "$load_1min" -gt "$cpu_cores" ]; then
    echo "[WARNING] CPU load is high"
fi

After (Fixed):

load_1min=$(uptime | awk -F'load average:' '{print $2}' | cut -d, -f1 | tr -d ' ')
is_high=$(awk -v current_load="$load_1min" -v cores="$cpu_cores" 'BEGIN {print (current_load > cores) ? 1 : 0}')
if [ "$is_high" -eq 1 ]; then
    echo "[WARNING] CPU load is high"
fi

5. What I Learned:
This issue taught me how Bash manages datatypes behind the scenes. Unlike full-scale programming languages, 
everything in Bash is processed as a text string until it is evaluated inside an explicit math context—and even then, it is strictly limited to whole integers. 
Using awk as an inline evaluation tool allows me to handle decimal calculations cleanly and reliably without crashing the script.
