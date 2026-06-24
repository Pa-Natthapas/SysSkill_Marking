# A1: System Health Check Script Report

## Section A — How to Use the Script

**How to make the script executable and run it:** First, I need to open my WSL Ubuntu terminal. To make the script work, I must give it permission to run. I do this by typing `chmod +x health_check.sh`. After that, I run it by typing `./health_check.sh`. It is very simple to do.

**What each section tells you and why it matters:**
- **System Information:** Shows my computer name (localhost), OS (Ubuntu 24.04.4), and IP address. It matters because I need to know basic info of my machine.
- **CPU Health:** Shows CPU load and my 12 cores. It matters because if CPU is too high, the computer gets very hot and slow.
- **Memory Health:** Shows my 7605 MB RAM and Swap. If RAM is full, my system will freeze.
- **Disk Health:** Shows hard drive space (my /dev/sdd). If disk is full, I cannot save my school files.
- **Process Health:** Shows total programs and zombie processes. Zombies are dead programs that take up space.
- **Network Connections:** Shows active TCP. It matters because it tells me if my computer is connecting to the internet too much.
- **Health Summary:** Shows total warnings in the end.

**What each warning means in practice:**
- **CPU warning:** It fires when I run too many big programs at the same time.
- **Memory warning:** RAM is over 80%. It fires when I open too many web pages.
- **Swap warning:** It fires when RAM is 100% full and system uses disk as memory.
- **Disk warning:** Disk is over 80%. It fires when I download big video games.
- **Zombie warning:** It fires when a program crashes badly and gets stuck.
- **TCP warning:** It fires when I am downloading big files using many connections.

**One concrete scenario:** Sometimes when I do my Python coding homework in WSL, my laptop fan becomes very loud and my Ubuntu terminal is lagging. If I have this script, I can just run it. If it prints a Memory warning, I will know my 7605 MB RAM is full, so I will close my Windows Chrome browser. If it prints a CPU warning, I will press Ctrl+C to stop my bad Python code.

**Section 7 Choice Explanation:** I chose Option A to count TCP connections. This metric means how many active internet connections my computer has right now. It is useful when my internet feels very slow or when I think a virus is secretly uploading files. If it goes over 50, it means too many things are connecting to the web and I should check it.

---

## Section B — Command Reference Table

| Command / tool | What it does | Key flag(s) you used | Line # in script | Sample output from my machine |
|---|---|---|---|---|
| `hostname` | Prints computer name | none | 6 | localhost |
| `uname` | Prints system info | `-r`, `-m` | 8, 9 | 6.6.114.1-microsoft-standard-WSL2 |
| `uptime` | Shows run time | `-p` | 10 | up 12 hours, 10 minutes |
| `who` | Shows logged users | none | 11 | kun tty1 |
| `wc` | Counts lines | `-l` | 11 | 1 |
| `ip` | Shows IP address | `-o`, `-4` | 15 | eth0: 172.18.7.170 |
| `awk` | Cuts text into columns | `-F` | 24 | 0.00 |
| `free` | Shows RAM memory | `-m` | 48 | Total: 7605 MB |
| `ps` | Shows running programs | `aux`, `--sort` | 44 | 10136 200 ps |
| `df` | Shows disk space | `-h` | 86 | /dev/sdd 1007G 2.0G 954G 1% / |
| `ss` | Shows network connections | `-ntH` | 125 | Active TCP connections: 0 |

---

## Section C — Conditional Logic Walkthrough

**If block 1 — Check CPU load** - **Code in script:** `if [ "$l1_int" -gt "$cores_int" ]; then echo "[WARNING] CPU load is high (load: $l1, cores: $cores)"; warnings=$((warnings + 1)); else echo "CPU load is normal"; fi`
- **Condition:** Compares CPU load and CPU cores. true means load is higher than cores.
- **True branch:** Prints warning and adds 1 to warnings.
- **False branch:** Prints "CPU load is normal".
- **Trigger example:** Load is 15.0 and I only have 12 cores.

**If block 2 — Check Memory usage** - **Code in script:** `if [ "$mem_used" -gt "$mem_threshold" ]; then echo "[WARNING] Memory usage is high (${mem_pct}%)"; warnings=$((warnings + 1)); else echo "Memory usage is normal"; fi`
- **Condition:** Compares used RAM with 80% total RAM. true means usage is over 80%.
- **True branch:** Prints memory warning and adds 1 to warnings.
- **False branch:** Prints "Memory usage is normal".
- **Trigger example:** My total RAM is 7605 MB. If I use 6500 MB, it will trigger.

