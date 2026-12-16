#!/bin/bash

path_time_marker_file="./saves/time_markers.json"
declare -x num_time_marker_path="./saves/number_of_markers.txt"

days_in_month=$(cal $month $year |grep -E -v [a-z] |wc -w)

initilize_json_save () {
    if [[ ! -e $path_time_marker_file ]]; then
        number_of_time_markers=0
        touch $path_time_marker_file        
        echo "{}" > $path_time_marker_file

        echo $(jq '. += {"time_markers": []}'\
        ./saves/time_markers.json) > temp.txt

        cat "temp.txt" > $path_time_marker_file
        rm temp.txt
    fi

    if [[ ! -e $path_time_marker_file ]]; then
        touch $num_time_marker_path
        echo 0 > $num_time_marker_path
        declare -i number_of_time_markers
        read number_of_time_markers < $num_time_marker_path
    fi
}; export -f initilize_json_save

if [[ -e $path_time_marker_file ]]; then
    declare -i number_of_time_markers
    read number_of_time_markers < $num_time_marker_path
fi

save_time_marker () {

    declare name=$1
    declare colour=$2

    declare -i start_hour_of_day=$3
    declare -i end_hour_of_day=$4

    declare -i date=$5

    touch temp.txt

    number_of_time_markers+=1
    
    echo "$(jq \
    --arg jq_name "$name" \
    --arg jq_colour "$colour" \
    --arg jq_start_hour "$start_hour_of_day" \
    --arg jq_end_hour "$end_hour_of_day" \
    --arg jq_date "$date" \
    '.time_markers += [{
        "name": $jq_name,
        "colour": $jq_colour,
        "startHour": $jq_start_hour|tonumber,
        "endHour": $jq_end_hour|tonumber,
        "date": $jq_date|tonumber
    }]'\
    $path_time_marker_file)" >> temp.txt

    cat "temp.txt" > "$path_time_marker_file"

    echo $number_of_time_markers > $num_time_marker_path
    rm temp.txt
}; export -f save_time_marker

clear_time_markers_for_month(){
    if [[ $date -eq $days_in_month ]]; then initilize_json_save; fi
}

#Init-If-Doesn't-Exist------------------------------------------------
initilize_json_save  

clear_time_markers_for_month

