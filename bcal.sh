#!/bin/bash

declare -ix year=$(date +%Y)
declare -ix date=$(date +%d)
declare -ix month=$(date +%m)
declare month_text=$(date +%B)
#Random flipping blog is goated https://sleeplessbeastie.eu/2013/03/24/how-to-get-number-of-days-in-a-month-using-shell-commands/
declare -ix days_in_month=$(cal $(date +"%m %Y") | awk 'NF {DAYS = $NF}; END {print DAYS}')
export day=$(date +%u)

declare -ix weeks_in_month=5
declare -ix days_in_week=7

#save cur day with month and year
declare cur_day=($(date +%d) $(date +%m) $(date +%Y))

create_month_grid () {
    


    export cal_grid=

    declare -i inc=0
    for ((i=0; i<$weeks_in_month; i++)); do
        for ((j=0; j<$days_in_week; j++)); do
            inc+=1
            if [[ $inc -le $days_in_month ]]; then
                if [[ $inc -lt 10 ]]; then
                    if [[ $inc -eq ${cur_day[0]} && $month -eq ${cur_day[1]} && $year -eq ${cur_day[2]} ]]; then
                        cal_grid+="\e[33m[*0$inc*]\e[0m"
                    #elif [[  ]] for events and tasks
                    else
                        cal_grid+="[ 0$inc ]"
                    fi
                else
                    if [[ $inc -eq ${cur_day[0]} && $month -eq ${cur_day[1]} && $year -eq ${cur_day[2]} ]]; then
                        cal_grid+="[*$inc*]"
                    #elif [[  ]]
                    else
                        cal_grid+="[ $inc ]"
                    fi
                fi
            fi
        done
        cal_grid+='\n'
    done

    echo -e "$cal_grid"
}; export -f create_month_grid

selectable_options="
[1] Navigate calender
[2] Set event
[3] Set task
[4] View today's schedule
[5] Exit
"

function print_header_date {
    #Center header
    export header_text="$year - $month_text"

    declare -i term_hight=$(tput lines)
    declare -i term_width=$(tput cols)
    declare -i center_term=$(( $term_width / 2 ))
    center_text_at=$(( $center_term - "${#header_text}" ))
    for ((i=0; i<$center_text_at; i++)); do echo -n ' '; done

    echo $header_text
}; export -f print_header_date

source ./event_task_saving.sh
initilize_json_save

while true; do
    clear
    
    print_header_date
    echo
    create_month_grid

    echo "$selectable_options"
    read -n 1 -p "What to do! " option

    case $option in
        1)./calender_nav.sh;;
        2)./setting_event.sh;;
        3)./setting_task.sh;;
        4);;
        5)
            echo -e "\nStay on task!"
            break
        ;;
    esac 
done