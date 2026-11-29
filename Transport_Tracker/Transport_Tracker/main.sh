#!/bin/bash

cd "$(dirname "$0")" || exit

source data_manager.sh
source timetable.sh
source delay_tracker.sh
source reports.sh

init_data

while true
do
    echo
    echo "PUBLIC TRANSPORT TIMETABLE AND DELAY TRACKER"
    echo "1. View timetable"
    echo "2. Search timetable"
    echo "3. Add service"
    echo "4. Remove service"
    echo "5. Record or update today's delay"
    echo "6. View today's service status"
    echo "7. View delay history"
    echo "8. Generate summary report"
    echo "0. Exit"

    echo "Enter your choice:"
    read choice || break

    case "$choice" in
        1) view_timetable ;;
        2) search_timetable ;;
        3) add_service ;;
        4) remove_service ;;
        5) record_delay ;;
        6) view_status ;;
        7) view_history ;;
        8) generate_report ;;
        0)
            echo "Goodbye!"
            break
            ;;
        *)
            echo "Invalid choice"
            ;;
    esac
done
