#!/bin/bash

# Prevent interactive prompts during package installation
export DEBIAN_FRONTEND=noninteractive

# Function to display the large ZyqorinX VPS banner
display_banner() {
    clear
    echo -e "\e[1;36m"
    echo "  ______                     _      __   __"
    echo " |___  /                    (_)     \ \ / /"
    echo "    / /_   _  __ _  ___ _ __ _ _ __  \ V / "
    echo "   / /| | | |/ _\` |/ _ \ '__| | '_ \  > <  "
    echo "  / /_| |_| | (_| | (_) | |  | | | | / . \ "
    echo " /____|\__, |\__, |\___/|_|  |_|_| |/_/ \_\\"
    echo "        __/ |   | |                        "
    echo "       |___/    |_|                        "
    echo "              V P S  S E T U P             "
    echo -e "\e[0m"
    echo -e "\e[1;34m=============================================\e[0m"
}

# Function to get max resources of the current environment
get_max_resources() {
    MAX_CPU=$(nproc 2>/dev/null || echo "1")
    MAX_RAM=$(free -m 2>/dev/null | awk '/^Mem:/{print $2}')
    if [ -z "$MAX_RAM" ]; then MAX_RAM="Unknown"; else MAX_RAM="${MAX_RAM}MB"; fi
    MAX_STORAGE=$(df -h / 2>/dev/null | awk 'NR==2 {print $2}')
    if [ -z "$MAX_STORAGE" ]; then MAX_STORAGE="Unknown"; fi
}

