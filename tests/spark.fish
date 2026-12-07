@test 'draws the smallest number as ▁ and the largest as █' \
    "$(spark 1 2 4 8)" = ▁▂▄█

@test 'draws the shape of the numbers, not their size' \
    "$(spark 100 200 400 800)" = ▁▂▄█
@test 'draws the same shape for very small numbers' \
    "$(spark 1e-9 2e-9 4e-9 8e-9)" = ▁▂▄█
@test 'draws the same shape for very large numbers' \
    "$(spark 1e18 2e18 4e18 8e18)" = ▁▂▄█

spark 1 2 4 8 >/dev/null
@test 'exits with status 0 after drawing' $status -eq 0

@test 'reads the numbers from standard input when there are no arguments' \
    "$(printf '%s\n' 1 2 4 8 | spark)" = ▁▂▄█
@test 'splits the numbers on any whitespace' \
    "$(printf '1 2\t4\r\n8\n' | spark)" = ▁▂▄█

@test 'reads decimals and exponents' "$(spark 0.1 .2 4e-1 8E-1)" = ▁▂▄█
@test "prints a space for anything that isn't a number" "$(spark 1 x 4 8)" = '▁ ▄█'

@test 'reads negative numbers after --' "$(spark -- -5 3 2 -1 -5)" = ▁█▇▄▁

spark -5 3 2>/dev/null
@test 'exits with status 2 on a negative number without --' $status -eq 2

@test 'gives each whole number from 0 to 7 its own bar' \
    "$(spark 0 1 2 3 4 5 6 7)" = ▁▂▃▄▅▆▇█
@test 'gives a number between two bars the nearer bar' \
    "$(spark 0 .4 .6 1 7)" = ▁▁▂▂█
@test 'gives a number halfway between two bars the lower bar' \
    "$(spark 0 .5 1 7)" = ▁▁▂█

@test 'draws numbers that are all the same at half height' "$(spark 5 5 5)" = ▄▄▄

@test '--min sets the bottom of the scale' "$(spark --min=0 1 2)" = ▄█
@test '-m is short for --min' "$(spark -m 0 1 2)" = "$(spark --min=0 1 2)"
@test '--max sets the top of the scale' "$(spark --max=3 1 2)" = ▁▄
@test '-M is short for --max' "$(spark -M 3 1 2)" = "$(spark --max=3 1 2)"
@test 'draws a number less than --min as ▁ and a number greater than --max as █' \
    "$(spark --min=1 --max=6 0 7)" = ▁█
@test 'accepts negative bounds' "$(spark --min=-7 0 7)" = ▄█

spark --min=x 1 2>/dev/null
@test "exits with status 2 if --min isn't a number" $status -eq 2

spark --max=x 1 2>/dev/null
@test "exits with status 2 if --max isn't a number" $status -eq 2

spark --min=5 --max=5 5 2>/dev/null
@test "exits with status 2 if --min isn't less than --max" $status -eq 2

spark --min 2>/dev/null
@test 'exits with status 2 if --min has no value' $status -eq 2

spark --max 2>/dev/null
@test 'exits with status 2 if --max has no value' $status -eq 2

@test '--stats prints the last, smallest and largest numbers' \
    "$(spark --stats 200 800 100 400)" = "\
▂█▁▄
last=400 min=100 max=800"

@test '-S is short for --stats' \
    "$(spark -S 200 800 100 400)" = "$(spark --stats 200 800 100 400)"

@test '--stats prints each number exactly as it was written' \
    "$(spark --stats 2.50 1e-9 .5)" = "\
█▁▂
last=.5 min=1e-9 max=2.50"

@test "--stats leaves out anything that isn't a number" \
    "$(spark --stats 1 x 2)" = "\
▁ █
last=2 min=1 max=2"

@test '--stats prints the smallest and largest numbers, not --min and --max' \
    "$(spark --stats --min=0 --max=3 1 2)" = "\
▃▆
last=2 min=1 max=2"

@test '--stream redraws the sparkline after each line of input' \
    "$(printf '%s\n' 1 2 4 8 | spark --stream)" = "\
▄
▁█
▁▃█
▁▂▄█"

@test '-s is short for --stream' \
    "$(printf '%s\n' 1 2 | spark -s)" = "$(printf '%s\n' 1 2 | spark --stream)"

@test '--stream reads every number on a line' \
    "$(printf '%s\n' '1 2' '4 8' | spark --stream)" = "\
▁█
▁▂▄█"

@test '--stream skips blank lines' \
    "$(printf '%s\n' 1 '' 2 | spark --stream)" = "\
▄
▁█"

@test '--stream draws the most recent numbers that fit in the terminal width' \
    "$(printf '%s\n' 8 1 2 4 | COLUMNS=3 spark --stream)" = "\
▄
█▁
█▁▂
▁▃█"

@test '--stream applies --min and --max to every sparkline' \
    "$(printf '%s\n' 1 2 | spark --stream --min=0 --max=3)" = "\
▃
▃▆"

@test '--stream prints the stats of the numbers on screen under every sparkline' \
    "$(printf '%s\n' '8 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1' 1 | COLUMNS=18 spark --stream --stats)" = "\
█▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
last=1 min=1 max=8
▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄
last=1 min=1 max=1"

@test '--stream truncates a stats line longer than the terminal width' \
    "$(printf '%s\n' 1 | COLUMNS=10 spark --stream --stats)" = "\
▄
last=1 mi…"

printf '%s\n' 1 | spark --stream >/dev/null
@test '--stream exits with status 0 when the input ends' $status -eq 0

spark --stream 1 2>/dev/null
@test 'exits with status 2 if --stream gets numbers as arguments' $status -eq 2

spark --unknown 1 2>/dev/null
@test 'exits with status 2 on an unknown option' $status -eq 2
