#!/bin/bash

declare -ix year=$(date +%Y)
declare -ix date=$((10#$(date +%d)))
declare -ix month=$((10#$(date +%m)))
declare -x month_text=$(date +%B)
#Random flipping blog is goated https://sleeplessbeastie.eu/2013/03/24/how-to-get-number-of-days-in-a-month-using-shell-commands/
declare -ix days_in_month=$(cal $(date +"%m %Y") | awk 'NF {DAYS = $NF}; END {print DAYS}')
export day=$(date +%u)

declare -ix weeks_in_month=5
declare -ix days_in_week=7

#save cur day with month and year
declare cur_day=($(date +%d) $(date +%m) $(date +%Y))



declare print_color=''
declare event_or_task=''
get_print_color() {
    print_color=None
    #loop trough all events to see if day is within one of the events spans
    declare -i day_of_the_month=$1

    declare -i event_index=0
    declare -i task_index=0

    for ((event_index=0; event_index<$number_of_events; event_index++)); do

        declare -i e_start_day=${view_events_start_days[event_index]}
        declare -i e_start_day=${view_events_end_days[event_index]}

        declare -i events_start_month=${view_events_start_months[event_index]}
        declare -i events_start_year=${view_events_start_years[event_index]}

        declare -i events_end_month=${view_events_end_months[event_index]}
        declare -i events_end_year=${view_events_end_years[event_index]}
        
        declare -i first_month_days=$(cal ${view_events_start_months[event_index]} ${view_events_start_years[event_index]} |grep -E -v [a-z] |wc -w)

        #First day of event
        if [[ $day_of_the_month -eq e_start_day \
        && $month -eq $events_start_month \
        && $year -eq $events_start_year ]]; then
            print_color=None
            event_or_task='Event'
            case "${view_events_colours[event_index]}" in
                '"Red"')print_color=Red;;
                '"Green"')print_color=Green;;
                '"Blue"')print_color=Blue;;
                '"Cyan"')print_color=Cyan;;
                '"Magenta"')print_color=Magenta;;
            esac
            break
        #Consecuitive days of event within start month
        elif [[ $month -eq $events_start_month && $year -eq $events_start_year ]]; then
            print_color=None
            if (($events_end_month > $events_start_month || $events_end_year > $events_start_year)); then
                if (($day_of_the_month >= $e_start_day && $day_of_the_month <= $days_in_month)); then
                    event_or_task='Event'
                    case "${view_events_colours[event_index]}" in
                        '"Red"')print_color=Red;;
                        '"Green"')print_color=Green;;
                        '"Blue"')print_color=Blue;;
                        '"Cyan"')print_color=Cyan;;
                        '"Magenta"')print_color=Magenta;;
                    esac
                fi
            else
                if (($day_of_the_month >= $e_start_day && $day_of_the_month <= $e_start_day)); then
                    event_or_task='Event'
                    case "${view_events_colours[event_index]}" in
                        '"Red"')print_color=Red;;
                        '"Green"')print_color=Green;;
                        '"Blue"')print_color=Blue;;
                        '"Cyan"')print_color=Cyan;;
                        '"Magenta"')print_color=Magenta;;
                    esac
                fi
            fi
            break
        #days of event spreading accross months
        elif [[ $month -ne $events_start_month && $month -ne $events_end_month ]]; then
            print_color=None
            if (($month > $events_start_month || $year > $events_start_year)); then
                if (($month < $events_end_month && $year <= $events_end_year)); then
                    if (($day_of_the_month >= 1 && $day_of_the_month <= $days_in_month)); then
                        event_or_task='Event'
                        case "${view_events_colours[event_index]}" in
                            '"Red"')print_color=Red;;
                            '"Green"')print_color=Green;;
                            '"Blue"')print_color=Blue;;
                            '"Cyan"')print_color=Cyan;;
                            '"Magenta"')print_color=Magenta;;
                        esac
                    fi
                fi
            fi
            break
        #At the last month
        elif [[ $month -eq $events_end_month && $year -eq $events_end_year ]]; then
            print_color=None
            if (($day_of_the_month >= 1 && $day_of_the_month <= $e_start_day)); then
                event_or_task='Event'
                case "${view_events_colours[event_index]}" in
                    '"Red"')print_color=Red;;
                    '"Green"')print_color=Green;;
                    '"Blue"')print_color=Blue;;
                    '"Cyan"')print_color=Cyan;;
                    '"Magenta"')print_color=Magenta;;
                esac
            fi
            break
        else print_color=None; event_or_task=''; fi
    done

    for ((task_index=0; task_index<$number_of_events; task_index++)); do

}; export -f get_print_color

