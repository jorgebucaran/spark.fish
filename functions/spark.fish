function spark --description 'Draw a sparkline'
    argparse --name=spark m/min= M/max= 's/stream&' S/stats v/version h/help -- $argv
    or return

    if set --query _flag_version
        echo 'spark, version 2.0.0'
        return
    end

    if set --query _flag_help
        echo 'Usage: spark <number>...     Draw a sparkline of the numbers'
        echo 'Options:'
        echo '       -m, --min <number>    Set the bottom of the scale'
        echo '       -M, --max <number>    Set the top of the scale'
        echo '       -s, --stream          Redraw after each line of input'
        echo '       -S, --stats           Print the last, smallest and largest numbers'
        echo '       -v, --version         Display version'
        echo '       -h, --help            Display help'
        echo 'Examples:'
        echo '       spark 1 2 4 8'
        echo '       spark -- -5 3 2 -1 -5'
        echo '       seq 8 | spark'
        return
    end

    set --local number_regex '[+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?'
    set --local is_number string match --quiet --regex -- "^$number_regex\z"
    set --local words_of string match --all --regex -- '\S+'

    if set --query _flag_min
        and not $is_number $_flag_min
        echo "spark: --min must be a number: '$_flag_min'" >&2
        return 2
    end

    if set --query _flag_max
        and not $is_number $_flag_max
        echo "spark: --max must be a number: '$_flag_max'" >&2
        return 2
    end

    if set --query _flag_min _flag_max
        and test $_flag_min -ge $_flag_max
        echo 'spark: --min must be less than --max' >&2
        return 2
    end

    if set --query _flag_stream argv[1]
        echo 'spark: --stream reads numbers from stdin, not arguments' >&2
        return 2
    end

    if not set --query argv[1]
        if isatty stdin
            spark --help >&2
            return 2
        end

        if set --query _flag_stream
            set --local words
            set --local rewind

            while read --local line
                set --append words ($words_of $line)
                or continue

                set words $words[(math -$COLUMNS)..-1]
                set --local output (spark $argv_opts -- $words | string shorten --max $COLUMNS)

                printf %s $rewind
                printf '%s\n' $output

                if isatty stdout
                    set rewind \e\[(count $output)A\e\[J
                end
            end

            return
        end

        read --null argv
    end

    set argv ($words_of "$argv")
    set argv (string replace --regex -- "^(?!$number_regex\z).*" '' $argv)

    set --local numbers (string match --invert -- '' $argv)
    set --local min $numbers[1]
    set --local max $numbers[1]

    for number in $numbers
        test $number -lt $min
        and set min $number

        test $number -gt $max
        and set max $number
    end

    set --local stats last=$numbers[-1] min=$min max=$max

    set --query _flag_min
    or set _flag_min $min

    set --query _flag_max
    or set _flag_max $max

    set --local bars ▁ ▂ ▃ ▄ ▅ ▆ ▇ █

    for value in $argv
        if test -z "$value"
            printf %s ' '
        else if test $value -lt $_flag_min
            printf %s $bars[1]
        else if test $value -gt $_flag_max
            printf %s $bars[-1]
        else if test $_flag_min -eq $_flag_max
            printf %s $bars[4]
        else
            printf %s $bars[(math "ceil(($value - $_flag_min) / ($_flag_max - $_flag_min) * 7 + 0.5 - 1e-9)")]
        end
    end
    echo

    if set --query _flag_stats
        echo $stats
    end
end
