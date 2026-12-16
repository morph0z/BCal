#!/bin/bash

clear

declare -ix year=$(date +%Y)
declare -ix date=$((10#$(date +%d)))
declare -ix month=$(date +%m)
declare month_text=$(date +%B)
#Random flipping blog is goated https://sleeplessbeastie.eu/2013/03/24/how-to-get-number-of-days-in-a-month-using-shell-commands/
declare -ix days_in_month=$(cal $(date +"%m %Y") | awk 'NF {DAYS = $NF}; END {print DAYS}')
export day=$(date +%u)

declare -ix weeks_in_month=5
declare -ix days_in_week=7


colour_options='View colour 
(
- Red
- Green
- Blue
- Cyan
- Magenta 
): '

function setting_by_date {

    #Name----------
    while true; do
        echo
        read -p "Event name: " event_name
        if [[ ! -z $event_name ]]; then break
        else echo -e "\e[31mName required!\e[0m"; fi
    done
    
    #Color----------
    while true; do
        echo
        read -p "$colour_options" event_colour

        proper_colour_name=''
        case $event_colour in
            Red|red|r)proper_colour_name='Red';;
            Green|green|g)proper_colour_name='Green';;
            Blue|blue|b)proper_colour_name='Blue';;
            Cyan|cyan|c)proper_colour_name='Cyan';;
            Magenta|magenta|m)proper_colour_name='Magenta';;
            *)echo -e "\e[31mColor not in list!\e[0m"; continue;;
        esac
        if [[ ! -z $event_colour ]]; then break; fi
    done
    
    #Date-Year----------
    while true; do
        echo
        read -p "Is it happening this year? (y/n): " this_year
        declare -i first_year
        case $this_year in
            n|N|no|No|NO|nah)read -p "Starting year (XXXX): " first_year;;
            y|Y|yes|Yes|YES|yea)first_year=$year;;
            *)echo -e "\e[31mInvalid answer!\e[0m"; continue;;
        esac
        if [[ $first_year -gt 9999 ]]; then echo -e "\e[31mYou're not immortal!\e[0m"; continue; fi
        if [[ $first_year -le 0 ]]; then echo -e "\e[31mThe earth wasn't made yet!\e[0m"; continue; fi
        if [[ ! $first_year =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
        if [[ ! -z $first_year ]]; then break; fi
    done

    #Date-Month----------
    while true; do
        declare -i first_month
        read -p "Starting month (1-12): " first_month
        if [[ $first_month -gt 12 || $first_month -le 0 ]]; then echo -e '\e[31mInvalid month!\e[0m'; continue; fi
        days_in_chosen_month=$(cal $first_month $first_year |grep -E -v [a-z] |wc -w)
        if [[ ! $first_month =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
        if [[ ! -z $first_month ]]; then break; fi
    done

    #Date-Day----------
    while true; do
        declare -i first_day
        read -p "Day (1-$days_in_chosen_month): " first_day
        if [[ $first_day -gt $days_in_chosen_month || $first_day -le 0 ]]; then echo -e '\e[31mInvalid day!\e[0m'; continue; fi
        if [[ ! $first_day =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
        if [[ ! -z $first_day ]]; then break; fi
    done

    #Date-End-Year----------
    while true; do
        echo
        read -p "Ends this year? (y/n): " same_year
        declare -i last_year
        case $same_year in
            n|N|no|No|NO|nah)echo; read -p "End year (XXXX): " last_year;;
            y|Y|yes|Yes|YES|yea)last_year=$year;;
            *)echo -e "\e[31mInvalid answer!\e[0m"; continue;;
        esac
        if [[ $first_year -gt $last_year ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; continue; fi
        if [[ $last_year -gt 9999 ]]; then echo -e "\e[31mYour not immortal!\e[0m"; continue; fi
        if [[ $last_year -le 0 ]]; then echo -e "\e[31mThe earth wasn't made yet!\e[0m"; continue; fi
        if [[ ! $last_year =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
        if [[ ! -z $last_year ]]; then break; fi
    done

    #Date-End-Month----------
    while true; do
        declare -i last_month
        read -p "End month (1-12): " last_month
        if [[ $first_year -eq $last_year ]]; then
            if [[ $first_month -gt $last_month ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; continue; fi
        fi
        if [[ $last_month -gt 12 || $last_month -le 0 ]]; then echo -e '\e[31mInvalid month!\e[0m'; continue; fi
        days_in_chosen_month=$(cal $last_month $last_year |grep -E -v [a-z] |wc -w)
        if [[ ! $last_month =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
        if [[ ! -z $last_month ]]; then break; fi
    done

    #Date-End-Day----------
    while true; do
        declare -i last_day
        read -p "Day (1-$days_in_chosen_month): " last_day
        if [[ $first_month -eq $last_month ]]; then
            if [[ $first_day -gt $last_day ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; continue; fi
        fi
        if [[ $last_day -gt $days_in_chosen_month || $last_day -le 0 ]]; then echo -e '\e[31mInvalid day!\e[0m'; continue; fi
        if [[ ! $last_day =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
        if [[ ! -z $last_day ]]; then break; fi
    done

    start_date=($first_day $first_month $first_year)
    end_date=($last_day $last_month $last_year)

    source monthly/event_task_saving.sh 
    save_event_json start_date[@] end_date[@] "$event_name" "$proper_colour_name"
}

function setting_by_length {

    #Name----------
    while true; do
        echo
        read -p "Event name: " event_name
        if [[ ! -z $event_name ]]; then break
        else echo -e "\e[31mName required!\e[0m"; fi
    done
    
    #Color----------
    while true; do
        echo
        read -p "$colour_options" event_colour

        proper_colour_name=''
        case $event_colour in
            Red|red|r)proper_colour_name='Red';;
            Green|green|g)proper_colour_name='Green';;
            Blue|blue|b)proper_colour_name='Blue';;
            Cyan|cyan|c)proper_colour_name='Cyan';;
            Magenta|magenta|m)proper_colour_name='Magenta';;
            *)echo -e "\e[31mColor not in list!\e[0m"; continue;;
        esac
        if [[ ! -z $event_colour ]]; then break; fi
    done
    
    #Date-Year----------
    while true; do
        echo
        read -p "Is it happening this year? (y/n): " this_year
        declare -i first_year
        case $this_year in
            n|N|no|No|NO|nah)read -p "Starting year (XXXX): " first_year;;
            y|Y|yes|Yes|YES|yea)first_year=$year;;
            *)echo -e "\e[31mInvalid answer!\e[0m"; continue;;
        esac
        if [[ $first_year -gt 9999 ]]; then echo -e "\e[31mYou're not immortal!\e[0m"; continue; fi
        if [[ $first_year -le 0 ]]; then echo -e "\e[31mThe earth wasn't made yet!\e[0m"; continue; fi
        if [[ ! $first_year =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
        if [[ ! -z $first_year ]]; then break; fi
    done

    #Date-Month----------
    while true; do
        declare -i first_month
        read -p "Starting month (1-12): " first_month
        if [[ $first_month -gt 12 || $first_month -le 0 ]]; then echo -e '\e[31mInvalid month!\e[0m'; continue; fi
        days_in_chosen_month=$(cal $first_month $first_year |grep -E -v [a-z] |wc -w)
        if [[ ! $first_month =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
        if [[ ! -z $first_month ]]; then break; fi
    done

    #Date-Day----------
    while true; do
        declare -i first_day
        read -p "Day (1-~31): " first_day
        if [[ $first_day -gt $days_in_chosen_month || $first_day -le 0 ]]; then echo -e '\e[31mInvalid day!\e[0m'; continue; fi
        if [[ ! $first_day =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
        if [[ ! -z $first_day ]]; then break; fi
    done


    selectable_length_options="
    [1] Set by days
    [2] Set by months
    "
    echo "$selectable_length_options"

    while true; do
        read -n 1 -p "What unit to set by: " length_options

        case $length_options in
            '1')
                declare -i amount_of_days
                echo
                read -p "Amount of days: " amount_of_days

                declare -i ending_day=$(( $first_day + $amount_of_days ))
                declare -i ending_month=$first_month
                declare -i ending_year=$first_year

                while (($ending_day > $days_in_chosen_month)); do

                    ending_day=$(( $ending_day - $days_in_chosen_month ))
                    ending_month+=1
                    if (($ending_month > 12)); then
                        ending_month=1
                        ending_year+=1
                    fi
                done

                start_date=($first_day $first_month $first_year)
                end_date=($ending_day $ending_month $ending_year)

                source monthly/event_task_saving.sh 
                save_event_json start_date[@] end_date[@] "$event_name" "$proper_colour_name"
                break
            ;;
            '2')
                declare -i amount_of_months
                declare -i amount_of_added_days
                echo
                read -p "Amount of months: " amount_of_months
                read -p "Amount of added days: " amount_of_added_days

                declare -i ending_day=$(( $first_day + $amount_of_added_days ))
                declare -i ending_month=$(( $first_month + $amount_of_months ))
                declare -i ending_year=$first_year

                while (($ending_month > 12)); do
                    ending_month=$(( $ending_month - 12 ))
                    ending_year+=1
                done

                while (($ending_day > $days_in_chosen_month)); do
                    ending_day=$(( $ending_day - $days_in_chosen_month ))
                    ending_month+=1
                    if [[ $ending_month -gt 12 ]]; then
                        ending_month=0
                        ending_year+=1
                    fi
                done

                start_date=($first_day $first_month $first_year)
                end_date=($ending_day $ending_month $ending_year)

                source monthly/event_task_saving.sh 
                save_event_json start_date[@] end_date[@] "$event_name" "$proper_colour_name"
                break
            ;;
            *)
                echo
                echo -e "\e[31mNot a valid option!\e[0m"
            ;;
        esac
    done
}


#save cur day with month and year
declare cur_day=($(date +%d) $(date +%m) $(date +%Y))

selectable_options="
[1] Set by date
[2] Set by length
[3] Exit
"
while true; do
    clear
    print_header_date
    echo
    create_month_grid

    echo "Set Event"
    echo "$selectable_options"

    read -n 1 -p "How to set! " option

    case $option in
        '1')setting_by_date;;
        '2')setting_by_length;;
        '3') break; ./bcal.sh;;
    esac
done