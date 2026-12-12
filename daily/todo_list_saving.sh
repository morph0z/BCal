#!/bin/bash

declare file_name="todo_list"
declare save_dir="./saves"

if [[ ! -d $save_dir ]]; then mkdir $save_dir; fi    

path_file="./saves/$file_name_todo.json"

initilize_json_save () {
    if [[ ! -e $path_file ]]; then
        #EVENT-INIT
        touch $path_file        
        echo "{}" > $path_file

        echo $(jq '. += {"todo": []}'\
        ./saves/todo_list.json) > temp.txt

        cat "temp.txt" > $path_file
        rm temp.txt
    fi
}; export -f initilize_json_save

save_todo_list () {

    list=("${!1}")

    touch temp.txt

    for index in "${!list[@]}"; do
        
        echo "$(jq \
        --arg jq_name "$item" \
        --arg jq_status "$status" \
        '.toDo += [
            {
                "name": $jq_name,
                "status": $jq_status
            }
        ]' $path_file)" > temp.txt

        cat "temp.txt" > "$path_file"
    done

    rm temp.txt
}
