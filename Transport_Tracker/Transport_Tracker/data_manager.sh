#!/usr/bin/env bash
DATA_DIR="${TRANSPORT_DATA_DIR:-$SCRIPT_DIR/data}"
SERVICES="$DATA_DIR/services.csv"
DELAYS="$DATA_DIR/delays.csv"
init_data() {
    mkdir -p "$DATA_DIR" || return 1
    if [[ ! -f "$SERVICES" ]]; then
        cat <<'EOF' > "$SERVICES" || return 1
id,type,origin,destination,departure,arrival
B101,Bus,Kakinada,Rajahmundry,08:00,09:30
B102,Bus,Kakinada,Samalkot,09:15,10:00
T201,Train,Samalkot,Visakhapatnam,10:30,13:00
B103,Bus,Rajahmundry,Kakinada,17:00,18:30
T202,Train,Visakhapatnam,Samalkot,23:30,02:00
EOF
    fi
    [[ -f "$DELAYS" ]] || echo "service_date,id,delay_minutes,reason,recorded_at,type,origin,destination,departure,arrival" > "$DELAYS" || return 1
}

valid_text() {
    [[ -n "$1" && "$1" == *[![:space:]]* && "$1" != *[,$'\n'$'\r'$'\t']* ]]
}

valid_time() {
    [[ "$1" =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ ]]
}

service_exists() {
    cut -d',' -f1 "$SERVICES" | tail -n +2 | grep -Fxq "$1"
}

get_service() {
    awk -F, -v id="$1" 'NR > 1 && $1 == id {print; exit}' "$SERVICES"
}

print_services() {
    awk -F, 'BEGIN {printf "%-10s %-8s %-22s %-22s %-10s %-10s\n", "ID", "Type", "Origin", "Destination", "Departure", "Arrival"}
        {printf "%-10s %-8s %-22s %-22s %-10s %-10s\n", $1,$2,$3,$4,$5,$6; n++}
        END {if (!n) print "No matching services."}'
}

add_service() {
    local id kind origin destination departure arrival
    read -r -p "Unique service ID: " id || return 1
    if [[ ! "$id" =~ ^[[:alnum:]][[:alnum:]_-]*$ ]] || service_exists "$id"; then
        echo "Invalid or duplicate service ID."; return 1
    fi
    read -r -p "Type (Bus/Train/Metro): " kind || return 1
    [[ "$kind" =~ ^(Bus|Train|Metro)$ ]] || { echo "Choose Bus, Train or Metro."; return 1; }
    read -r -p "Origin: " origin || return 1
    read -r -p "Destination: " destination || return 1
    valid_text "$origin" && valid_text "$destination" || { echo "Invalid place name."; return 1; }
    read -r -p "Departure (HH:MM): " departure || return 1
    read -r -p "Arrival (HH:MM): " arrival || return 1
    valid_time "$departure" && valid_time "$arrival" || { echo "Invalid time."; return 1; }
    printf '%s,%s,%s,%s,%s,%s\n' "$id" "$kind" "$origin" "$destination" "$departure" "$arrival" >> "$SERVICES" || return 1
    echo "Service $id added."
}

update_service() {
    local id current kind origin destination departure arrival row tmp
    read -r -p "Service ID to update: " id || return 1
    current=$(get_service "$id")
    [[ -n "$current" ]] || { echo "Service not found."; return 1; }
    IFS=',' read -r _ old_kind old_origin old_dest old_dep old_arr <<< "$current"
    read -r -p "Type [$old_kind]: " kind || return 1; kind="${kind:-$old_kind}"
    [[ "$kind" =~ ^(Bus|Train|Metro)$ ]] || { echo "Choose Bus, Train or Metro."; return 1; }
    read -r -p "Origin [$old_origin]: " origin || return 1; origin="${origin:-$old_origin}"
    read -r -p "Destination [$old_dest]: " destination || return 1; destination="${destination:-$old_dest}"
    valid_text "$origin" && valid_text "$destination" || { echo "Invalid place name."; return 1; }
    read -r -p "Departure [$old_dep]: " departure || return 1; departure="${departure:-$old_dep}"
    read -r -p "Arrival [$old_arr]: " arrival || return 1; arrival="${arrival:-$old_arr}"
    valid_time "$departure" && valid_time "$arrival" || { echo "Invalid time."; return 1; }
    row=$(printf '%s,%s,%s,%s,%s,%s' "$id" "$kind" "$origin" "$destination" "$departure" "$arrival" | sed 's/[&/\]/\\&/g')
    tmp=$(mktemp "$DATA_DIR/services.XXXXXX") || return 1
    sed -E "s/^${id},.*/${row}/" "$SERVICES" > "$tmp" && mv "$tmp" "$SERVICES" && echo "Service $id updated." || { rm -f "$tmp"; return 1; }
}

remove_service() {
    local id answer tmp
    read -r -p "Service ID to remove: " id || return 1
    service_exists "$id" || { echo "Service not found."; return 1; }
    read -r -p "Remove $id? (y/N): " answer || return 1
    [[ "$answer" == [yY] ]] || { echo "Cancelled."; return 0; }
    tmp=$(mktemp "$DATA_DIR/services.XXXXXX") || return 1
    awk -F, -v id="$id" 'NR == 1 || $1 != id' "$SERVICES" > "$tmp" && mv "$tmp" "$SERVICES" && echo "Service removed." || { rm -f "$tmp"; return 1; }
}
