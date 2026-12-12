#!/bin/bash

declare -ix year=$(date +%Y)
declare -ix month=$((10#$(date +%m)))

declare -ix date=$((10#$(date +%d)))
declare -ix date_tomorrow=$((10#$(date -d "tomorrow" +%d)))
declare -ix date_yesterday=$((10#$(date -d "yesterday" +%d)))

declare -ix day=$((10#$(date +%u)))
declare -ix day_tomorrow=$((10#$(date -d "tomorrow" +%u)))
declare -ix day_yesterday=$((10#$(date -d "yesterday" +%u)))

days_of_the_week=('None' 'Mon' 'Tue' 'Wed' 'Thu' 'Fri' 'Sat' 'Sun')

declare -ix hours_in_day=24

export hour_blank="[________]"

create_day_grid () {
    if [[ $date_yesterday -lt 10 ]]; then
        echo -ne "      [ ${days_of_the_week[day_yesterday]} 0$date_yesterday ] "
    else echo -ne "      [ ${days_of_the_week[day_yesterday]} $date_yesterday ] "; fi
    
    if [[ $date -lt 10 ]]; then
        echo -ne "\e[33m[ ${days_of_the_week[day]} 0$date ]\e[0m"
    else echo -ne "\e[33m[ ${days_of_the_week[day]} $date ]\e[0m"; fi

    if [[ $date_tomorrow -lt 10 ]]; then
        echo -e " [ ${days_of_the_week[day_tomorrow]} 0$date_tomorrow ]"
    else echo -e " [ ${days_of_the_week[day_tomorrow]} $date_tomorrow ]"; fi

    print_hour=''

    for ((i=1; i<=$hours_in_day; i++)); do
        if [[ $i -lt 12 ]]; then
            if (($i < 10)); then print_hour+=" $i"
            else print_hour+="$i"; fi

            print_hour+=" AM $hour_blank $hour_blank $hour_blank\n"
        elif [[ $i -eq 12 ]]; then
            print_hour+="$i"
            print_hour+=" PM $hour_blank $hour_blank $hour_blank\n"
        else
            if [[ $(( $i % 12 )) -eq 0 ]]; then
                print_hour+=12
                print_hour+=" AM $hour_blank $hour_blank $hour_blank\n"
            else
                if [[ $(( $i % 12 )) -lt 10 ]]; then
                    print_hour+=" $(( $i % 12 ))"
                else print_hour+="$(( $i % 12 ))"; fi
                print_hour+=" PM $hour_blank $hour_blank $hour_blank\n"
            fi
        fi
    done
    echo
    echo -e "$print_hour"

}; export -f create_day_grid

daily_options='
[1] Navigate days
[2] To-Do list
[3] Add marker to time
[4] Exit
'

while true; do
    clear
    echo
    print_header_date
    echo
    create_day_grid
    
    echo "$daily_options"

    read -n 1 -p "What to do! " option

    case $option in
        1)daily/weekly_nav.sh;;
        2)daily/todo_list.sh;;
        4)break;;
    esac 
done