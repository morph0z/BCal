#!/bin/bash

#Init-Variables------------------------------------------------
declare file_name_events="events"
declare file_name_tasks="tasks"

declare save_dir="./saves"

if [[ ! -d $save_dir ]]; then mkdir $save_dir; fi    

path_events_file="$save_dir/$file_name_events.json"
path_tasks_file="$save_dir/$file_name_tasks.json"

initilize_json_save () {
    if [[ ! -e $path_events_file ]]; then
        touch $path_events_file
        touch $path_tasks_file

        
        echo "{" > $path_events_file
        echo -e "  \"events\": [" >> $path_events_file
        echo -e "  " >> $path_events_file
        echo -e "  ]" >> $path_events_file
        echo "}" >> $path_events_file


        echo "{" > $path_tasks_file
        echo -e "  \"tasks\": [" >> $path_tasks_file
        echo -e "  " >> $path_tasks_file
        echo -e "  ]" >> $path_tasks_file
        echo "}" >> $path_tasks_file
    fi
}; export -f initilize_json_save


#Event-Saving------------------------------------------------
declare num_events_path="$save_dir/number_of_events.txt"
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


    #GOATed website https://www.baeldung.com/linux/bash-variables-create-json-string
    # Conversion to JSON
    touch temp.txt
    
    local json_string="            {
                \"name\": \"%s\",
                
                \"starting-day\": %i,
                \"starting-month\": %i,
                \"starting-year\": %i,
                
                \"ending-day\": %i,
                \"ending-month\": %i,
                \"ending-year\": %i,

                \"colour\": \"%s\"
            }"

    if [[ $number_of_events -eq 0 ]]; then
        printf "$json_string" \
                "$name" \
                "$start_day" "$start_month" "$start_year"\
                "$end_day" "$end_month" "$end_year" \
                "$colour" >> temp.txt
    else
        printf "$json_string",\
                "$name" \
                "$start_day" "$start_month" "$start_year"\
                "$end_day" "$end_month" "$end_year" \
                "$colour" >> temp.txt
    fi

    sed -i "2 r temp.txt" $path_events_file

    rm temp.txt

    number_of_events+=1
    echo $number_of_events > $num_events_path
    
}; export -f save_event_json


#Task-Saving------------------------------------------------
declare num_tasks_path="$save_dir/number_of_tasks.txt"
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

    declare name=$3
    declare colour=$4


    #GOATed website https://www.baeldung.com/linux/bash-variables-create-json-string
    # Conversion to JSON
    touch temp.txt
    
    local json_string="            {
                \"name\": \"%s\",
                
                \"starting-day\": %i,
                \"starting-month\": %i,
                \"starting-year\": %i,
                
                \"ending-day\": %i,
                \"ending-month\": %i,
                \"ending-year\": %i,

                \"colour\": \"%s\"
            }"

    if [[ $number_of_tasks -eq 0 ]]; then
        printf "$json_string" \
                "$name" \
                "$start_day" "$start_month" "$start_year"\
                "$end_day" "$end_month" "$end_year" \
                "$colour" >> temp.txt
    else
        printf "$json_string",\
                "$name" \
                "$start_day" "$start_month" "$start_year"\
                "$end_day" "$end_month" "$end_year" \
                "$colour" >> temp.txt
    fi

    sed -i "2 r temp.txt" $path_tasks_file

    rm temp.txt

    number_of_tasks+=1 
    echo $number_of_tasks > $num_tasks_path
       
}; export -f save_task_json

#Init-If-Doesn't-Exist------------------------------------------------
if [[ -z "$(ls -A saves)" ]]; then initilize_json_save; fi   
    
