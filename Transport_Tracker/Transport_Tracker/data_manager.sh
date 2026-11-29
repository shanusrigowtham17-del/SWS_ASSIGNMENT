#!/bin/bash

services="data/transport.csv"
delays="data/delays.csv"

init_data() {
    mkdir -p data reports

    if [ ! -f "$services" ]; then
        echo "id,type,origin,destination,departure,arrival" > "$services"
    fi

    if [ ! -f "$delays" ]; then
        echo "date,id,minutes,reason,origin,destination" > "$delays"
    fi
}

service_exists() {
    awk -F, -v id="$1" '
        NR > 1 && $1 == id {
            found = 1
        }

        END {
            exit !found
        }
    ' "$services"
}

add_service() {
    echo "Enter service ID:"
    read id || return

    if [[ ! "$id" =~ ^[a-zA-Z0-9_-]+$ ]] || service_exists "$id"; then
        echo "Invalid or duplicate ID"
        return
    fi

    echo "Enter type (Bus/Train/Metro):"
    read type || return

    if [[ "$type" != "Bus" && "$type" != "Train" && "$type" != "Metro" ]]; then
        echo "Enter Bus, Train or Metro"
        return
    fi

    echo "Enter origin:"
    read origin || return

    echo "Enter destination:"
    read destination || return

    if [[ -z "$origin" || -z "$destination" || "$origin" == , || "$destination" == , ]]; then
        echo "Enter place names without commas"
        return
    fi

    echo "Enter departure time (HH:MM):"
    read departure || return

    echo "Enter arrival time (HH:MM):"
    read arrival || return

    if [[ ! "$departure" =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ || ! "$arrival" =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ ]]; then
        echo "Enter valid times in HH:MM format"
        return
    fi

    echo "$id,$type,$origin,$destination,$departure,$arrival" >> "$services"
    echo "Service added"
}

remove_service() {
    echo "Enter service ID to remove:"
    read id || return

    if ! service_exists "$id"; then
        echo "Service not found"
        return
    fi

    echo "Remove $id? (y/n)"
    read answer || return

    if [[ "$answer" != "y" && "$answer" != "Y" ]]; then
        echo "Cancelled"
        return
    fi

    awk -F, -v id="$id" '
        NR == 1 || $1 != id
    ' "$services" > data/temp.csv

    mv data/temp.csv "$services"

    echo "Service removed"
}
