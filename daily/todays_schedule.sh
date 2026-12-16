#!/bin/bash

declare -ix year=$(date +%Y)
declare -ix month=$((10#$(date +%m)))

declare -ix date=$((10#$(date +%d)))
declare -ix date_tomorrow=$((10#$(date -d "tomorrow" +%d)))
declare -ix date_yesterday=$((10#$(date -d "yesterday" +%d)))

declare -ix day=$((10#$(date +%u)))
declare -ix day_tomorrow=$((10#$(date -d "tomorrow" +%u)))
declare -ix day_yesterday=$((10#$(date -d "yesterday" +%u)))

declare -ix hour_now=$((10#$(date +%H)))

days_of_the_week=('None' 'Mon' 'Tue' 'Wed' 'Thu' 'Fri' 'Sat' 'Sun')

declare -ix hours_in_day=24

export hour_blank="[________]"
export hour_filled="[########]"

declare print_color=''
get_print_color() {

    print_color=''
    declare -i hour_of_day=$1

    declare -i marker_index=0
    if [[ -z $number_of_markers ]]; then return; fi
    for ((marker_index=0; marker_index<$number_of_markers; marker_index++)); do
        declare -i marker_start_hour=${view_marker_start_times[marker_index]}
        declare -i marker_end_hour=${view_marker_end_times[marker_index]}
        declare marker_name=${view_marker_names[marker_index]}
        declare -i marker_date=${view_marker_dates[marker_index]}


        #First day of event
        if [[ $hour_of_day -eq $marker_start_hour \
        && $date -eq $marker_date ]]; then
            case "${view_marker_colours[marker_index]}" in
                '"Red"')print_color=Red;;
                '"Green"')print_color=Green;;
                '"Blue"')print_color=Blue;;
                '"Cyan"')print_color=Cyan;;
                '"Magenta"')print_color=Magenta;;
            esac
            continue
        #Consecuitive days of event within start month
        elif [[ $date -eq $marker_date ]]; then
            if (($hour_of_day >= $marker_start_hour && $hour_of_day <= $marker_end_hour)); then
                case "${view_marker_colours[marker_index]}" in
                    '"Red"')print_color=Red;;
                    '"Green"')print_color=Green;;
                    '"Blue"')print_color=Blue;;
                    '"Cyan"')print_color=Cyan;;
                    '"Magenta"')print_color=Magenta;;
                esac
            fi
        fi
    done

}; export -f get_print_color

add_unit_ones () {
    noon=$1
    declare -i time=$2
    if [[ $i -eq $hour_now && $date -eq $((10#$(date +%d))) ]]; then
        print_hour+="\e[33m $time $noon\e[0m "
        return
    fi

    case $print_color in
        'Red')print_hour+="\e[31m $time $noon\e[0m ";;
        'Green')print_hour+="\e[32m $time $noon\e[0m ";;
        'Blue')print_hour+="\e[34m $time $noon\e[0m ";;
        'Cyan')print_hour+="\e[36m $time $noon\e[0m ";;
        'Magenta')print_hour+="\e[35m $time $noon\e[0m ";;
        *)print_hour+=" $time $noon ";;
    esac
}; export -f add_unit_ones

add_unit_tens () {
    noon=$1
    declare -i time=$2
    if [[ $i -eq $hour_now && $date -eq $((10#$(date +%d))) ]]; then
        print_hour+="\e[33m$time $noon\e[0m "
        return
    fi

    case $print_color in
        'Red')print_hour+="\e[31m$time $noon\e[0m ";;
        'Green')print_hour+="\e[32m$time $noon\e[0m ";;
        'Blue')print_hour+="\e[34m$time $noon\e[0m ";;
        'Cyan')print_hour+="\e[36m$time $noon\e[0m ";;
        'Magenta')print_hour+="\e[35m$time $noon\e[0m ";;
        *)print_hour+="$time $noon ";;
    esac
}; export -f add_unit_tens


#function checks markers if time lies between them, sets variable to print out later
next_print=''
color_units () {
    next_print="[________] "
    declare -i hour_of_the_day=$1
    declare -i check_date=$2

    for ((index=0; index<$number_of_markers; index++)); do
        if [[ $check_date -eq ${view_marker_dates[index]} ]]; then
            #echo yo Hour:$hour_of_the_day Checking:$check_date  ${view_marker_names[index]}
            if [[ $hour_of_the_day -eq ${view_marker_start_times[index]} ]]; then
                single_name=${view_marker_names[index]}
                single_name=$(echo "$single_name" | tr -d '"')

                if [[ ${#single_name} -lt 8 ]]; then
                    num_spaces_to_add=$(( 8 - ${#single_name} ))
                    for ((k=0; k<$num_spaces_to_add; k++)); do single_name+=' '; done
                fi

                case "${view_marker_colours[index]}" in
                    '"Red"')next_print="\e[31m[${single_name:0:8}]\e[0m ";;
                    '"Green"')next_print="\e[32m[${single_name:0:8}]\e[0m ";;
                    '"Blue"')next_print="\e[34m[${single_name:0:8}]\e[0m ";;
                    '"Cyan"')next_print="\e[36m[${single_name:0:8}]\e[0m ";;
                    '"Magenta"')next_print="\e[35m[${single_name:0:8}]\e[0m ";;
                    *)next_print="[________] ";;
                esac
            elif (($hour_of_the_day >= ${view_marker_start_times[index]} && $hour_of_the_day <= ${view_marker_end_times[index]})); then
                case "${view_marker_colours[index]}" in
                    '"Red"')next_print="\e[31m$hour_filled\e[0m ";;
                    '"Green"')next_print="\e[32m$hour_filled\e[0m ";;
                    '"Blue"')next_print="\e[34m$hour_filled\e[0m ";;
                    '"Cyan"')next_print="\e[36m$hour_filled\e[0m ";;
                    '"Magenta"')next_print="\e[35m$hour_filled\e[0m ";;
                    *)next_print="[________] ";;
                esac
            fi 
        fi 
    done
}; export -f color_units

