#!/bin/bash

file_name_events=events
file_name_tasks=tasks

function initilize_json_save {
    touch $file_name_events.json
    touch $file_name_tasks.json
    
    #if [[ file doesnt exist ]]
    echo "{" > $file_name_events.json
    echo -e "  \"events\": [" >> $file_name_events.json
    echo -e "  " >> $file_name_events.json
    echo -e "  ]" >> $file_name_events.json
    echo "}" >> $file_name_events.json


    echo "{" > $file_name_tasks.json
    echo -e "  \"tasks\": [" >> $file_name_tasks.json
    echo -e "  " >> $file_name_tasks.json
    echo -e "  ]" >> $file_name_tasks.json
    echo "}" >> $file_name_tasks.json
    
}; export -f initilize_json_save


#save value somewhere so that it doesn;t reset every load of the programm
declare -i number_of_events=0
function save_event_json {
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

    sed -i "2 r temp.txt" $file_name_events.json

    rm temp.txt

    number_of_events+=1
    
}; export -f save_event_json

#save value somewhere so that it doesn;t reset every load of the programm
declare -i number_of_tasks=0
function save_task_json {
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

    sed -i "2 r temp.txt" $file_name_tasks.json

    rm temp.txt

    number_of_tasks+=1    
}; export -f save_task_json

initilize_json_save

test_date_s=(1 1 2010)
test_date_e=(12 31 2010)
save_event_json test_date_s[@] test_date_e[@] "test" "blue"

save_event_json test_date_s[@] test_date_e[@] "test" "red"

save_event_json test_date_s[@] test_date_e[@] "test" "green"


save_task_json test_date_s[@] test_date_e[@] "test" "blue"

save_task_json test_date_s[@] test_date_e[@] "test" "red"

save_task_json test_date_s[@] test_date_e[@] "test" "green"