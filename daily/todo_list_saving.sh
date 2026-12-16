#!/bin/bash

path_todo_file="./saves/todos.json"

initilize_json_save () {
    if [[ ! -e $path_todo_file ]]; then
        number_of_todos=0
        touch $path_todo_file        
        echo "{}" > $path_todo_file

        echo $(jq '. += {"todo": []}'\
        ./saves/todos.json) > temp.txt

        cat "temp.txt" > $path_todo_file
        rm temp.txt
    fi
}; export -f initilize_json_save


declare -x num_todo_path="./saves/number_of_todos.txt"
if [[ ! -e $num_todo_path ]]; then
    touch $num_todo_path
    echo 0 > $num_todo_path
    declare -i number_of_todos
    read number_of_todos < $num_todo_path
else
    declare -i number_of_todos
    read number_of_todos < $num_todo_path
fi
save_todo_list () {

    declare -a todo=$1
    declare -a done=$2

    touch temp.txt

    number_of_todos+=1

    name=$todo
    status=$done

    echo "$(jq \
    --arg jq_name "$name" \
    --arg jq_status "$status" \
    '.todo += [{"name": $jq_name,"status": $jq_status}]'\
    $path_todo_file)" >> temp.txt

    cat "temp.txt" > "$path_todo_file"

    echo $number_of_todos > $num_todo_path
    rm temp.txt
}; export -f save_todo_list

remove_item_from_todo_list () {

    declare todo_to_remove=$1
    declare -a todo_array=("${!2}")

    number_of_todos=$(( $number_of_todos - 1 ))

    echo "$(jq --arg jq_index "$todo_to_remove" \
    'del(.todo[$jq_index|tonumber])'\
    $path_todo_file)" > "$path_todo_file"

    echo $number_of_todos > $num_todo_path

}; export -f remove_item_from_todo_list

update_item_status_todo_list () {

    declare -i index_to_update=$1
    declare new_status=$2

    copy_name="$(jq --arg jq_index "$index_to_update"\
    '.todo[$jq_index|tonumber].name' $path_todo_file)"

    copy_name=$(echo "$copy_name" | tr -d '"')

    number_of_todos=$(( $number_of_todos - 1 ))

    echo "$(jq --arg jq_index "$index_to_update" \
    'del(.todo[$jq_index|tonumber])'\
    $path_todo_file)" > "$path_todo_file"

    echo $number_of_todos > $num_todo_path
    save_todo_list "$copy_name" $new_status

}; export -f update_item_status_todo_list

initilize_json_save