#!/bin/bash

#Init-Variables------------------------------------------------
declare file_name_events="events"
declare file_name_tasks="tasks"

declare save_dir="./saves"

if [[ ! -d $save_dir ]]; then mkdir $save_dir; fi    

path_events_file="./saves/$file_name_events.json"
path_tasks_file="./saves/$file_name_tasks.json"

initilize_json_save () {
    if [[ ! -e $path_events_file ]]; then
        #EVENT-INIT
        touch $path_events_file        
        echo "{}" > $path_events_file

        echo $(jq '. += {"events": []}'\
        ./saves/events.json) > temp.txt

        cat "temp.txt" > ./saves/events.json
        rm temp.txt

        #EVENT-INIT
        touch $path_tasks_file        
        echo "{}" > $path_tasks_file

        echo $(jq '. += {"tasks": []}'\
        ./saves/tasks.json) > temp.txt

        cat "temp.txt" > ./saves/tasks.json
        rm temp.txt
    fi
}; export -f initilize_json_save


#Event-Saving------------------------------------------------
declare -x num_events_path="./saves/number_of_events.txt"
if [[ ! -e $num_events_path ]]; then
    touch $num_events_path
    echo 0 > $num_events_path
    declare -i number_of_events
    read number_of_events < $num_events_path
else
    declare -i number_of_events
    read number_of_events < $num_events_path
fi

save_event_json () {
    # [0] [1]   [2]
    # day month year
    declare -a starting_date=("${!1}")
    declare -a ending_date=("${!2}")

    declare -i start_day=${starting_date[0]}
    declare -i start_month=${starting_date[1]}
    declare -i start_year=${starting_date[2]}

    declare -i end_day=${ending_date[0]}
    declare -i end_month=${ending_date[1]}
    declare -i end_year=${ending_date[2]}

    declare name="$3"
    declare colour="$4"

    touch temp.txt

    echo "$(jq \
    --arg jq_name "$name" \
    --arg jq_start_day $start_day \
    --arg jq_start_month $start_month \
    --arg jq_start_year $start_year \
    --arg jq_end_day $end_day \
    --arg jq_end_month $end_month \
    --arg jq_end_year $end_year \
    --arg jq_colour $colour \
    '.events += [
        {
            "name": $jq_name,

            "startingDay": $jq_start_day|tonumber, 
            "startingMonth": $jq_start_month|tonumber, 
            "startingYear": $jq_start_year|tonumber,

            "endingDay": $jq_end_day|tonumber,
            "endingMonth": $jq_end_month|tonumber,
            "endingYear": $jq_start_year|tonumber ,

            "colour": $jq_colour   
        }
    ]' $path_events_file)" > temp.txt

    cat "temp.txt" > "$path_events_file"
    rm temp.txt

    number_of_events+=1
    echo $number_of_events > $num_events_path
    
}; export -f save_event_json


#Task-Saving------------------------------------------------
declare num_tasks_path="./saves/number_of_tasks.txt"
if [[ ! -e $num_tasks_path ]]; then
    touch $num_tasks_path
    echo 0 > $num_tasks_path
    declare -i number_of_tasks
    read number_of_tasks < $num_tasks_path
else
    declare -i number_of_tasks
    read number_of_tasks < $num_tasks_path
fi

declare -i number_of_tasks=0
save_task_json () {
    # [0] [1]   [2]
    # day month year
    declare -a starting_date=("${!1}")
    declare -a ending_date=("${!2}")

    declare -i start_day=${starting_date[0]}
    declare -i start_month=${starting_date[1]}
    declare -i start_year=${starting_date[2]}

    declare -i end_day=${ending_date[0]}
    declare -i end_month=${ending_date[1]}
    declare -i end_year=${ending_date[2]}

    declare name="$3"
    declare colour="$4"

    touch temp.txt

    echo "$(jq \
    --arg jq_name "$name" \
    --arg jq_start_day $start_day \
    --arg jq_start_month $start_month \
    --arg jq_start_year $start_year \
    --arg jq_end_day $end_day \
    --arg jq_end_month $end_month \
    --arg jq_end_year $end_year \
    --arg jq_colour $colour \
    '.tasks += [
        {
            "name": $jq_name,

            "startingDay": $jq_start_day|tonumber, 
            "startingMonth": $jq_start_month|tonumber, 
            "startingYear": $jq_start_year|tonumber,

            "endingDay": $jq_end_day|tonumber,
            "endingMonth": $jq_end_month|tonumber,
            "endingYear": $jq_start_year|tonumber ,

            "colour": $jq_colour   
        }
    ]' $path_tasks_file)" > temp.txt

    cat "temp.txt" > "$path_tasks_file"
    rm temp.txt

    number_of_tasks+=1
    echo $number_of_tasks > $num_tasks_path
    
       
}; export -f save_task_json

#Init-If-Doesn't-Exist------------------------------------------------
if [[ -z "$(ls -A saves)" ]]; then initilize_json_save; fi   
    
