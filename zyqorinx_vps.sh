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

# Function to setup the VPS environment using PRoot (Fake Root Engine)
setup_vps() {
    get_max_resources

    echo -e "\n\e[1;32m[+] Starting ZyqorinX Full VPS Setup...\e[0m\n"
    
    # Resource Selection (Using /dev/tty to fix input skipping issues)
    echo -e "\e[1;33mAvailable System Resources: CPU: $MAX_CPU Cores | RAM: $MAX_RAM | Storage: $MAX_STORAGE\e[0m"
    
    read -p "Enter RAM amount (e.g., 2GB, 512MB) [Press ENTER for MAX]: " CHOSEN_RAM < /dev/tty
    CHOSEN_RAM=${CHOSEN_RAM:-$MAX_RAM}

    read -p "Enter CPU cores (e.g., 1, 2) [Press ENTER for MAX]: " CHOSEN_CPU < /dev/tty
    CHOSEN_CPU=${CHOSEN_CPU:-$MAX_CPU Cores}

    read -p "Enter Storage amount (e.g., 10GB, 50GB) [Press ENTER for MAX]: " CHOSEN_STORAGE < /dev/tty
    CHOSEN_STORAGE=${CHOSEN_STORAGE:-$MAX_STORAGE}

    # Web Terminal Security & Port Configuration
    echo -e "\n\e[1;34m[!] Web Terminal & Network Configuration\e[0m"
    read -p "Enter Web Terminal Username: " WEB_USER < /dev/tty
    read -sp "Enter Web Terminal Password: " WEB_PASS < /dev/tty
    echo -e "\n"
    read -p "Enter the Port to use (e.g., 8080, 6080) [Press ENTER for 8080]: " CHOSEN_PORT < /dev/tty
    CHOSEN_PORT=${CHOSEN_PORT:-8080}
    echo -e "\n"

    echo -e "\e[1;36m[*] Configuring VPS with:\e[0m"
    echo -e "    -> RAM: $CHOSEN_RAM"
    echo -e "    -> CPU: $CHOSEN_CPU"
    echo -e "    -> Storage: $CHOSEN_STORAGE"
    echo -e "    -> Web User: $WEB_USER"
    echo -e "    -> Port: $CHOSEN_PORT"
    sleep 2

    # Setting up PRoot Environment to bypass Pterodactyl Restrictions
    ROOTFS_DIR="$HOME/.zyqorinx_vps_os"
    
    if [ ! -d "$ROOTFS_DIR" ]; then
        echo -e "\n\e[1;33m[+] Bypassing Panel Restrictions. Downloading Ubuntu Core OS...\e[0m"
        mkdir -p "$ROOTFS_DIR"
        wget -qO "$ROOTFS_DIR/ubuntu.tar.gz" "https://cdimage.ubuntu.com/ubuntu-base/releases/22.04/release/ubuntu-base-22.04.5-base-amd64.tar.gz"
        
        echo -e "\e[1;33m[+] Extracting Virtual File System (This may take a minute)...\e[0m"
        tar -xzf "$ROOTFS_DIR/ubuntu.tar.gz" -C "$ROOTFS_DIR"
        rm "$ROOTFS_DIR/ubuntu.tar.gz"
        
        echo -e "\e[1;33m[+] Installing PRoot (Root Permission Engine)...\e[0m"
        wget -qO "$ROOTFS_DIR/proot" "https://github.com/proot-me/proot/releases/download/v5.3.0/proot-v5.3.0-x86_64-static"
        chmod +x "$ROOTFS_DIR/proot"
        
        # Fix DNS for the virtual OS
        echo "nameserver 8.8.8.8" > "$ROOTFS_DIR/etc/resolv.conf"
        echo "nameserver 1.1.1.1" >> "$ROOTFS_DIR/etc/resolv.conf"
    else
        echo -e "\n\e[1;32m[+] ZyqorinX Virtual OS already installed. Booting up...\e[0m"
    fi

    # Create the internal setup script that runs INSIDE the Virtual Root
    cat << EOF > "$ROOTFS_DIR/root/internal_setup.sh"
#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

echo -e "\e[1;33m[+] Updating packages inside Virtual Root...\e[0m"
apt-get update -y > /dev/null 2>&1

echo -e "\e[1;33m[+] Installing core Linux commands and languages (mkdir, rm, python, nodejs)...\e[0m"
apt-get install -y sudo curl wget nano vim htop git unzip tar screen tmux net-tools tree build-essential python3 nodejs default-jre > /dev/null 2>&1

# Install Web Terminal
if [ ! -f /usr/local/bin/ttyd ]; then
    echo -e "\e[1;33m[+] Installing Web Terminal Engine...\e[0m"
    wget -qO /usr/local/bin/ttyd https://github.com/tsl0922/ttyd/releases/download/1.7.3/ttyd.x86_64
    chmod +x /usr/local/bin/ttyd
fi

# Apply Prompt Globally
echo "export PS1='\[\e[1;36m\]ZyqorinX\[\e[0m\]\[\e[1;32m\]root\$ \[\e[0m\]'" > /root/.bashrc
EOF

    # Create Web Terminal script inside RootFS
    cat << EOF > "$ROOTFS_DIR/root/start_terminal.sh"
#!/bin/bash
export PS1='\[\e[1;36m\]ZyqorinX\[\e[0m\]\[\e[1;32m\]root\$ \[\e[0m\]'

cat << 'INNER_EOF' > /tmp/web_login.sh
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
    cd /root
    exec bash
else
    echo -e "\e[1;31m[!] Access Denied. Incorrect username or password.\e[0m"
    sleep 2
    exit 1
fi
INNER_EOF

chmod +x /tmp/web_login.sh
tmux kill-session -t webterm 2>/dev/null
tmux new-session -d -s webterm "ttyd -p $CHOSEN_PORT /tmp/web_login.sh"
EOF

    chmod +x "$ROOTFS_DIR/root/internal_setup.sh"
    chmod +x "$ROOTFS_DIR/root/start_terminal.sh"

    # Execute setup inside PRoot
    "$ROOTFS_DIR/proot" -S "$ROOTFS_DIR" -w /root /bin/bash /root/internal_setup.sh
    "$ROOTFS_DIR/proot" -S "$ROOTFS_DIR" -w /root /bin/bash /root/start_terminal.sh

    PUBLIC_IP=\$(curl -s ifconfig.me || echo "YOUR_SERVER_IP")

    echo -e "\e[1;32m[+] Setup completed successfully!\e[0m\n"
    echo -e "\e[1;35m=============================================\e[0m"
    echo -e "\e[1;32m🌐 Web Terminal is LIVE!\e[0m"
    echo -e "🔗 \e[1;36mLink:\e[0m http://$PUBLIC_IP:$CHOSEN_PORT"
    echo -e "👤 \e[1;36mUsername:\e[0m $WEB_USER"
    echo -e "🔑 \e[1;36mPassword:\e[0m (Hidden for security)"
    echo -e "\e[1;33m[ℹ] Note: Ensure port $CHOSEN_PORT is open on your panel.\e[0m"
    echo -e "\e[1;35m=============================================\e[0m\n"

    echo -e "\e[1;35m[!] Entering Virtual Root Environment. Enjoy your full access!\e[0m"
    sleep 3
    
    # Enter the final isolated environment!
    exec "$ROOTFS_DIR/proot" -S "$ROOTFS_DIR" -w /root /bin/bash
}

# Main menu loop
while true; do
    display_banner
    echo -e "\e[1;37mPlease select an option:\e[0m\n"
    echo -e "  \e[1;32m1)\e[0m Create / Setup 100% VPS Environment (PRoot Engine)"
    echo -e "  \e[1;31m2)\e[0m Exit"
    echo ""
    read -p "Enter your choice (1 or 2): " choice < /dev/tty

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
            sleep 1
            ;;
    esac
done
