# ++ A1 Report ++


**Platform: Kali Linux in VMware on Windows

**Student ID : 6880007

**Name       : Pornsawan Ketsuwan


**Also, this report is written in word then paste in this, if something look weird or the spacing is too long or too short pls forgive me ;-;.
---------------------------------------------------------

## Section A - How to use

before u run this thing:

bash
chmod +x health_check.sh
./health_check.sh

just to make sure this thing can be excuted in ur machine

The script has 6 sections:
===system info=== shows hostname, OS, kernel, uptime, who's logged in, IP, user accounts
===CPU health=== show load averages, warns if CPU is overload, top 5 processes
===memory health=== shows RAM usage %, warns if over 80%,aslo checks swap
===disk health=== shows how full each partition it is, warns if over 80%
===process health=== counts processes, checks for zombie processes
===health summary=== counts all warnings, prints if everything ok or how many problems

warnings fire when:
- CPU load average is bigger than core count
- RAM is over 80% used
- swap is over 50% used
- a disk partition is over 80% full
- any zombie processes exist

Real scenario: My VM was slow during a project so i ran this to see if it was CPU, RAM or disk causing it.
---

## Section B — Cmd Table

| Command    | What it does | Flag(s) | Line # | Sample output |
| `hostname` | prints machine name | none | 6 | `kali` |
| `uname`    | prints system info  | `-s` OS, `-r` kernel, `-m` arch | 7-9 | `Linux 6.8.11 x86_64` |
| `uptime`   | shows runtime and load averages | `-p` readable format | 10, 22 | `up 2 hours` |
| `who`      | lists logged in users | none | 11 | `kali tty1` |
| `wc`       | counts lines        | `-l` lines only | 11, 119 | `1` |
| `ip`       | shows interfaces and IPs | `-o` one line each, `-4` IPv4 | 14 | `eth0: 192.168.1.5` |
| `awk`      | grabs specific columns | `NR>1` skip header, `$2` col 2, `-F` separator | multiple | varies |
| `sed`      | find and replace text | `s|/.*||` remove slash and after | 14, 17 | varies |
| `cut`      | cuts fields from text | `-d:` split by colon, `-f1` field 1 | 17 | `root` |
| `tr`       | deletes characters | `-d '%'` removes % sign | 17, 23 | varies |
| `nproc`    | prints CPU core count | none | 28 | `4` |
| `ps`       | lists all processes | `aux` all, `--sort=-%cpu` by CPU | 45, 92, 119, 123 | process table |
| `head`     | shows first N lines | `-5` first 5      | 45, 95 | top 5 |
| `free`     | shows RAM and swap  | `-m` in megabytes | 52, 67, 68 | memory table |
| `df`       | shows disk usage    | `-h` human readable | 102 | disk table |
| `grep`     | filters lines by pattern | `'^/dev/'` real disks only | 102 | filtered disks |

---------------------------------------------------------------

## Section C — Conditional Logic

### if block 1 — cpu load vs cores (line 34)
```bash
if [ "$LOAD1_INT" -gt "$CORES_INT" ]; then
    echo "[WARNING] CPU load is high (load: $LOAD1, cores: $CORES)"
    warnings=$((warnings + 1))
else
    echo "CPU load is normal"
fi
```
both multiplied by 100 first because bash cant compare decimals.
true = warning + counter up/ false = normal.
trigger: 4 cores, load 5.20 -> 520 > 400 -> fires

---------

### if block 2 — memory over 80% (line 60)
```bash
if [ "$MEM_PCT_INT" -gt 80 ]; then
    echo "[WARNING] Memory usage is high ($MEM_PCT%)"
    warnings=$((warnings + 1))
else
    echo "Memory usage is normal"
fi
```
MEM_PCT_INT is the percentage as a whole number so bash can compare it.
true = warning + counter/ false = normal.
trigger: 3500MB/4096MB = 85% -> fires

---------

### if block 3 — does swap exist (line 70)
```bash
if [ "$SWAP_TOTAL" -gt 0 ]; then
    ...
else
    echo "No swap in use"
fi

checks swap total > 0 before dividing, avoids crash if swap = 0.
true = run swap check. false = print no swap.

---------

### if block 4 — swap over 50% (line 77)
   bash
if [ "$SWAP_PCT_INT" -gt 50 ]; then
    echo "[WARNING] Swap usage is high"
    warnings=$((warnings + 1))
else
    echo "Swap usage is normal"
fi

true = warning + counter. false = normal.
trigger: 1200MB/2048MB = 58% -> fires

---------

### if block 5 — zombie processes (line 125)
```bash
if [ "$ZOMBIES" -gt 0 ]; then
    echo "[WARNING] $ZOMBIES zombie process(es) detected"
    warnings=$((warnings + 1))
else
    echo "No zombie processes"
fi
```
true = warning + counter/ false = no zombies.
trigger: any process in state Z -> fires

---------

### if block 6 — final summary (line 135)
```bash
if [ "$warnings" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$warnings warning(s) found. Review the sections above."
fi
```
true = all passed. false = prints warning counts.
trigger: 2 warnings fired -> prints "2 warning(s) found"

---------

## Section D — Learning Log

the warnings counter kept resetting to 0 after the disk loop even though it look alr

i tested this:
   bash
count=0
echo "test" | while read line; do
    count=$((count + 1))
done
echo $count   # printed 0


the pipe creates a subshell, so variable changes inside disappear when it ends.

fix:
bash
# broken
df -h | grep '^/dev/' | while read line; do
    warnings=$((warnings + 1))
done

# fixed
DF_OUTPUT=$(df -h | grep '^/dev/')
while read line; do
    warnings=$((warnings + 1))
done <<< "$DF_OUTPUT"


using <<< instead of a pipe runs the loop in the current shell so warnings updates correctly. So I learned that pipes always create subshells and variables inside them dont survive outside.
Oh oh and I also found that ```code
```
can make the text in md file shown as code block, idk if this rlly matters :_;
