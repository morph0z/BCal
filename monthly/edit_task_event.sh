#!/bin/bash

#Event vars
    temp=$(jq '.events[].name' saves/events.json)
    declare -a view_event_name=()
    eval 'for word in '$temp'; do view_event_name+=("$word"); done'

    temp=$(jq '.events[].colour' saves/events.json)
    declare -a view_event_colour=()
    eval 'for word in '$temp'; do view_event_colour+=("$word"); done'

    temp=$(jq '.events[].startingDay' saves/events.json)
    declare -a view_event_start_day=()
    eval 'for word in '$temp'; do view_event_start_day+=("$word"); done'
    temp=$(jq '.events[].endingDay' saves/events.json)
    declare -a view_event_end_day=()
    eval 'for word in '$temp'; do view_event_end_day+=("$word"); done'

    temp=$(jq '.events[].startingMonth' saves/events.json)
    declare -a view_event_start_month=()
    eval 'for word in '$temp'; do view_event_start_month+=("$word"); done'
    temp=$(jq '.events[].endingMonth' saves/events.json)
    declare -a view_event_end_month=()
    eval 'for word in '$temp'; do view_event_end_month+=("$word"); done'

    temp=$(jq '.events[].startingYear' saves/events.json)
    declare -a view_event_start_year=()
    eval 'for word in '$temp'; do view_event_start_year+=("$word"); done'
    temp=$(jq '.events[].endingYear' saves/events.json)
    declare -a view_event_end_year=()
    eval 'for word in '$temp'; do view_event_end_year+=("$word"); done'

    declare -i amount_of_events=${#view_event_name[@]}


#Task vars
    temp=$(jq '.tasks[].name' saves/tasks.json)
    declare -a view_task_name=()
    eval 'for word in '$temp'; do view_task_name+=("$word"); done'

    temp=$(jq '.tasks[].colour' saves/tasks.json)
    declare -a view_task_colour=()
    eval 'for word in '$temp'; do view_task_colour+=("$word"); done'

    temp=$(jq '.tasks[].startingDay' saves/tasks.json)
    declare -a view_task_start_day=()
    eval 'for word in '$temp'; do view_task_start_day+=("$word"); done'
    temp=$(jq '.tasks[].endingDay' saves/tasks.json)
    declare -a view_task_end_day=()
    eval 'for word in '$temp'; do view_task_end_day+=("$word"); done'

    temp=$(jq '.tasks[].startingMonth' saves/tasks.json)
    declare -a view_task_start_month=()
    eval 'for word in '$temp'; do view_task_start_month+=("$word"); done'
    temp=$(jq '.tasks[].endingMonth' saves/tasks.json)
    declare -a view_task_end_month=()
    eval 'for word in '$temp'; do view_task_end_month+=("$word"); done'

    temp=$(jq '.tasks[].startingYear' saves/tasks.json)
    declare -a view_task_start_year=()
    eval 'for word in '$temp'; do view_task_start_year+=("$word"); done'
    temp=$(jq '.tasks[].endingYear' saves/tasks.json)
    declare -a view_task_end_year=()
    eval 'for word in '$temp'; do view_task_end_year+=("$word"); done'

    declare -i amount_of_tasks=${#view_task_name[@]}

clear

edit_options="
[1] Edit events
[2] Edit tasks
[3] Exit
"

edit_options_event="
[1] Backwards an event
[2] Forwards an event

[3] Change name

[4] Change start date
[5] Change end date

[6] Change colour

[7] Delete event

[8] Exit
"

edit_options_task="
[1] Backwards a task
[2] Forwards a task

[3] Change name

[4] Change start date
[5] Change end date

[6] Change colour

[7] Delete task

[8] Exit
"

echo "$edit_options"
read -n 1 -p "What to edit! " option

months_of_year=(None Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec )

function editing_events {
    source monthly/event_task_saving.sh 

    declare -i index=0
    while true; do
        clear

        if [[ ${#view_event_name[@]} -eq 0 ]]; then echo No events! ; sleep 1; break; fi

        echo 
        echo 
        echo Name: ${view_event_name[index]}
        echo
        echo "-------------------------"
        echo
        echo Start Date: ${months_of_year[${view_event_start_month[index]}]} ${view_event_start_day[index]}, ${view_event_start_year[index]}
        echo
        echo End Date: ${months_of_year[${view_event_end_month[index]}]} ${view_event_end_day[index]}, ${view_event_end_year[index]}
        echo
        echo "-------------------------"
        echo
        echo Colour: ${view_event_colour[index]}

        echo
        echo "$edit_options_event"
        read -n 1 -p "What to do! " option_event

        case $option_event in
            '1')
                index=$(( $index - 1 ))
                if [[ $index -lt 0 ]]; then index=$(( $amount_of_events - 1 )); fi
            ;;
            '2')
                index+=1
                if [[ $index -ge $amount_of_events ]]; then index=0; fi
            ;;
            '3')
                if [[ ! -z ${view_event_name[index]} ]]; then
                    copy_start_date=(${view_event_start_day[index]} ${view_event_start_month[index]} ${view_event_start_year[index]})
                    copy_end_date=(${view_event_end_day[index]} ${view_event_end_month[index]} ${view_event_end_year[index]})
                    
                    echo
                    read -p "New name: " new_name
                    if [[ -z $new_name ]]; then
                        echo "Can't rename!"
                        sleep 1
                        break
                    fi

                    echo "$(jq --arg jq_index "$index" \
                    'del(.events[$jq_index|tonumber])'\
                    ./saves/events.json)"\
                    > ./saves/events.json

                    declare -i number_of_events
                    read number_of_events < "./saves/number_of_events.txt"
                    number_of_events=$(( $number_of_events - 1 ))
                    echo $number_of_events > "./saves/number_of_events.txt"

                    source monthly/event_task_saving.sh 
                    save_event_json copy_start_date[@] copy_end_date[@] "$new_name" "${view_event_colour[index]}"
                    sleep 1
                    break
                else
                    echo "Can't change name!"
                    sleep 1
                fi
            ;;
            '4')
                if [[ ! -z ${view_event_name[index]} ]]; then
                    new_start_date=()
                    copy_end_date=(${view_event_end_day[index]} ${view_event_end_month[index]} ${view_event_end_year[index]})

                    declare -i year=$(date +%Y)
                    declare -i date=$((10#$(date +%d)))
                    declare -i month=$(date +%m)

                    echo
                    read -p "Starts this year? (y/n): " same_year
                    declare -i start_year
                    case $same_year in
                        n|N|no|No|NO|nah)echo; read -p "Start year (XXXX): " start_year;;
                        y|Y|yes|Yes|YES|yea)start_year=$year;;
                        *)echo -e "\e[31mInvalid answer!\e[0m"; sleep 1;break;;
                    esac
                    if [[ ${view_event_end_year[index]} -gt $start_year ]]; then echo -e "\e[31mCan't end before it starts!\e[0m"; sleep 1;break; fi
                    if [[ $start_year -gt 9999 ]]; then echo -e "\e[31mYour not immortal!\e[0m"; sleep 1;break; fi
                    if [[ $start_year -le 0 ]]; then echo -e "\e[31mThe earth wasn't made yet!\e[0m"; sleep 1;break; fi
                    
                    echo
                    declare -i start_month
                    read -p "Start month (1-12): " start_month
                    if [[ ${view_event_start_year[index]} -eq $start_year ]]; then
                        if [[ ${view_event_start_month[index]} -gt $start_month ]]; then echo -e "\e[31mCan't end before it starts!\e[0m"; sleep 1;break; fi
                    fi
                    if [[ $start_month -gt 12 || $start_month -le 0 ]]; then echo -e '\e[31mInvalid month!\e[0m'; sleep 1;break; fi
                    days_in_chosen_month=$(cal $start_month $start_year |grep -E -v [a-z] |wc -w)

                    echo
                    declare -i start_day
                    read -p "Day (1-~31): " start_day
                    if [[ ${view_event_start_month[index]} -eq $start_month ]]; then
                        if [[ ${view_event_start_day[index]} -gt $start_day ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; sleep 1;break; fi
                    fi
                    if [[ $start_day -gt $days_in_chosen_month || $start_day -le 0 ]]; then echo -e '\e[31mInvalid day!\e[0m'; sleep 1;break; fi

                    echo "$(jq --arg jq_index "$index" \
                    'del(.events[$jq_index|tonumber])'\
                    ./saves/events.json)"\
                    > ./saves/events.json

                    declare -i number_of_events
                    read number_of_events < "./saves/number_of_events.txt"
                    number_of_events=$(( $number_of_events - 1 ))
                    echo $number_of_events > "./saves/number_of_events.txt"

                    new_start_date=($start_day $start_month $start_year)

                    source monthly/event_task_saving.sh 
                    save_event_json new_start_date[@] copy_end_date[@] "${view_event_name[index]}" "${view_event_colour[index]}"
                    sleep 1
                    break
                else
                    echo "Can't change name!"
                    sleep 1
                fi
            ;;
            '5')
                if [[ ! -z ${view_event_name[index]} ]]; then
                    copy_start_date=(${view_event_start_day[index]} ${view_event_start_month[index]} ${view_event_start_year[index]})
                    new_end_date=()

                    declare -i year=$(date +%Y)
                    declare -i date=$((10#$(date +%d)))
                    declare -i month=$(date +%m)

                    echo
                    read -p "Ends this year? (y/n): " same_year
                    declare -i last_year
                    case $same_year in
                        n|N|no|No|NO|nah)echo; read -p "End year (XXXX): " last_year;;
                        y|Y|yes|Yes|YES|yea)last_year=$year;;
                        *)echo -e "\e[31mInvalid answer!\e[0m"; sleep 1;break;;
                    esac
                    if [[ ${view_event_start_year[index]} -gt $last_year ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; sleep 1;break; fi
                    if [[ $last_year -gt 9999 ]]; then echo -e "\e[31mYour not immortal!\e[0m"; sleep 1;break; fi
                    if [[ $last_year -le 0 ]]; then echo -e "\e[31mThe earth wasn't made yet!\e[0m"; sleep 1;break; fi
                    
                    echo
                    declare -i last_month
                    read -p "End month (1-12): " last_month
                    if [[ ${view_event_start_year[index]} -eq $last_year ]]; then
                        if [[ ${view_event_start_month[index]} -gt $last_month ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; sleep 1;break; fi
                    fi
                    if [[ $last_month -gt 12 || $last_month -le 0 ]]; then echo -e '\e[31mInvalid month!\e[0m'; sleep 1;break; fi
                    days_in_chosen_month=$(cal $last_month $last_year |grep -E -v [a-z] |wc -w)

                    echo
                    declare -i last_day
                    read -p "Day (1-~31): " last_day
                    if [[ ${view_event_start_month[index]} -eq $last_month ]]; then
                        if [[ ${view_event_start_day[index]} -gt $last_day ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; sleep 1;break; fi
                    fi
                    if [[ $last_day -gt $days_in_chosen_month || $last_day -le 0 ]]; then echo -e '\e[31mInvalid day!\e[0m'; sleep 1;break; fi

                    echo "$(jq --arg jq_index "$index" \
                    'del(.events[$jq_index|tonumber])'\
                    ./saves/events.json)"\
                    > ./saves/events.json

                    declare -i number_of_events
                    read number_of_events < "./saves/number_of_events.txt"
                    number_of_events=$(( $number_of_events - 1 ))
                    echo $number_of_events > "./saves/number_of_events.txt"

                    new_end_date=($last_day $last_month $last_year)

                    source monthly/event_task_saving.sh  
                    save_event_json copy_start_date[@] new_end_date[@] "${view_event_name[index]}" "${view_event_colour[index]}"
                    sleep 1
                    break
                else
                    echo "Can't date!"
                    sleep 1
                fi
            ;;
            '6')
                if [[ ! -z ${view_event_name[index]} ]]; then
                    copy_start_date=(${view_event_start_day[index]} ${view_event_start_month[index]} ${view_event_start_year[index]})
                    copy_end_date=(${view_event_end_day[index]} ${view_event_end_month[index]} ${view_event_end_year[index]})

                    colour_options='View colour 
                    (
                    - Red
                    - Green
                    - Blue
                    - Cyan
                    - Magenta 
                    ): '


                    echo
                    read -p "$colour_options" event_colour

                    proper_colour_name=''
                    case $event_colour in
                        Red|red|r)proper_colour_name='Red';;
                        Green|green|g)proper_colour_name='Green';;
                        Blue|blue|b)proper_colour_name='Blue';;
                        Cyan|cyan|c)proper_colour_name='Cyan';;
                        Magenta|magenta|m)proper_colour_name='Magenta';;
                        *)echo -e "\e[31mColor not in list!\e[0m"; break;;
                    esac

                    echo "$(jq --arg jq_index "$index" \
                    'del(.events[$jq_index|tonumber])'\
                    ./saves/events.json)"\
                    > ./saves/events.json

                    declare -i number_of_events
                    read number_of_events < "./saves/number_of_events.txt"
                    number_of_events=$(( $number_of_events - 1 ))
                    echo $number_of_events > "./saves/number_of_events.txt"

                    source monthly/event_task_saving.sh 
                    save_event_json copy_start_date[@] copy_end_date[@] "${view_event_name[index]}" "$proper_colour_name"
                    sleep 1
                    break
                else
                    echo "Can't change colour!"
                    sleep 1
                fi
            ;;
            '7')
                if [[ ! -z ${view_event_name[index]} ]]; then
                    echo
                    read -p "Are you sure? (y/n) " confirm

                    case $confirm in
                        y)
                            echo "$(jq --arg jq_index "$index" \
                            'del(.events[$jq_index|tonumber])'\
                            ./saves/events.json)"\
                            > ./saves/events.json
                            
                            declare -i number_of_events

                            read number_of_events < "./saves/number_of_events.txt"
                            number_of_events=$(( $number_of_events - 1 ))
                            echo $number_of_events > "./saves/number_of_events.txt"
                            
                            echo "Event deleted!"
                            sleep 1
                            break
                        ;;
                        n)
                            echo "Event NOT deleted!"
                            sleep 1 
                        ;;
                    esac
                else
                    echo "Can't delete!"
                    sleep 1
                fi
            ;;
            '8')
                break
            ;;
        esac

    done
}

