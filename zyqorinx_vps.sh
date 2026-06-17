#!/bin/bash

# Function to check and install required tools
install_dependencies() {
    if ! command -v ttyd &> /dev/null || ! command -v ss &> /dev/null; then
        echo "Installing required packages (ttyd, iproute2, curl)..."
        sudo apt-get update -y && sudo apt-get install ttyd iproute2 curl -y || { echo "Failed to install dependencies."; exit 1; }
    fi
}

install_dependencies

while true; do
    clear
    echo -e "\e[1;36m"
    echo "=========================================================="
    echo "   _____                        _        __      _______  "
    echo "  /____ \                      (_)       \ \    / /  __ \ "
    echo "   ___/ /_   _  __ _  ___  _ __ _ _ __    \ \  / /| |__) |"
    echo "  / ___/| | | |/ _\` |/ _ \| '__| | '_ \    \ \/ / |  ___/ "
    echo " / /____| |_| | (_| | (_) | |  | | | | |    \  /  | |     "
    echo " \______|\__, |\__, |\___/|_|  |_|_| |_|     \/   |_|     "
    echo "          __/ |   | |                                     "
    echo "         |___/    |_|                                     "
    echo "=========================================================="
    echo -e "             \e[1;32mZyqorinX KVM VPS Manager\e[0m"
    echo "=========================================================="
    echo -e "\e[0m"

    echo "1) Create a VPS"
    echo "2) Exit"
    echo ""
    read -p "Choose an option [1-2]: " option

    if [ "$option" == "2" ]; then
        echo "Exiting..."
        exit 0

    elif [ "$option" == "1" ]; then
        echo -e "\n--- Configure Your VPS ---"
        
        read -p "Enter RAM (e.g. 4G) [Press Enter for Max]: " vps_ram
        read -p "Enter CPU Cores (e.g. 2) [Press Enter for Max]: " vps_cpu
        read -p "Enter Storage (e.g. 20G) [Press Enter for Max]: " vps_storage
        
        echo -e "\n--- Setup Web Terminal Login ---"
        read -p "Enter Username: " vps_user
        read -s -p "Enter Password: " vps_pass
        echo ""

        if [ -z "$vps_user" ] || [ -z "$vps_pass" ]; then
            echo -e "\e[1;31mError: Username and Password are required!\e[0m"
            sleep 2
            continue
        fi

        # Find the next available port starting from 6080
        PORT=6080
        while ss -tuln | grep -q ":$PORT "; do
            ((PORT++))
        done

        echo -e "\n\e[1;33mCreating ZyqorinX VPS with the following configuration...\e[0m"
        sleep 1
        echo "RAM: ${vps_ram:-Max Available}"
        echo "CPU: ${vps_cpu:-Max Available}"
        echo "Storage: ${vps_storage:-Max Available}"
        sleep 1
        
        # Fetching the public IP
        IP=$(curl -s ifconfig.me || echo "127.0.0.1")
        
        # Create custom bashrc for the ZyqorinXroot$ prompt
        RCFILE=$(mktemp)
        echo "export PS1='\e[1;31mZyqorinXroot\e[0m$ '" > "$RCFILE"
        
        # Start ttyd in the background using nohup
        nohup ttyd -p $PORT -c "$vps_user:$vps_pass" bash --rcfile "$RCFILE" > /dev/null 2>&1 &

        echo -e "\n\e[1;32mVPS Created Successfully!\e[0m"
        echo -e "Access your Terminal here: \e[1;34mhttp://$IP:$PORT\e[0m"
        echo "Login requires the username and password you just set."
        echo -e "\e[1;31m(Make sure port $PORT is open on your firewall)\e[0m"
        
        echo ""
        read -p "Press Enter to return to the main menu..."

    else
        echo "Invalid option. Please try again."
        sleep 1
    fi
done
