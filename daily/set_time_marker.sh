#!/bin/bash

days_of_the_week=('None' 'Mon' 'Tue' 'Wed' 'Thu' 'Fri' 'Sat' 'Sun')

clear
echo
print_header_date
echo
create_day_grid

days_in_month=$(cal $month $year |grep -E -v [a-z] |wc -w)

#Customs
while true; do
    echo
    read -p "Time marker name: " marker_name
    if [[ ! -z $marker_name ]]; then break
    else echo -e "\e[31mName required!\e[0m"; fi
done

colour_options='View colour 
(
- Red
- Green
- Blue
- Cyan
- Magenta 
): '

while true; do
    echo
    read -p "$colour_options" marker_colour

    proper_colour_name=''
    case $marker_colour in
        Red|red|r)proper_colour_name='Red';;
        Green|green|g)proper_colour_name='Green';;
        Blue|blue|b)proper_colour_name='Blue';;
        Cyan|cyan|c)proper_colour_name='Cyan';;
        Magenta|magenta|m)proper_colour_name='Magenta';;
        *)echo -e "\e[31mColor not in list!\e[0m"; continue;;
    esac
    if [[ ! -z $marker_colour ]]; then break; fi
done


#Start Hour
while true; do
    echo
    declare -i start_hour
    read -p "Start time (don't add am or pm yet): " start_hour
    
    if [[ $start_hour -gt 12 || $start_hour -lt 0 ]]; then echo -e "\e[31mInvalid hour!\e[0m"; continue; fi
    if [[ ! $start_hour =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
    if [[ ! -z $start_hour ]]; then break
    else echo -e "\e[31mStart time required!\e[0m"; fi
done

while true; do
    echo
    read -p "AM or PM: " start_hour_noon

    start_pm_or_am=''
    case $start_hour_noon in
        am|AM|Am|a)start_pm_or_am='AM';;
        pm|PM|Pm|p)start_pm_or_am='PM';;
        *)echo -e "\e[31mNot valid!\e[0m"; continue;;
    esac

    if [[ $start_pm_or_am == 'PM' && $start_hour -ne 12 ]]; then start_hour+=12; fi
    if [[ $start_pm_or_am == 'AM' && $start_hour -eq 12 ]]; then echo -e "\e[31mCan't start at the end of the day!\e[0m"; fi

    if [[ ! -z $start_pm_or_am ]]; then break
    else echo -e "\e[31mRequired!\e[0m"; fi
done


#End Hour
while true; do
    echo
    declare -i end_hour
    read -p "End time (don't add am or pm yet): " end_hour
    
    if [[ $end_hour -gt 12 || $end_hour -lt 0 ]]; then echo -e "\e[31mInvalid hour!\e[0m"; continue; fi
    if [[ ! $end_hour =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
    if [[ ! -z $end_hour ]]; then break
    else echo -e "\e[31mEnd time required!\e[0m"; fi
done

while true; do
    echo
    read -p "AM or PM: " end_hour_noon
    
    end_pm_or_am=''
    case $end_hour_noon in
        am|AM|Am|a)end_pm_or_am='AM';;
        pm|PM|Pm|p)end_pm_or_am='PM';;
        *)echo -e "\e[31mNot valid!\e[0m"; continue;;
    esac

    if [[ $end_pm_or_am == 'PM' && $end_hour -ne 12 ]]; then end_hour+=12; fi
    if [[ $end_pm_or_am == 'AM' && $end_hour -eq 12 ]]; then end_hour+=12; fi

    if [[ $start_hour -gt $end_hour ]]; then echo -e "\e[31mCan't end in the past!\e[0m"; continue; fi

    if [[ ! -z $end_pm_or_am ]]; then break
    else echo -e "\e[31mRequired!\e[0m"; fi
done


#Date
while true; do
    echo
    declare -i marker_date
    read -p "Date this happens (1-$days_in_month): " marker_date
    if [[ $marker_date -gt $days_in_month || $marker_date -le 0 ]]; then echo -e '\e[31mInvalid day!\e[0m'; continue; fi
    if [[ ! $marker_date =~ ^[0-9]+$ ]]; then echo -e "\e[31mNot a number!\e[0m"; continue; fi
    if [[ ! -z $marker_date ]]; then break; fi
done

source daily/time_marker_saving.sh 
save_time_marker "$marker_name" "$proper_colour_name" $start_hour $end_hour $marker_date