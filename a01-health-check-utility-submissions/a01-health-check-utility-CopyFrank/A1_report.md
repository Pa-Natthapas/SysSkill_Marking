Platform: Kali GNU/Linux Rolling in VirtualBox on Windows 11 host
Section 1:
OS Name and Version:
[ -f /etc/os-release ] checks if the identity file exists.
grep '^PRETTY_NAME' searches that file for the line starting with PRETTY_NAME=.
cut -d= -f2 splits that line at the equals sign (-d=) and grabs the second half (-f2).
tr -d '"' deletes (-d) any double quotes left over.
Uptime:
Running uptime would  returns an cluttered line like 18:23:01 up 4 days,  2:11, ...
awk -F'up |,' tells awk to split the string using a regular expression meaning "either the word 'up ' OR a comma".
{print $2} extracts everything landing in the second field, which isolates just the actual time (e.g., 4 days).
sed 's/^ *//' searches for any leading spaces (^ *) and replaces them with nothing, cleaning up the text.
Logged in user:
The who utility prints one line of text for every active user session on the machine.
wc -l (word count - lines).
IP Address:
ip -o -4 addr show tells the network utility to display only IPv4 addresses (-4) and force each interface's data onto a single, continuous line (-o for "oneline").
awk '{print "  " $2 ": " $4}' targets that flat line. By default, awk splits lines by whitespace. 
Field $2 is the interface name (like eth0) and $4 is the network address block (like 192.168.1.50/24). 
It prints them out pre-indented with spaces.
cut -d/ -f1 uses the slash character as a separator to discard the CIDR subnet mask suffix (/24), leaving just the pure IP address.
All user account:
/etc/passwd contains system user accounts separated by colons.
cut -d: -f1 specifies a colon delimiter (-d:) and keeps field number one (-f1), which isolates the username.
sed 's/^/  /' uses the substitute command (s) to target the start of every line (^) and replace it with two blank spaces (  ).

Section 2:
CPU Health
uptime outputs a string ending in 'load average: 0.05, 0.10, 0.08. 
By setting 'awk' field separator (-F) specifically to 'load average:', field $2 becomes exactly everything after that phrase.
We then use 'cut -d,' to isolate each number between the commas, and (tr -d ' ') to strip away any remaining spaces.
(ps -e -o pid,%cpu,comm --sort=-%cpu) target every process(-e) and order them from the highest to lowest.
(head -n 6) keeps the header line plus the top 5 heavy lifters. 

Section 3:
The output of (free -m) displays raw structured information over multiple blocks.
Using the filter (/^Mem:/) tells the engine to disregard column laabels or swap numbers.
To output one decimal point i use (printf "%.1f"). The (.1) strictly drops everything after the first fractional digit and handles any trailing rounding logic automatically.
To prevent math explosion like dividing by zero, the wrapper conditional block (if [ "$swap_total" -gt 0 ]) evaluates first.
we rely on ps -e -o pid,%mem,comm --sort=-%mem. We sort the metrics based on physical RAM consumption (--sort=-%mem) and execute a defensive string expansion loop for (i = 4; i <= NF; i++) 
to ensure multi-word background software strings populate perfectly without splitting or throwing off-column margins.

Section 4:
Running a (df -h) command displays all mounted file systems, including temporary system memory layers (tmpfs), device handlers (udev) and snap application layers(loop).
we pipe the output through (grep -v -E '^temp|^devtmpfs|^loop'.
The filtered lines are piped into a (while read -r line) structure, evaluating filesystems sequentially. 
Inside the loop, (awk) isolates specific text elements: ($1) (device descriptor), ($5) (fill percentage string), and ($6) (system target mount path).
The variable (fs_pct) contains a trailing percent symbol (e.g., 78%), which breaks native shell integer comparison operations. 
The Bash parameter expansion syntax (${fs_pct%?}) drops exactly one trailing character from the right edge of the variable, converting the data into a pure integer (78).
A standard integer expression ([ "$fs_pct_num" -gt 80 ]) evaluates the storage metric.

Section 5:
(ps ax | wc -l : ps ax) lists every single process currently alive on the system, regardless of controlling terminal. (wc -l) counts the lines of that output.
(total_processes=$((total_processes - 1))): Performs native shell integer math to subtract exactly (1) from the total count, accounting for the (ps) command's header labels row.
(ps aux | awk '$8 ~ /^Z/') : Queries the process tree. (awk) inspects column 8 (the `STAT` block). The (~ /^Z/) operator uses a regular expression to see if the column string 
begins with a capital **Z** (Zombie state), filtering down to only dead processes waiting to be reaped.

Section 6:
(warnings=0): Initializes a global shell variable at the script's entry point to act as a numeric tracking register.
(warnings=$((warnings + 1))) : Leverages Bash's built-in **Arithmetic Evaluation** context to cleanly increment the variable value by 1 without spawning expensive child subshells.
