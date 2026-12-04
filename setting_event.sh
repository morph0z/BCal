#!/bin/bash

clear

print_header_date

echo
echo -e "$cal_grid"

export events=()

function setting_by_date{
    read -p "First day (1-~31):" first_day
    read -p "First month (1-12):" first_month
    read -p "Last day (1-~31):" last_day
    read -p "Last month (1-12):" last_month

    events+=($event_name ($first_day $first_month $last_day $last_month))
}

function setting_by_length{
    read -p "Start day (1-~31):" start_day
    read -p "Start month (1-12):" start_month

    selectable_length_options="
    [1] Set by days
    [2] Set by months
    "

    case $selectable_length_options in
        1)
            read -p "Amount of days:" amount_of_days
        ;;
        2)
            read -p "Amount of months:" amount_of_months
            read -p "Amount of added days:" amount_of_added_days
        ;;
    esac
}

read -p "Event name: " event_name
read -p "Event color: " event_color



selectable_options="
[1] Set by date
[2] Set by length
"
echo "$selectable_options"

read -n 1 -p "How to set! " option

case $option in
    '1')setting_by_date;;
    '2')setting_by_length;;
esac