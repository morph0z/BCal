#!/bin/bash

source daily/todo_list_saving.sh

path_todo_file="./saves/todos.json"
declare -x num_todo_path="./saves/number_of_todos.txt"
if [[ -e $num_todo_path ]]; then
    declare -i number_of_todos
    read number_of_todos < $num_todo_path
fi

if [[ ! -e $path_todo_file ]]; then
    declare -ax todo_list=()
    declare -ax todo_done=()
else
    declare -ax todo_list=()
    declare -ax todo_done=()
    for ((i=0; i<$number_of_todos; i++)); do
        todo_list+=("$(jq '.todo['"$i"'].name' $path_todo_file)")
        todo_done+=("$(jq '.todo['"$i"'].status' $path_todo_file)")
    done
fi

print_out_to_do_list () {

    declare -i number_of_todos
    read number_of_todos < $num_todo_path

    declare -ax todo_list=()
    declare -ax todo_done=()

    for ((i=0; i<$number_of_todos; i++)); do
        todo_list+=("$(jq '.todo['"$i"'].name' $path_todo_file)")
        todo_done+=("$(jq '.todo['"$i"'].status' $path_todo_file)")
    done

    echo TODO:
    echo __________________________________
    echo

    declare -i item_index=0

    for item in "${todo_list[@]}"; do
        item_name=$(echo "$item" | tr -d '"')
        item_status=$(echo -e "${todo_done[item_index]}" | tr -d '"')
        echo -e "$item_index| $item_name [$item_status]"
        echo
        item_index+=1
    done

    if [[ "${#todo_list[@]}" -eq 0 ]]; then
        echo Nothing to-do!
    fi

    echo __________________________________

}


todo_options='
[1] Add to to-do list
[2] Remove from to-do list
[3] Set task as done
[4] Set task as not done
[5] Exit
'


while true; do
    clear

    print_out_to_do_list
    echo "$todo_options"
    read -n 1 -p "What to do! " option

    case $option in
        1)
            echo
            read -p "I got to: " add_todo

            save_todo_list "$add_todo" "-"
            
            echo Added!
            sleep 0.5
            continue
        ;;

        2)
            echo
            read -p "Index: " remove_todo

            if [[ $remove_todo -gt $(( $number_of_todos - 1 )) ]]; then
                echo "No item with that index!"
                sleep 1
                continue
            fi

            remove_item_from_todo_list $remove_todo todo_list[@]

            echo
            echo Removed!
            sleep 0.5
            continue
        ;;

        3)
            echo
            read -p "Index: " update_todo

            if [[ $update_todo -gt $(( $number_of_todos - 1 )) ]]; then
                echo "No item with that index!"
                sleep 1
                continue
            fi
            
            update_item_status_todo_list $update_todo "\e[32m✓\e[0m"
            continue
        ;;

        4)
            echo
            echo $number_of_todos

            read -p "Index: " update_todo

            if [[ $update_todo -gt $(( $number_of_todos - 1 )) ]]; then
                echo "No item with that index!"
                sleep 1
                continue
            fi

            update_item_status_todo_list $update_todo "-"
            continue
        ;;

    
        5)echo; echo SAVED!;  sleep 1; break ;;
    esac 

done