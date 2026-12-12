#!/bin/bash


todo_for_today=("go on walk" "hang out with frank" "eat hotdog")
todo_done=(- - -)

print_out_to_do_list () {

    echo
    declare -i item_index=0

    for item in "${todo_for_today[@]}"; do
        echo -e "$item_index| $item [${todo_done[item_index]}]"
        echo
        item_index+=1
    done

    if [[ "${#todo_for_today[@]}" -eq 0 ]]; then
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

            todo_for_today+=("$add_todo")
            todo_done+=(-)

            echo Added!
            sleep 0.5
        ;;

        2)
            echo
            read -p "Index: " remove_todo

            if [[ $remove_todo -gt $(( ${#todo_for_today[@]} - 1 )) ]]; then
                echo "No item with that index!"
                sleep 1
                continue
            fi

            for index in "${!todo_for_today[@]}"; do 
                if [[ $index -eq $remove_todo ]]; then unset "todo_for_today[index]"; fi
            done

            for i in "${!todo_for_today[@]}"; do temp+=( "${todo_for_today[i]}" ); done
            todo_for_today=("${temp[@]}")
            unset temp



            for index in "${!todo_done[@]}"; do 
                if [[ $index -eq $remove_todo ]]; then unset "todo_done[index]"; fi
            done

            for i in "${!todo_done[@]}"; do temp+=( "${todo_done[i]}" ); done
            todo_done=("${temp[@]}")
            unset temp

            echo
            echo Removed!
            sleep 0.5
        ;;

        3)
            echo
            read -p "Index: " update_todo

            if [[ $update_todo -gt $(( ${#todo_for_today[@]} - 1 )) ]]; then
                echo "No item with that index!"
                sleep 1
                continue
            fi

            todo_for_today[update_todo]="${todo_for_today[update_todo]}"
            todo_done[update_todo]="\e[32m✓\e[0m"
        ;;

        4)
            echo
            read -p "Index: " update_todo

            if [[ $update_todo -gt $(( ${#todo_for_today[@]} - 1 )) ]]; then
                echo "No item with that index!"
                sleep 1
                continue
            fi

            todo_for_today[update_todo]="${todo_for_today[update_todo]}"
            todo_done[update_todo]="\e[0m-\e[0m"
        ;;

        5)break;;
    esac 
done