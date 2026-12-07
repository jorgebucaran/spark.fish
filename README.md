# spark.fish

> [Sparklines](https://en.wikipedia.org/wiki/Sparkline) for [Fish](https://fishshell.com).

```console
$ spark 1 2 4 8
▁▂▄█
```

## Installation

spark.fish needs Fish 4.1 or newer. Install it with [Fisher](https://github.com/jorgebucaran/fisher):

```console
fisher install jorgebucaran/spark.fish
```

## Using spark.fish

### Drawing a sparkline

Pass the numbers as arguments or pipe them in:

```console
$ spark 1 2 3 4 5 6 7 8
▁▂▃▄▅▆▇█
$ seq 8 | spark
▁▂▃▄▅▆▇█
```

Separate the numbers with spaces, tabs or newlines. `spark` reads decimals, negative numbers and exponents like `2e3`, and prints a space for anything that isn't a number:

```console
$ spark 1 2 x 8
▁▂ █
```

If you pass negative numbers as arguments, put `--` before them so `spark` doesn't read `-5` as an option:

```console
$ spark -- -5 3 2 -1 -5
▁█▇▄▁
```

### Setting the scale

`spark` draws the smallest number as the shortest bar, the largest as the tallest, and the numbers in between to scale, so these two print the same sparkline:

```console
$ spark 1 2 4 8
▁▂▄█
$ spark 100 200 400 800
▁▂▄█
```

If the numbers are all the same, `spark` draws them at half height.

For percentages and other numbers with a fixed range, set the bottom and the top of the scale with `--min` and `--max`:

```console
$ spark 20 50 80
▁▄█
$ spark --min=0 --max=100 20 50 80
▂▄▇
```

`spark` draws numbers less than `--min` as the shortest bar and numbers greater than `--max` as the tallest.

### Showing the numbers

The bars show the shape of the numbers but not their values. `--stats` prints a second line with the last, smallest and largest numbers:

```console
$ spark --stats 1 2 4 8
▁▂▄█
last=8 min=1 max=8
$ spark --stats 100 200 400 800
▁▂▄█
last=800 min=100 max=800
```

`--stats` prints each number exactly as it was written. `min` and `max` always come from the numbers, not from `--min` and `--max`.

### Streaming numbers

`--stream` redraws the sparkline in place after each line of input. When the input ends, the last sparkline stays on screen. Here are the ping times to Google's public DNS server at 8.8.8.8 as they arrive:

```console
$ ping 8.8.8.8 | sed -nu 's/ ms//; s/.*time=//p' | spark --stream --stats
▁▁▁▁▁▁▁▂▁▁▁▁▁▁▁▁▁▁▂▁▁▂▂▁▁▁▁▁▁▁▁▁▁▁▂▂▂▂▁▄▁▅▁▁█▁▂▁▁▃
last=24.467 min=5.567 max=66.499
```

Read the sparkline from left to right. Each bar is one ping, and the latest ping is on the right. Here, most pings took under 10 ms, but the last 16 took up to 66 ms.

`spark` draws the most recent numbers that fit in the terminal width. The bars and the stats describe only the numbers on screen. Use [`--min` and `--max`](#setting-the-scale) to keep the scale fixed. A stats line longer than the terminal width is truncated with `…`.

When the output isn't a terminal, `spark` prints each sparkline on a new line rather than redrawing in place.

## Examples

See when you use your shell. Each bar counts the commands you ran in one hour of the day, from midnight to 11 p.m.:

```console
$ for hour in (seq -w 0 23)
      history --show-time='%H ' | string match "$hour *" | count
  end | spark
▄▂▁▁▁▁▃▄█▇▆██▇▇▇▇▇█▆█▇█▄
```

See which days of the week you make the most commits to a project. Each bar counts the commits made on one day of the week, from Monday to Sunday:

```console
$ for day in (seq 7)
      git log --date=format:%u --format=%ad | string match $day | count
  end | spark --stats
▁▄▅▅▅█▃
last=119 min=91 max=182
```

See how warm it will be in Tokyo today and tomorrow, starting at midnight today:

```console
$ set csv (curl -s 'https://api.open-meteo.com/v1/forecast?latitude=35.69&longitude=139.69&hourly=temperature_2m&forecast_days=2&timezone=auto&format=csv')
$ string split --fields 2 , $csv[5..] | spark --stats
▂▂▂▂▂▂▁▁▁▁▂▂▂▂▂▂▂▂▂▂▂▂▂▁▁▁▁▁▁▁▁▁▁▂▃▅▆██▇▆▅▄▄▃▃▃▂
last=12.6 min=10.7 max=20.6
```

Watch your network traffic:

```console
$ netstat -w 1 | sed -nu 's/^ *\([0-9][0-9]*\) .*/\1/p' | spark --stream --stats
▁▁▁▁▁▁▁▁▁▁▁█▄▄▁▁▁▁▃▂▁
last=81 min=4 max=2005
```

Draw a sine wave:

```console
$ fish --command '
      for n in (seq 60)
          math "round(sin($n / 4) * 10)"
          sleep 0.05
      end' | spark --stream --stats
▅▆▇▇████▇▇▆▅▄▃▂▂▁▁▁▁▁▂▃▃▄▅▆▇▇████▇▇▆▅▄▃▃▂▁▁▁▁▁▂▃▃▄▅▆▇▇████▇▇
last=7 min=-10 max=10
```

Draw a [random walk](https://en.wikipedia.org/wiki/Random_walk):

```console
$ fish --command '
      set x 0
      for n in (seq 90)
          set x (math $x + (random -- -1 1))
          echo $x
          sleep 0.05
      end' | spark --stream --stats
▇▆▅▆▇▇▇▇▇▇▇▇▆▅▆▆▆▆▇▇██▇███▇▇▆▅▆▅▄▄▄▃▃▃▃▃▂▃▃▂▃▄▃▂▃▂▂▃▂▃▂▂▁▁▂▂▂▃▃▃▄▃▄▄▄▄▄▄▄▄▄▃▃▂▃▂
last=-9 min=-11 max=-1
```

## Prior art

- Edward Tufte named sparklines and wrote about them in *Beautiful Evidence*.
- Zach Holman's [spark](https://github.com/holman/spark) draws sparklines in Bash.
- Mathias Leppich's [superspark](https://github.com/muhqu/superspark) draws sparklines from a stream.

## License

[MIT](LICENSE.md)