path_time_marker_file="./saves/time_markers.json"
create_day_grid () {

    source daily/time_marker_saving.sh
    declare -a view_marker_colours=()
    declare -a view_marker_names=()

    declare -a view_marker_start_times=()
    declare -a view_marker_end_times=()
    declare -a view_marker_dates=()

    declare -i number_of_markers
    read number_of_markers < $num_time_marker_path
    

    for ((i=0; i<$number_of_markers; i++)); do
        view_marker_colours+=($(jq --arg jq_index $i '.time_markers[$jq_index|tonumber].colour' $path_time_marker_file))
        view_marker_names+=("$(jq --arg jq_index $i '.time_markers[$jq_index|tonumber].name' $path_time_marker_file)")

        declare -i view_marker_start_time=$(jq '.time_markers['"$i"'].startHour' $path_time_marker_file)
        declare -i view_marker_end_time=$(jq '.time_markers['"$i"'].endHour' $path_time_marker_file)
        declare -i view_marker_date=$(jq '.time_markers['"$i"'].date' $path_time_marker_file)
        
        view_marker_start_times+=($view_marker_start_time)
        view_marker_end_times+=($view_marker_end_time)
        view_marker_dates+=($view_marker_date)
    done

    if [[ $date_yesterday -lt 10 ]]; then echo -ne "      [ ${days_of_the_week[day_yesterday]} 0$date_yesterday ] "
    else echo -ne "      [ ${days_of_the_week[day_yesterday]} $date_yesterday ] "; fi
    
    if [[ $date -lt 10 ]]; then echo -ne "\e[33m[ ${days_of_the_week[day]} 0$date ]\e[0m"
    else echo -ne "\e[33m[ ${days_of_the_week[day]} $date ]\e[0m"; fi

    if [[ $date_tomorrow -lt 10 ]]; then echo -e " [ ${days_of_the_week[day_tomorrow]} 0$date_tomorrow ]"
    else echo -e " [ ${days_of_the_week[day_tomorrow]} $date_tomorrow ]"; fi

    print_hour=''

    fill=false
    for ((i=1; i<=$hours_in_day; i++)); do
        get_print_color $i

        for ((j=0; j<=3; j++)); do
            if [[ $j -eq 0 && $i -lt $(( $hours_in_day / 2 )) ]]; then
                if (($i < 10)); then add_unit_ones "AM" $i
                else add_unit_tens "AM" $i; fi
            elif [[ $j -eq 0 && $i -eq 12 ]]; then 
                add_unit_tens "PM" $i
            elif [[ $j -eq 0 && $(( $i % 12 )) -eq 0 && $i -gt $(( $hours_in_day / 2 )) ]]; then 
                add_unit_tens "AM" 12
            elif [[ $j -eq 0 && $(( $i % 12 )) -lt 10 && $i -gt $(( $hours_in_day / 2 )) ]]; then 
                add_unit_ones "PM" $(( $i % 12 ))
            elif [[ $j -eq 0 && $(( $i % 12 )) -ge 10 && $i -gt $(( $hours_in_day / 2 )) ]]; then 
                add_unit_tens "PM" $(( $i % 12 ))
            else 
                #print singular columb
                #
                #
                #color_units $i $date_yesterday
                if [[ -z $num_time_marker_path ]]; then break; fi
                if [[ $j -eq 1 ]]; then
                    found=false
                    
                    for ((n=0; n<$number_of_time_markers; n++)); do
                        if [[ $date_yesterday -eq ${view_marker_dates[n]} ]]; then
                            color_units $i $date_yesterday
                            print_hour+="$next_print"
                            found=true
                            break
                        fi
                    done
                    if [[ $found == false ]]; then
                        print_hour+="[________] "
                    fi
                fi

                if [[ $j -eq 2 ]]; then
                    found=false
                    for ((n=0; n<$number_of_time_markers; n++)); do
                        if [[ $date -eq ${view_marker_dates[n]} ]]; then
                            color_units $i $date
                            print_hour+="$next_print"
                            found=true
                            break
                        fi
                    done
                    if [[ $found == false ]]; then
                        print_hour+="[________] "
                    fi
                fi

                if [[ $j -eq 3 ]]; then
                    found=false
                    for ((n=0; n<$number_of_time_markers; n++)); do
                        if [[ $date_tomorrow -eq ${view_marker_dates[n]} ]]; then
                            color_units $i $date_tomorrow
                            print_hour+="$next_print"
                            found=true
                            break
                        fi
                    done
                    if [[ $found == false ]]; then
                        print_hour+="[________] "
                    fi
                fi
            fi
        done
        print_hour+="\n"
    done
    echo
    echo -e "$print_hour"

}; export -f create_day_grid

daily_options='
[1] Navigate days
[2] To-Do list
[3] Add marker to time
[4] Edit time marker
[5] Exit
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
        3)daily/set_time_marker.sh;;
        4)daily/edit_time_marker.sh;;
        5)break;;
    esac 
done