function editing_tasks {
    source monthly/event_task_saving.sh 

    declare -i index=0
    while true; do
        clear

        if [[ ${#view_task_name[@]} -eq 0 ]]; then echo No tasks! ; sleep 1; break; fi

        echo 
        echo 
        echo Name: ${view_task_name[index]}
        echo
        echo "-------------------------"
        echo
        echo Start Date: ${months_of_year[${view_task_start_month[index]}]} ${view_task_start_day[index]}, ${view_task_start_year[index]}
        echo
        echo End Date: ${months_of_year[${view_task_end_month[index]}]} ${view_task_end_day[index]}, ${view_task_end_year[index]}
        echo
        echo "-------------------------"
        echo
        echo Colour: ${view_task_colour[index]}

        echo
        echo "$edit_options_task"
        read -n 1 -p "What to do! " option_task

        case $option_task in
            '1')
                index=$(( $index - 1 ))
                if [[ $index -lt 0 ]]; then index=$(( $amount_of_tasks - 1 )); fi
            ;;
            '2')
                index+=1
                if [[ $index -ge $amount_of_tasks ]]; then index=0; fi
            ;;
            '3')
                if [[ ! -z ${view_task_name[index]} ]]; then
                    copy_start_date=(${view_task_start_day[index]} ${view_task_start_month[index]} ${view_task_start_year[index]})
                    copy_end_date=(${view_task_end_day[index]} ${view_task_end_month[index]} ${view_task_end_year[index]})
                    
                    echo
                    read -p "New name: " new_name
                    if [[ -z $new_name ]]; then
                        echo "Can't rename!"
                        sleep 1
                        break
                    fi

                    echo "$(jq --arg jq_index "$index" \
                    'del(.tasks[$jq_index|tonumber])'\
                    ./saves/tasks.json)"\
                    > ./saves/tasks.json

                    declare -i number_of_tasks
                    read number_of_tasks < "./saves/number_of_tasks.txt"
                    number_of_tasks=$(( $number_of_tasks - 1 ))
                    echo $number_of_tasks > "./saves/number_of_tasks.txt"

                    source ./task_task_saving.sh 
                    save_task_json copy_start_date[@] copy_end_date[@] "$new_name" "${view_task_colour[index]}"
                    sleep 1
                    break
                else
                    echo "Can't change date!"
                    sleep 1
                fi
            ;;
            '4')
                if [[ ! -z ${view_task_name[index]} ]]; then
                    new_start_date=()
                    copy_end_date=(${view_task_end_day[index]} ${view_task_end_month[index]} ${view_task_end_year[index]})

                    declare -i year=$(date +%Y)
                    declare -i date=$((10#$(date +%d)))
                    declare -i month=$(date +%m)

                    echo
                    read -p "Ends this year? (y/n): " same_year
                    declare -i start_year
                    case $same_year in
                        n|N|no|No|NO|nah)echo; read -p "Start year (XXXX): " start_year;;
                        y|Y|yes|Yes|YES|yea)start_year=$year;;
                        *)echo -e "\e[31mInvalid answer!\e[0m"; sleep 1;break;;
                    esac
                    if [[ ${view_task_end_year[index]} -gt $start_year ]]; then echo -e "\e[31mCan't end before it starts!\e[0m"; sleep 1;break; fi
                    if [[ $start_year -gt 9999 ]]; then echo -e "\e[31mYour not immortal!\e[0m"; sleep 1;break; fi
                    if [[ $start_year -le 0 ]]; then echo -e "\e[31mThe earth wasn't made yet!\e[0m"; sleep 1;break; fi
                    
                    echo
                    declare -i start_month
                    read -p "Start month (1-12): " start_month
                    if [[ ${view_task_start_year[index]} -eq $start_year ]]; then
                        if [[ ${view_task_start_month[index]} -gt $start_month ]]; then echo -e "\e[31mCan't end before it starts!\e[0m"; sleep 1;break; fi
                    fi
                    if [[ $start_month -gt 12 || $start_month -le 0 ]]; then echo -e '\e[31mInvalid month!\e[0m'; sleep 1;break; fi
                    days_in_chosen_month=$(cal $start_month $start_year |grep -E -v [a-z] |wc -w)

                    echo
                    declare -i start_day
                    read -p "Day (1-~31): " start_day
                    if [[ ${view_task_start_month[index]} -eq $start_month ]]; then
                        if [[ ${view_task_start_day[index]} -gt $start_day ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; sleep 1;break; fi
                    fi
                    if [[ $start_day -gt $days_in_chosen_month || $start_day -le 0 ]]; then echo -e '\e[31mInvalid day!\e[0m'; sleep 1;break; fi

                    echo "$(jq --arg jq_index "$index" \
                    'del(.tasks[$jq_index|tonumber])'\
                    ./saves/tasks.json)"\
                    > ./saves/tasks.json

                    declare -i number_of_tasks
                    read number_of_tasks < "./saves/number_of_tasks.txt"
                    number_of_tasks=$(( $number_of_tasks - 1 ))
                    echo $number_of_tasks > "./saves/number_of_tasks.txt"

                    new_start_date=($start_day $start_month $start_year)

                    source monthly/event_task_saving.sh  
                    save_task_json new_start_date[@] copy_end_date[@] "${view_task_name[index]}" "${view_task_colour[index]}"
                    sleep 1
                    break
                else
                    echo "Can't date!"
                    sleep 1
                fi
            ;;
            '5')
                if [[ ! -z ${view_task_name[index]} ]]; then
                    copy_start_date=(${view_task_start_day[index]} ${view_task_start_month[index]} ${view_task_start_year[index]})
                    new_end_date=()

                    declare -i year=$(date +%Y)
                    declare -i date=$((10#$(date +%d)))
                    declare -i month=$(date +%m)

                    echo
                    read -p "Ends this year? (y/n): " same_year
                    declare -i last_year
                    case $same_year in
                        n|N|no|No|NO|nah)echo; read -p "End year (XXXX): " last_year;;
                        y|Y|yes|Yes|YES|yea)last_year=$year;;
                        *)echo -e "\e[31mInvalid answer!\e[0m"; sleep 1;break;;
                    esac
                    if [[ ${view_task_start_year[index]} -gt $last_year ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; sleep 1;break; fi
                    if [[ $last_year -gt 9999 ]]; then echo -e "\e[31mYour not immortal!\e[0m"; sleep 1;break; fi
                    if [[ $last_year -le 0 ]]; then echo -e "\e[31mThe earth wasn't made yet!\e[0m"; sleep 1;break; fi
                    
                    echo
                    declare -i last_month
                    read -p "End month (1-12): " last_month
                    if [[ ${view_task_start_year[index]} -eq $last_year ]]; then
                        if [[ ${view_task_start_month[index]} -gt $last_month ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; sleep 1;break; fi
                    fi
                    if [[ $last_month -gt 12 || $last_month -le 0 ]]; then echo -e '\e[31mInvalid month!\e[0m'; sleep 1;break; fi
                    days_in_chosen_month=$(cal $last_month $last_year |grep -E -v [a-z] |wc -w)

                    echo
                    declare -i last_day
                    read -p "Day (1-~31): " last_day
                    if [[ ${view_task_start_month[index]} -eq $last_month ]]; then
                        if [[ ${view_task_start_day[index]} -gt $last_day ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; sleep 1;break; fi
                    fi
                    if [[ $last_day -gt $days_in_chosen_month || $last_day -le 0 ]]; then echo -e '\e[31mInvalid day!\e[0m'; sleep 1;break; fi

                    echo "$(jq --arg jq_index "$index" \
                    'del(.tasks[$jq_index|tonumber])'\
                    ./saves/tasks.json)"\
                    > ./saves/tasks.json

                    declare -i number_of_tasks
                    read number_of_tasks < "./saves/number_of_tasks.txt"
                    number_of_tasks=$(( $number_of_tasks - 1 ))
                    echo $number_of_tasks > "./saves/number_of_tasks.txt"

                    new_end_date=($last_day $last_month $last_year)

                    source monthly/event_task_saving.sh  
                    save_task_json copy_start_date[@] new_end_date[@] "${view_task_name[index]}" "${view_task_colour[index]}"
                    sleep 1
                    break
                else
                    echo "Can't date!"
                    sleep 1
                fi
            ;;
            '6')
                if [[ ! -z ${view_task_name[index]} ]]; then
                    copy_start_date=(${view_task_start_day[index]} ${view_task_start_month[index]} ${view_task_start_year[index]})
                    copy_end_date=(${view_task_end_day[index]} ${view_task_end_month[index]} ${view_task_end_year[index]})

                    colour_options='View colour 
                    (
                    - Red
                    - Green
                    - Blue
                    - Cyan
                    - Magenta 
                    ): '


                    echo
                    read -p "$colour_options" task_colour

                    proper_colour_name=''
                    case $task_colour in
                        Red|red|r)proper_colour_name='Red';;
                        Green|green|g)proper_colour_name='Green';;
                        Blue|blue|b)proper_colour_name='Blue';;
                        Cyan|cyan|c)proper_colour_name='Cyan';;
                        Magenta|magenta|m)proper_colour_name='Magenta';;
                        *)echo -e "\e[31mColor not in list!\e[0m"; break;;
                    esac

                    echo "$(jq --arg jq_index "$index" \
                    'del(.tasks[$jq_index|tonumber])'\
                    ./saves/tasks.json)"\
                    > ./saves/tasks.json

                    declare -i number_of_tasks
                    read number_of_tasks < "./saves/number_of_tasks.txt"
                    number_of_tasks=$(( $number_of_tasks - 1 ))
                    echo $number_of_tasks > "./saves/number_of_tasks.txt"

                    source monthly/event_task_saving.sh 
                    save_task_json copy_start_date[@] copy_end_date[@] "${view_task_name[index]}" "$proper_colour_name"
                    sleep 1
                    break
                else
                    echo "Can't change colour!"
                    sleep 1
                fi
            ;;
            '7')
                if [[ ! -z ${view_task_name[index]} ]]; then
                    echo
                    read -p "Are you sure? (y/n) " confirm

                    case $confirm in
                        y)
                            echo "$(jq --arg jq_index "$index" \
                            'del(.tasks[$jq_index|tonumber])'\
                            ./saves/tasks.json)"\
                            > ./saves/tasks.json
                            
                            declare -i number_of_tasks

                            read number_of_tasks < "./saves/number_of_tasks.txt"
                            number_of_tasks=$(( $number_of_tasks - 1 ))
                            echo $number_of_tasks > "./saves/number_of_tasks.txt"
                            
                            echo "Task deleted!"
                            sleep 1
                            break
                        ;;
                        n)
                            echo "Task NOT deleted!"
                            sleep 1 
                        ;;
                    esac
                else
                    echo "Can't delete!"
                    sleep 1
                fi
            ;;
            '8')
                break
            ;;
        esac

    done
}

case $option in
    1)editing_events;;
    2)editing_tasks;;
    3):;;
esac 