**If block 3 — Check if Swap exists** - **Code in script:** `if [ "$swap_total" -eq 0 ]; then echo "No swap in use"; else`
- **Condition:** Compares total swap with 0. true means my computer has no swap.
- **True branch:** Prints "No swap in use".
- **False branch:** Goes to check swap usage.
- **Trigger example:** If I turn off swap in WSL, total is 0.

**If block 4 — Check Swap usage** - **Code in script:** `if [ "$swap_used" -gt "$swap_threshold" ]; then echo "[WARNING] Swap usage is high"; warnings=$((warnings + 1)); else echo "Swap usage is normal"; fi`
- **Condition:** Compares used swap with 50% total swap. true means usage is over 50%.
- **True branch:** Prints warning and adds 1 to warnings.
- **False branch:** Prints "Swap usage is normal".
- **Trigger example:** Total swap is 2048 MB, and I use 1500 MB.

**If block 5 — Check valid number** - **Code in script:** `if [ "$usage_pct" -eq "$usage_pct" ] 2>/dev/null; then`
- **Condition:** Checks if the text is a number. true means it is a number.
- **True branch:** Goes to check if disk is full.
- **False branch:** Skips the line.
- **Trigger example:** Value is 45. (If value is a word like Use%, it is false).

**If block 6 — Check Disk usage** - **Code in script:** `if [ "$usage_pct" -gt 80 ]; then echo "[WARNING] Disk space low on $mount_point (${usage_pct}%)"; warnings=$((warnings + 1)); fi`
- **Condition:** Compares disk percentage with 80. true means disk is more than 80% full.
- **True branch:** Prints warning and adds 1 to warnings.
- **False branch:** Does nothing.
- **Trigger example:** My /dev/sdd is 95% full.

**If block 7 — Check Zombie processes** - **Code in script:** `if [ "$zombies" -gt 0 ]; then echo "[WARNING] $zombies zombie process(es) detected"; warnings=$((warnings + 1)); else echo "No zombie processes"; fi`
- **Condition:** Compares zombie count with 0. true means there are zombies.
- **True branch:** Prints warning and adds 1 to warnings.
- **False branch:** Prints "No zombie processes".
- **Trigger example:** I have 2 zombie processes (2 > 0).

**If block 8 — Check TCP connections** - **Code in script:** `if [ "$tcp_count" -gt 50 ]; then echo "[WARNING] Active TCP connections exceed 50 ($tcp_count)"; warnings=$((warnings + 1)); fi`
- **Condition:** Compares TCP count with 50. true means connections are more than 50.
- **True branch:** Prints warning and adds 1 to warnings.
- **False branch:** Does nothing.
- **Trigger example:** I am downloading big files and have 80 connections.

**If block 9 — Final Summary** - **Code in script:** `if [ "$warnings" -eq 0 ]; then echo "All checks passed."; else echo "$warnings warning(s) found. Review the sections above."; fi`
- **Condition:** Compares total warnings with 0. true means no warnings at all.
- **True branch:** Prints "All checks passed."
- **False branch:** Prints the total number of warnings.
- **Trigger example:** Everything is normal, warnings is 0.

---

## Section D — Learning Log

**What I was trying to do:** In Section 2 for CPU Health, I wanted to check if the CPU load was higher than my CPU cores. I wrote a simple if statement like: `if [ "$load" -gt "$cores" ]`.

**What went wrong:** When I ran the script, my CPU load was a decimal number like 0.45. The terminal printed a weird error saying "integer expression expected". My script stopped working and did not print the CPU warning at all.

**How I investigated it:** I was very confused because 0.45 is obviously a number, so I thought `-gt` (greater than) should work. I looked at the hints section at the bottom of the homework sheet. The hint clearly said that bash does not understand floats (decimal numbers).

**What the fix was:** Before, I just did this:
`if [ "$load" -gt "$cores" ]; then`

After, I changed it to multiply the numbers by 100 to make them whole numbers:
`load_int=$(echo "$load" | awk '{print int($1 * 100)}')`
`cores_int=$(( cores * 100 ))`
`if [ "$load_int" -gt "$cores_int" ]; then`

**What I learned:** I learned that the bash shell is actually very basic and cannot do math with dot numbers (like 0.45 or 1.5). It only understands whole integers (like 1, 2, 3). Because of this, I cannot use `-gt` to compare a decimal. To fix it, I have to use a tool like awk to multiply the decimal by 100 to turn it into a normal whole number first. I will remember not to use decimals in bash if statements next time.