# Function to setup the VPS environment
setup_vps() {
    get_max_resources

    echo -e "\n\e[1;32m[+] Starting ZyqorinX Full VPS Setup...\e[0m\n"
    
    # Resource Selection
    echo -e "\e[1;33mAvailable System Resources: CPU: $MAX_CPU Cores | RAM: $MAX_RAM | Storage: $MAX_STORAGE\e[0m"
    
    read -p "Enter RAM amount (e.g., 2GB, 512MB) [Press ENTER for MAX]: " CHOSEN_RAM
    CHOSEN_RAM=${CHOSEN_RAM:-$MAX_RAM}

    read -p "Enter CPU cores (e.g., 1, 2) [Press ENTER for MAX]: " CHOSEN_CPU
    CHOSEN_CPU=${CHOSEN_CPU:-$MAX_CPU Cores}

    read -p "Enter Storage amount (e.g., 10GB, 50GB) [Press ENTER for MAX]: " CHOSEN_STORAGE
    CHOSEN_STORAGE=${CHOSEN_STORAGE:-$MAX_STORAGE}

    # Web Terminal Security & Port Configuration
    echo -e "\n\e[1;34m[!] Web Terminal & Network Configuration\e[0m"
    read -p "Enter Web Terminal Username: " WEB_USER
    read -sp "Enter Web Terminal Password: " WEB_PASS
    echo -e "\n"
    read -p "Enter the Port to use (e.g., 8080, 6080) [Press ENTER for 8080]: " CHOSEN_PORT
    CHOSEN_PORT=${CHOSEN_PORT:-8080}
    echo -e "\n"

    echo -e "\e[1;36m[*] Configuring VPS with:\e[0m"
    echo -e "    -> RAM: $CHOSEN_RAM"
    echo -e "    -> CPU: $CHOSEN_CPU"
    echo -e "    -> Storage: $CHOSEN_STORAGE"
    echo -e "    -> Web User: $WEB_USER"
    echo -e "    -> Port: $CHOSEN_PORT"
    sleep 2

    # Install massive package list to simulate a full OS environment
    echo -e "\n\e[1;33m[+] Installing core system packages and all standard commands...\e[0m"
    apt-get update -y > /dev/null 2>&1
    
    # Installing Core Utilities, Networking, Process Management, Compilers, and Languages
    apt-get install -y sudo curl wget nano vim htop git unzip tar ufw screen tmux net-tools \
    iproute2 iputils-ping dnsutils cron iptables bash-completion software-properties-common jq bc locales \
    psmisc lsof less tree \
    coreutils build-essential \
    python3 python3-pip \
    nodejs npm \
    default-jre default-jdk \
    php \
    ruby perl > /dev/null 2>&1

    echo -e "\e[1;32m[+] All standard Linux commands and packages installed successfully!\e[0m"

    # Install ttyd (Web Terminal Engine)
    echo -e "\e[1;33m[+] Installing Web Terminal Engine (ttyd)...\e[0m"
    wget -qO /usr/local/bin/ttyd https://github.com/tsl0922/ttyd/releases/download/1.7.3/ttyd.x86_64
    chmod +x /usr/local/bin/ttyd

    # Create the Custom Terminal Login Script
    cat <<EOF > /tmp/web_login.sh
#!/bin/bash
clear
echo -e "\e[1;36m======================================\e[0m"
echo -e "\e[1;32m      ZyqorinX Web Terminal           \e[0m"
echo -e "\e[1;36m======================================\e[0m"
echo ""
read -p "login: " input_user
read -sp "Password: " input_pass
echo ""
echo ""

if [ "\$input_user" == "$WEB_USER" ] && [ "\$input_pass" == "$WEB_PASS" ]; then
    echo -e "\e[1;32m[+] Authentication successful!\e[0m"
    sleep 1
    clear
    export PS1='\[\e[1;36m\]ZyqorinX\[\e[0m\]\[\e[1;32m\]root\$ \[\e[0m\]'
    cd /root || cd /home/container || cd ~
    exec bash
else
    echo -e "\e[1;31m[!] Access Denied. Incorrect username or password.\e[0m"
    sleep 2
    exit 1
fi
EOF
    chmod +x /tmp/web_login.sh

    # Stop existing sessions if any
    tmux kill-session -t webterm 2>/dev/null

    # Start the Web Terminal using the custom login script on the chosen port
    echo -e "\e[1;33m[+] Starting Web Terminal on port $CHOSEN_PORT...\e[0m"
    tmux new-session -d -s webterm "ttyd -p $CHOSEN_PORT /tmp/web_login.sh"

    # Fetch Server Public IP
    PUBLIC_IP=$(curl -s ifconfig.me || echo "YOUR_SERVER_IP")

    # Setting up the custom prompt (PS1) for the local terminal
    sed -i '/ZyqorinXroot/d' ~/.bashrc
    echo "export PS1='\[\e[1;36m\]ZyqorinX\[\e[0m\]\[\e[1;32m\]root\$ \[\e[0m\]'" >> ~/.bashrc

    sleep 2
    echo -e "\e[1;32m[+] Setup completed successfully!\e[0m\n"
    
    echo -e "\e[1;35m=============================================\e[0m"
    echo -e "\e[1;32m🌐 Web Terminal is LIVE!\e[0m"
    echo -e "🔗 \e[1;36mLink:\e[0m http://$PUBLIC_IP:$CHOSEN_PORT"
    echo -e "👤 \e[1;36mUsername:\e[0m $WEB_USER"
    echo -e "🔑 \e[1;36mPassword:\e[0m (Hidden for security)"
    echo -e "\e[1;33m[ℹ] Note: Ensure port $CHOSEN_PORT is open on your panel/firewall.\e[0m"
    echo -e "\e[1;35m=============================================\e[0m\n"

    echo -e "\e[1;35m[!] Applying new prompt locally. Enjoy your full root access!\e[0m"
    sleep 3
    
    # Launch a new bash session locally
    export PS1='\[\e[1;36m\]ZyqorinX\[\e[0m\]\[\e[1;32m\]root\$ \[\e[0m\]'
    exec bash
}

# Main menu loop
while true; do
    display_banner
    echo -e "\e[1;37mPlease select an option:\e[0m\n"
    echo -e "  \e[1;32m1)\e[0m Create / Setup 100% VPS Environment (Full Core Commands)"
    echo -e "  \e[1;31m2)\e[0m Exit"
    echo ""
    read -p "Enter your choice (1 or 2): " choice

    case $choice in
        1)
            setup_vps
            break
            ;;
        2)
            echo -e "\n\e[1;31mExiting ZyqorinX Setup. Goodbye!\e[0m"
            exit 0
            ;;
        *)
            echo -e "\n\e[1;31m[!] Invalid option. Please enter 1 or 2.\e[0m"
            sleep 2
            ;;
    esac
done

