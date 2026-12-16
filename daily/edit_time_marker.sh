#!/bin/bash

# nest
    temp=$(jq '.time_markers[].name' saves/time_markers.json)
    declare -a view_markers_name=()
    eval 'for word in '$temp'; do view_markers_name+=("$word"); done'

    temp=$(jq '.time_markers[].colour' saves/time_markers.json)
    declare -a view_markers_colour=()
    eval 'for word in '$temp'; do view_markers_colour+=("$word"); done'

    temp=$(jq '.time_markers[].startHour' saves/time_markers.json)
    declare -a view_markers_start_hour=()
    eval 'for word in '$temp'; do view_markers_start_hour+=("$word"); done'
    temp=$(jq '.time_markers[].endHour' saves/time_markers.json)
    declare -a view_markers_end_hour=()
    eval 'for word in '$temp'; do view_markers_end_hour+=("$word"); done'

    temp=$(jq '.time_markers[].date' saves/time_markers.json)
    declare -a view_markers_date=()
    eval 'for word in '$temp'; do view_markers_date+=("$word"); done'

    declare -i amount_of_markers=${#view_markers_name[@]}

clear

days_in_month=$(cal $month $year |grep -E -v [a-z] |wc -w)


source daily/time_marker_saving.sh 

edit_options="
[1] Backwards a marker
[2] Forwards a marker

[3] Change name

[4] Change start time
[5] Change end time
[6] Change date

[7] Change colour

[8] Delete marker

[9] Exit
"

declare -i index=0
while true; do
    clear

    if [[ ${#view_markers_name[@]} -eq 0 ]]; then echo No time markers! ; sleep 1; break; fi

    display_start_hour=
    display_end_hour=

    if [[ ${view_markers_start_hour[index]} -lt 12 ]]; then display_start_hour="${view_markers_start_hour[index]} AM"
    elif [[ ${view_markers_start_hour[index]} -eq 24 ]]; then display_start_hour="12 AM"
    elif [[ ${view_markers_start_hour[index]} -gt 12 ]]; then display_start_hour="$(( ${view_markers_start_hour[index]} - 12 )) PM"
    elif [[ ${view_markers_start_hour[index]} -eq 12 ]]; then display_start_hour="12 PM"; fi

    if [[ ${view_markers_end_hour[index]} -lt 12 ]]; then display_end_hour="${view_markers_end_hour[index]} AM"
    elif [[ ${view_markers_end_hour[index]} -eq 24 ]]; then display_end_hour="12 AM"
    elif [[ ${view_markers_end_hour[index]} -gt 12 ]]; then display_end_hour="$(( ${view_markers_end_hour[index]} - 12 )) PM"
    elif [[ ${view_markers_end_hour[index]} -eq 12 ]]; then display_end_hour="12 PM"; fi

    
    display_date=
    if [[ ${view_markers_date[index]} -eq 1 ]]; then display_date="The First"
    elif [[ ${view_markers_date[index]} -eq 2 ]]; then display_date="The Second"
    elif [[ ${view_markers_date[index]} -gt 2 ]]; then display_date="The ${view_markers_date[index]}th"; fi


    echo 
    echo 
    echo Name: ${view_markers_name[index]}
    echo
    echo "-------------------------"
    echo
    echo Start Hour: $display_start_hour
    echo End Hour: $display_end_hour
    echo
    echo Date: $display_date every month
    echo
    echo "-------------------------"
    echo
    echo Colour: ${view_markers_colour[index]}

    echo
    echo "$edit_options"
    read -n 1 -p "What to do! " option

    case $option in
        '1')
            index=$(( $index - 1 ))
            if [[ $index -lt 0 ]]; then index=$(( $amount_of_markers - 1 )); fi
        ;;
        '2')
            index+=1
            if [[ $index -ge $amount_of_markers ]]; then index=0; fi
        ;;
        '3')
            if [[ ! -z ${view_markers_name[index]} ]]; then
                copy_start_time=${view_markers_start_hour[index]}
                copy_end_time=${view_markers_end_hour[index]}
                copy_date=${view_markers_date[index]}

                echo
                read -p "New name: " new_name
                if [[ -z $new_name ]]; then
                    echo "Can't rename!"
                    sleep 1
                    break
                fi

                echo "$(jq --arg jq_index "$index" \
                'del(.time_markers[$jq_index|tonumber])'\
                ./saves/time_markers.json)"\
                > ./saves/time_markers.json

                declare -i number_of_markers
                read number_of_markers < "./saves/number_of_markers.txt"
                number_of_markers=$(( $number_of_markers - 1 ))
                echo $number_of_markers > "./saves/number_of_markers.txt"

                source daily/time_marker_saving.sh 
                save_time_marker "$new_name" "${view_markers_colour[index]}" ${view_markers_start_hour[index]} ${view_markers_end_hour[index]} ${view_markers_date[index]}
                sleep 1
                break
            else
                echo "Can't change name!"
                sleep 1
            fi
        ;;
        '4')
            if [[ ! -z ${view_markers_name[index]} ]]; then

                echo
                declare -i new_start_hour
                read -p "Start time (don't add am or pm yet): " new_start_hour
                
                if [[ $new_start_hour -gt 12 || $new_start_hour -lt 0 ]]; then echo -e "\e[31mInvalid hour!\e[0m";sleep 0.3; break; fi
                if [[ ! $new_start_hour =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m";sleep 0.3; break; fi
                if [[ ! -z $new_start_hour ]]; then :
                else echo -e "\e[31mStart time required!\e[0m";sleep 0.3; break; fi

                echo
                read -p "AM or PM: " start_hour_noon

                start_pm_or_am=''
                case $start_hour_noon in
                    am|AM|Am|a)start_pm_or_am='AM';;
                    pm|PM|Pm|p)start_pm_or_am='PM';;
                    *)echo -e "\e[31mNot valid!\e[0m";sleep 0.3; break;;
                esac

                if [[ $start_pm_or_am == 'PM' && $new_start_hour -ne 12 ]]; then new_start_hour+=12; fi
                if [[ $start_pm_or_am == 'AM' && $new_start_hour -eq 12 ]]; then echo -e "\e[31mCan't start at the end of the day!\e[0m";sleep 0.3; break; fi

                if [[ -z $start_pm_or_am ]]; then echo -e "\e[31mField required!\e[0m";sleep 0.3; break; fi

                if [[ $new_start_hour -lt ${view_markers_end_hour[index]} ]]; then echo -e "\e[31mCan't end in past!\e[0m";sleep 0.3; break; fi

                echo "$(jq --arg jq_index "$index" \
                'del(.time_markers[$jq_index|tonumber])'\
                ./saves/time_markers.json)"\
                > ./saves/time_markers.json

                declare -i number_of_markers
                read number_of_markers < "./saves/number_of_markers.txt"
                number_of_markers=$(( $number_of_markers - 1 ))
                echo $number_of_markers > "./saves/number_of_markers.txt"

                source daily/time_marker_saving.sh 
                save_time_marker "${view_markers_name[index]}" "${view_markers_colour[index]}" $new_start_hour ${view_markers_end_hour[index]} ${view_markers_date[index]}
                sleep 1
                break
            else
                echo "Can't set start hour!"
                sleep 1
            fi
        ;;
        '5')
            if [[ ! -z ${view_markers_name[index]} ]]; then
                echo
                declare -i new_end_hour
                read -p "End time (don't add am or pm yet): " new_end_hour
                
                if [[ $new_end_hour -gt 12 || $new_end_hour -lt 0 ]]; then echo -e "\e[31mInvalid hour!\e[0m";sleep 0.3; break; fi
                if [[ ! $new_end_hour =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m";sleep 0.3; break; fi
                if [[ ! -z $new_end_hour ]]; then break
                else echo -e "\e[31mEnd time required!\e[0m";sleep 0.3;break; fi

                echo
                read -p "AM or PM: " end_hour_noon
                
                end_pm_or_am=''
                case $end_hour_noon in
                    am|AM|Am|a)end_pm_or_am='AM';;
                    pm|PM|Pm|p)end_pm_or_am='PM';;
                    *)echo -e "\e[31mNot valid!\e[0m";sleep 0.3; break;;
                esac

                if [[ $end_pm_or_am == 'PM' && $new_end_hour -ne 12 ]]; then new_end_hour+=12; fi
                if [[ $end_pm_or_am == 'AM' && $new_end_hour -eq 12 ]]; then new_end_hour+=12; fi

                if [[ ${view_markers_start_hour[index]} -gt $new_end_hour ]]; then echo -e "\e[31mCan't end in the past!\e[0m";sleep 0.3; break; fi

                if [[ -z $end_pm_or_am ]]; then echo -e "\e[31mField required!\e[0m";sleep 0.3; break; fi

                echo "$(jq --arg jq_index "$index" \
                'del(.time_markers[$jq_index|tonumber])'\
                ./saves/time_markers.json)"\
                > ./saves/time_markers.json

                declare -i number_of_markers
                read number_of_markers < "./saves/number_of_markers.txt"
                number_of_markers=$(( $number_of_markers - 1 ))
                echo $number_of_markers > "./saves/number_of_markers.txt"

                source daily/time_marker_saving.sh 
                #save_time_marker "${view_markers_name[index]}" "${view_markers_colour[index]}" ${view_markers_start_hour[index]} ${view_markers_end_hour[index]} ${view_markers_date[index]}
                save_time_marker "${view_markers_name[index]}" "${view_markers_colour[index]}" ${view_markers_start_hour[index]} $new_end_hour ${view_markers_date[index]}
                sleep 1
                break
            else
                echo "Can't set end hour!"
                sleep 1
            fi
        ;;
        '6')
            if [[ ! -z ${view_markers_name[index]} ]]; then
                echo

                declare -i new_marker_date
                read -p "Date this happens (1-$days_in_month): " new_marker_date
                if [[ $new_marker_date -gt $days_in_month || $new_marker_date -le 0 ]]; then echo -e '\e[31mInvalid day!\e[0m';sleep 0.3; break; fi
                if [[ ! $new_marker_date =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m";sleep 0.3; break; fi
                if [[ -z $new_marker_date ]]; then echo -e "\e[31mField required!\e[0m";sleep 0.3; break; fi

                echo "$(jq --arg jq_index "$index" \
                'del(.time_markers[$jq_index|tonumber])'\
                ./saves/time_markers.json)"\
                > ./saves/time_markers.json

                declare -i number_of_markers
                read number_of_markers < "./saves/number_of_markers.txt"
                number_of_markers=$(( $number_of_markers - 1 ))
                echo $number_of_markers > "./saves/number_of_markers.txt"

                source daily/time_marker_saving.sh 
                save_time_marker "${view_markers_name[index]}" "${view_markers_colour[index]}" ${view_markers_start_hour[index]} ${view_markers_end_hour[index]} $new_marker_date
                sleep 1
                break
            else
                echo "Can't set date!"
                sleep 1
            fi
        ;;
        '7')
            if [[ ! -z ${view_markers_name[index]} ]]; then
                colour_options='View colour 
                (
                - Red
                - Green
                - Blue
                - Cyan
                - Magenta 
                ): '


                echo
                read -p "$colour_options" new_marker_colour

                proper_colour_name=''
                case $new_marker_colour in
                    Red|red|r)proper_colour_name='Red';;
                    Green|green|g)proper_colour_name='Green';;
                    Blue|blue|b)proper_colour_name='Blue';;
                    Cyan|cyan|c)proper_colour_name='Cyan';;
                    Magenta|magenta|m)proper_colour_name='Magenta';;
                    *)echo -e "\e[31mColor not in list!\e[0m";sleep 0.3; break;;
                esac

                echo "$(jq --arg jq_index "$index" \
                'del(.time_markers[$jq_index|tonumber])'\
                ./saves/time_markers.json)"\
                > ./saves/time_markers.json

                declare -i number_of_markers
                read number_of_markers < "./saves/number_of_markers.txt"
                number_of_markers=$(( $number_of_markers - 1 ))
                echo $number_of_markers > "./saves/number_of_markers.txt"

                source daily/time_marker_saving.sh 
                save_time_marker "${view_markers_name[index]}" "$proper_colour_name" ${view_markers_start_hour[index]} ${view_markers_end_hour[index]} ${view_markers_date[index]}
                sleep 1
                break
            else
                echo "Can't change colour!"
                sleep 1
            fi
        ;;
        '8')        
            if [[ ! -z ${view_event_name[index]} ]]; then
                echo
                read -p "Are you sure? (y/n) " confirm

                case $confirm in
                    y)
                        echo "$(jq --arg jq_index "$index" \
                        'del(.time_markers[$jq_index|tonumber])'\
                        ./saves/time_markers.json)"\
                        > ./saves/time_markers.json

                        declare -i number_of_markers
                        read number_of_markers < "./saves/number_of_markers.txt"
                        number_of_markers=$(( $number_of_markers - 1 ))
                        echo $number_of_markers > "./saves/number_of_markers.txt"

                        echo "Marker deleted!"
                        sleep 1
                        break
                    ;;
                    n)
                        echo "Marker NOT deleted!"
                        sleep 1 
                    ;;
                esac
            else
                echo "Can't delete!"
                sleep 1
            fi
        ;;
        '9')break;;
    esac
done