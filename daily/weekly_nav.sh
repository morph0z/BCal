#!/bin/bash

nav_options='
[1] Last day
[2] Next day
[3] Exit
'

days_of_the_week=('None' 'Mon' 'Tue' 'Wed' 'Thu' 'Fri' 'Sat' 'Sun')
month_arr=(NONE January Feburary March April May June July August September October November December)

declare -ix day_pos=$day
declare -ix date_pos=$date
declare -ix month_pos=$month

while true; do
    
    day=$day_pos
    date=$date_pos
    month=$month_pos

    month_text=${month_arr[month]}

    days_in_month=$(cal $month_pos $year |grep -E -v [a-z] |wc -w)

    day_tomorrow=$(( $day_pos + 1 ))
    if [[ $day_tomorrow -gt 7 ]]; then day_tomorrow=1; fi
    day_yesterday=$(( $day_pos - 1 ))
    if [[ $day_yesterday -lt 1 ]]; then day_yesterday=7; fi

    date_tomorrow=$(( $date_pos + 1 ))
    if [[ $date_tomorrow -gt $days_in_month ]]; then date_tomorrow=1; fi
    date_yesterday=$(( $date_pos - 1 ))
    if [[ $date_yesterday -lt 1 ]]; then date_yesterday=$(cal $(( $month_pos - 1)) $year |grep -E -v [a-z] |wc -w); fi

    if [[ $day_pos -gt 7 ]]; then day_pos=1; fi
    if [[ $day_pos -lt 1 ]]; then day_pos=7; fi

    clear
    echo
    print_header_date
    echo
    create_day_grid

    echo "$nav_options"

    read -n 1 -p "Navigate: " option

    case $option in
        '1')
            if [[ $month_pos -ge 1 ]]; then
                date_pos=$(( $date_pos - 1 ))
                day_pos=$(( $day_pos - 1 ))

                if [[ $day_pos -lt 1 ]]; then day_pos=7; fi

                if [[ $date_pos -le 0 ]]; then
                    month_pos=$(( $month_pos - 1 ))
                    date_pos=$(cal $month_pos $year |grep -E -v [a-z] |wc -w)
                fi                
            else
                echo "Can't go that far!"
                sleep 1
            fi
        ;;
        '2')
            if [[ $month_pos -le 12 ]]; then
                date_pos+=1
                day_pos+=1

                if [[ $day_pos -gt 7 ]]; then day_pos=1; fi

                if [[ $date_pos -gt $(cal $month_pos $year |grep -E -v [a-z] |wc -w) ]]; then
                    month_pos+=1
                    date_pos=1
                fi
            else
                echo "Can't go that far!"
                sleep 1
            fi
        ;;
        '3')break; ./bcal.sh ;;
    esac

done
