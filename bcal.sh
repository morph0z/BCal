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
get_print_color() {
    
    #loop trough all events to see if day is within one of the events spans
    declare -i day_of_the_month=$1
    declare -i event_index=0

    for ((event_index=0; event_index<$number_of_events; event_index++)); do

        declare -i i_start_day=${view_events_start_days[event_index]}
        declare -i i_duration=${view_events_duration[event_index]}
        declare -i sum_end=$(( $i_start_day + $i_duration ))
        declare -i sum_end_im=$sum_end

        #echo $sum_end
        #echo $i_duration

        declare -i color_events_end_month=${view_events_start_months[event_index]}
        declare -i color_events_end_year=${view_events_start_years[event_index]}
        while (($sum_end > $days_in_month)); do
            days_in_chosen_month=$(cal $color_events_end_month $color_events_end_year |grep -E -v [a-z] |wc -w)
            if (( $color_events_end_month >= 12 )); then
                color_events_end_month=0
                color_events_end_year+=1
            fi
            color_events_end_month+=1
            sum_end=$(( $sum_end - $days_in_chosen_month ))
        done

        #First day of first event
        if [[ $day_of_the_month -eq ${view_events_start_days[event_index]} \
        && $month -eq ${view_events_start_months[event_index]} \
        && $year -eq ${view_events_start_years[event_index]} ]]; then
            case "${view_events_colours[event_index]}" in
                '"Red"')print_color=Red;;
                '"Green"')print_color=Green;;
                '"Blue"')print_color=Blue;;
                '"Cyan"')print_color=Cyan;;
                '"Magenta"')print_color=Magenta;;
            esac
            break
        elif (($day_of_the_month >= $i_start_day && $day_of_the_month <= $sum_end_im)); then
            if [[ $month -eq ${view_events_start_months[event_index]} && $year -eq ${view_events_start_years[event_index]} ]]; then
                case "${view_events_colours[event_index]}" in
                    '"Red"')print_color=Red;;
                    '"Green"')print_color=Green;;
                    '"Blue"')print_color=Blue;;
                    '"Cyan"')print_color=Cyan;;
                    '"Magenta"')print_color=Magenta;;
                esac
            fi
            break
        elif [[ $month -eq $(( ${view_events_start_months[event_index]} + 1 )) && $year -eq ${view_events_start_years[event_index]} ]]; then
            print_color=None
            if (($sum_end_im > $days_in_month)); then
                print_color=None
                rem_days=$(( $sum_end_im - $days_in_month ))

                if (($day_of_the_month >= 1 && $day_of_the_month <= $rem_days)); then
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
        elif [[ $month -eq $color_events_end_month && $year -eq $color_events_end_year ]]; then
            echo yo
            if [[ $month -ne $color_events_end_month ]]; then
                echo yo yo
                echo $sum_end
                
                print_color=None
                if (($day_of_the_month >= 1 && $day_of_the_month <= $sum_end)); then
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
        else print_color=None; fi
    done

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
    declare -a view_events_duration=()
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

        declare -i day_diffrence=0
        if [[ $view_event_start_month -eq $view_event_end_month && $view_event_start_year -eq $view_event_end_year ]]; then
            day_diffrence=$(( $view_event_end_day - $view_event_start_day ))
            #day_diffrence+=1
        elif [[ $view_event_start_year -eq $view_event_end_year ]]; then
            for ((j=$view_event_start_month; j<(( $view_event_end_month )); j++)); do
                day_diffrence+=$(cal $j $view_event_start_year |grep -E -v [a-z] |wc -w)
            done

            day_diffrence=$(( $day_diffrence - $view_event_start_day ))

            day_diffrence+=$view_event_end_day
            day_diffrence+=1
        elif [[ $view_event_start_year -ne $view_event_end_year ]]; then
            #leap year finding algo  https://www.geeksforgeeks.org/linux-unix/leap-year-program-with-bash-shell-scripting-in-windows/
            for ((j=view_event_start_year; j<$view_event_end_year; j++)); do
                a=$(( $j % 4 ))
                b=$(( $j % 100 ))
                c=$(( $j % 400 ))
                if [[ $a -eq 0 ]]; then
                    if [[ $b -ne 0 ]]; then
                        day_diffrence+=366
                        continue
                    fi
                elif [[ $c -eq 0 ]]; then
                    day_diffrence+=366
                    continue
                fi

                day_diffrence+=365
            done

            
            for ((j=$view_event_start_month; j>$view_event_end_month; j--)); do
                day_diffrence=$(( $day_diffrence - $(cal $j $view_event_end_year |grep -E -v [a-z] |wc -w) ))
            done
            if [[ $view_event_start_day -ne  $view_event_end_day ]]; then
                day_diffrence+=$(( $view_event_end_day - $view_event_start_day ))
            fi
        fi

        #color, start day, length
        view_events_colours+=($view_event_colour)
        view_events_start_days+=($view_event_start_day)
        view_events_start_months+=($view_event_start_month)
        view_events_start_years+=($view_event_start_year)
        view_events_duration+=($day_diffrence)


        #echo "$(jq '.events['"$i"'].name' saves/events.json): $day_diffrence"
    done

    export cal_grid=

    declare -i inc=0
    for ((i=0; i<$weeks_in_month; i++)); do
        for ((j=0; j<$days_in_week; j++)); do
            inc+=1
            if [[ $inc -le $days_in_month ]]; then
                get_print_color $inc
                

                #get_print_color_loop 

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
                        #break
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
                        #break
                    fi
                fi
                #done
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