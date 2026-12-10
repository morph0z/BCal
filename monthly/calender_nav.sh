#!/bin/bash

clear

#save cur day with month and year
declare cur_day=($(date +%d) $(date +%m) $(date +%Y))

selectable_options="
[1] Backwards a month
[2] Forward a month
[3] Backwards a year
[4] Forwards a year
[5] Exit
"

declare -ix month_pos=$month
declare -ix year_pos=$year
month_text=$(date +%B)

month_arr=(NONE January Feburary March April May June July August September October November December)

while true; do
    clear

    month=$month_pos
    year=$year_pos
    month_text=${month_arr[month]}
    days_in_month=$(cal $month_pos $year_pos |grep -E -v [a-z] |wc -w)

    print_header_date
    echo
    create_month_grid

    echo "$selectable_options"
    echo "Month View: $month_pos"
    echo "Year View: $year_pos"

    read -n 1 -p "Navigate: " option

    case $option in
        '1')
            month_pos=$(( $month_pos - 1 ))

            if [[ $month_pos -le 0 ]]; then
                month_pos=12
                year_pos=$(( $year_pos - 1 ))
            fi
        ;;
        '2')
            month_pos+=1

            if [[ $month_pos -gt 12 ]]; then
                month_pos=1
                year_pos+=1
            fi
        ;;
        '3')year_pos=$(( $year_pos - 1 ));;
        '4')year_pos+=1;;
        '5')break; ./bcal.sh ;;
    esac

done