#~~ for events
#!! for tasks
create_month_grid () {
    source monthly/event_task_saving.sh

    declare -a view_events_colours=()
    declare -a view_events_names=()

    declare -a view_events_start_days=()
    declare -a view_events_start_months=()
    declare -a view_events_start_years=()

    declare -a view_events_end_days=()
    declare -a view_events_end_months=()
    declare -a view_events_end_years=()

    declare -i number_of_events
    read number_of_events < $num_events_path
    for ((i=0; i<$number_of_events; i++)); do
        view_event_colour=$(jq '.events['"$i"'].colour' $path_events_file)
        view_events_names+=$(jq '.events['"$i"'].name' $path_events_file)

        declare -i view_event_start_day=$(jq '.events['"$i"'].startingDay' $path_events_file)
        declare -i view_event_end_day=$(jq '.events['"$i"'].endingDay' $path_events_file)

        declare -i view_event_start_month=$(jq '.events['"$i"'].startingMonth' $path_events_file)
        declare -i view_event_end_month=$(jq '.events['"$i"'].endingMonth' $path_events_file)

        declare -i view_event_start_year=$(jq '.events['"$i"'].startingYear' $path_events_file)
        declare -i view_event_end_year=$(jq '.events['"$i"'].endingYear' $path_events_file)

        #color, start day, length
        view_events_colours+=($view_event_colour)

        view_events_start_days+=($view_event_start_day)
        view_events_start_months+=($view_event_start_month)
        view_events_start_years+=($view_event_start_year)

        view_events_end_days+=($view_event_end_day)
        view_events_end_months+=($view_event_end_month)
        view_events_end_years+=($view_event_end_year)
    done

    #task loop

    export cal_grid=

    declare -i inc=0
    for ((i=0; i<$weeks_in_month; i++)); do
        for ((j=0; j<$days_in_week; j++)); do
            inc+=1
            if [[ $inc -le $days_in_month ]]; then
                get_print_color $inc

                if [[ $inc -lt 10 ]]; then
                    if [[ $inc -eq $((10#${cur_day[0]})) && $month -eq $((10#${cur_day[1]})) && $year -eq $((10#${cur_day[2]})) ]]; then
                        cal_grid+="\e[33m[*0$inc*]\e[0m"
                        continue
                    else
                        case $print_color in
                            'Red')cal_grid+="\e[31m[~0$inc~]\e[0m";;
                            'Green')cal_grid+="\e[32m[~0$inc~]\e[0m";;
                            'Blue')cal_grid+="\e[34m[~0$inc~]\e[0m";;
                            'Cyan')cal_grid+="\e[36m[~0$inc~]\e[0m";;
                            'Magenta')cal_grid+="\e[35m[~0$inc~]\e[0m";;
                            *)cal_grid+="[ 0$inc ]";;
                        esac
                    fi
                else
                    if [[ $inc -eq $((10#${cur_day[0]})) && $month -eq $((10#${cur_day[1]})) && $year -eq $((10#${cur_day[2]})) ]]; then
                        cal_grid+="\e[33m[*$inc*]\e[0m"
                        continue
                    else
                        case $print_color in
                            'Red')cal_grid+="\e[31m[~$inc~]\e[0m";;
                            'Green')cal_grid+="\e[32m[~$inc~]\e[0m";;
                            'Blue')cal_grid+="\e[34m[~$inc~]\e[0m";;
                            'Cyan')cal_grid+="\e[36m[~$inc~]\e[0m";;
                            'Magenta')cal_grid+="\e[35m[~$inc~]\e[0m";;
                            *)cal_grid+="[ $inc ]";;
                        esac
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
[4] Edit Events/Tasks
[5] View today's schedule
[6] Exit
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

source monthly/event_task_saving.sh
initilize_json_save

while true; do
    clear
    
    print_header_date
    echo
    create_month_grid

    echo "$selectable_options"
    read -n 1 -p "What to do! " option

    case $option in
        1)monthly/calender_nav.sh;;
        2)monthly/setting_event.sh;;
        3)monthly/setting_task.sh;;
        4)monthly/edit_task_event.sh;;
        5);;
        6)
            echo -e "\nStay on task!"
            break
        ;;
    esac 
done