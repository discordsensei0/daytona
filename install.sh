#!/bin/bash

# Clear terminal for clean dashboard view
clear

# ==========================================
# 🌟 PREMIUM COLOR CODES & FX
# ==========================================
RED='\033[0;31m'
BRED='\033[1;31m'
GREEN='\033[0;32m'
BGREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
BCYAN='\033[1;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# ==========================================
# 🛠️ CONFIGURATION & PATHS
# ==========================================
WORK_DIR="/home/daytona"
ENV_FILE="$WORK_DIR/.vps_env"
SSHX_LOG="/tmp/sshx_session.log"

# AUTOMATED ROOT/SUDO PRIVILEGE CHECK
if [ "$(id -u)" -eq 0 ]; then
    SUDO_CMD=""
else
    SUDO_CMD="sudo"
fi

$SUDO_CMD mkdir -p "$WORK_DIR" > /dev/null 2>&1
$SUDO_CMD chmod 777 "$WORK_DIR" > /dev/null 2>&1

# ==========================================
# 🎬 ANIMATION FUNCTIONS
# ==========================================
type_effect() {
    local text="$1"
    local delay="$2"
    for (( i=0; i<${#text}; i++ )); do
        echo -n "${text:$i:1}"
        sleep "$delay"
    done
    echo ""
}

loading_bar() {
    local title="$1"
    echo -ne "${YELLOW}⏳ $title ${NC}[          ]"
    sleep 0.25
    echo -ne "\b\b\b\b\b\b\b\b\b\b\b[===       ]"
    sleep 0.25
    echo -ne "\b\b\b\b\b\b\b\b\b\b\b[======     ]"
    sleep 0.25
    echo -ne "\b\b\b\b\b\b\b\b\b\b\b[=========  ]"
    sleep 0.25
    echo -ne "\b\b\b\b\b\b\b\b\b\b\b[==========]"
    echo -e " ${BGREEN}DONE!${NC}"
}

# ==========================================
# 🖥️ MAIN INTERACTIVE DASHBOARD
# ==========================================
show_menu() {
    clear
    echo -e "${BRED}==================================================================${NC}"
    echo -e "${WHITE}             [🔥 MrSkyEshan CLOUD VPS DASHBOARD 🔥]               ${NC}"
    echo -e "${BRED}==================================================================${NC}"
    echo -e "${BCYAN}  __  __      ____  _          _____     _                 ${NC}"
    echo -e "${BCYAN} |  \/  |_ __/ ___|| | ___   _| ____|___| |__   __ _ _ __  ${NC}"
    echo -e "${BCYAN} | |\/| | '__\___ \| |/ / | | |  _| / __| '_ \ / _\` | '_ \ ${NC}"
    echo -e "${BCYAN} | |  | | |   ___) |   <| |_| | |___\__ \ | | | (_| | | | |${NC}"
    echo -e "${BCYAN} |_|  |_|_|  |____/|_|\_\\__, |_____|___/_| |_|\__,_|_| |_|${NC}"
    echo -e "${BCYAN}                          |___/                            ${NC}"
    echo -e "${BRED}==================================================================${NC}"
    echo -e "${WHITE}  📺 YouTube: ${BRED}youtube.com/@MrSkyEshan${WHITE}   |   ⚡ Engine: ${BGREEN}QEMU-KVM${NC}"
    echo -e "${BRED}==================================================================${NC}"
    echo ""
    echo -e "${YELLOW}👉 SELECT AN ACTION FROM THE CONTROL PANEL:${NC}"
    echo ""
    echo -e "  ${BCYAN}[1]${NC} 🚀 Create & Boot New Cloud VPS (Ubuntu / Debian)"
    echo -e "  ${BCYAN}[2]${NC} 🔄 Start / Restart Existing VPS Instance"
    echo -e "  ${BCYAN}[3]${NC} 🌐 Configure Port Forwarding (SSH + Custom App/Game Port)"
    echo -e "  ${BCYAN}[4]${NC} 📊 System Diagnostics & Active VPS Status"
    echo -e "  ${BCYAN}[5]${NC} 🛑 Stop Running VPS & Tunnel Processes"
    echo -e "  ${BCYAN}[6]${NC} 🗑️  Purge & Clean All VPS Files"
    echo -e "  ${BCYAN}[7]${NC} 🚪 Exit Dashboard"
    echo ""
    echo -e "${BRED}==================================================================${NC}"
    echo -ne "${WHITE}🔹 Enter Choice [1-7]: ${NC}"
    read CHOICE

    case $CHOICE in
        1) create_vps ;;
        2) restart_vps ;;
        3) configure_tcp ;;
        4) system_status ;;
        5) stop_vps ;;
        6) clean_vps ;;
        7) clear; echo -e "${BGREEN}Thanks for using MrSkyEshan VPS Manager! Subscribe @MrSkyEshan 🚀${NC}"; exit 0 ;;
        *) echo -e "${BRED}❌ Invalid Choice! Please select 1-7.${NC}"; sleep 1.5; show_menu ;;
    esac
}

# ==========================================
# 🚀 OPTION 1: CREATE & CONFIGURE VPS
# ==========================================
create_vps() {
    clear
    echo -e "${BRED}==================================================================${NC}"
    echo -e "${WHITE}⚙️  STEP 1: SELECT OPERATING SYSTEM IMAGE${NC}"
    echo -e "${BRED}==================================================================${NC}"
    echo -e "  ${BCYAN}[1]${NC} Ubuntu 22.04 LTS (Jammy Jellyfish - Recommended)"
    echo -e "  ${BCYAN}[2]${NC} Ubuntu 24.04 LTS (Noble Numbat - Latest)"
    echo -e "  ${BCYAN}[3]${NC} Debian 12 (Bookworm - Lightweight)"
    echo ""
    echo -ne "${BLUE}🔹 Select OS [1-3] (Default: 1): ${NC}"
    read OS_CHOICE
    OS_CHOICE=${OS_CHOICE:-1}

    case $OS_CHOICE in
        1)
            OS_NAME="Ubuntu 22.04 LTS"
            IMG_URL="https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
            IMG_FILE="$WORK_DIR/ubuntu22.qcow2"
            ;;
        2)
            OS_NAME="Ubuntu 24.04 LTS"
            IMG_URL="https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
            IMG_FILE="$WORK_DIR/ubuntu24.qcow2"
            ;;
        3)
            OS_NAME="Debian 12 Bookworm"
            IMG_URL="https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-generic-amd64.qcow2"
            IMG_FILE="$WORK_DIR/debian12.qcow2"
            ;;
        *)
            echo -e "${RED}Invalid OS choice, defaulting to Ubuntu 22.04 LTS.${NC}"
            OS_NAME="Ubuntu 22.04 LTS"
            IMG_URL="https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
            IMG_FILE="$WORK_DIR/ubuntu22.qcow2"
            ;;
    esac

    echo ""
    echo -e "${BRED}==================================================================${NC}"
    echo -e "${WHITE}⚙️  STEP 2: HARDWARE & CREDENTIAL SPECIFICATIONS${NC}"
    echo -e "${BRED}==================================================================${NC}"
    echo ""

    echo -ne "${BLUE}🔹 Enter RAM Size in GB (e.g., 4, 8, 16, 32) [Default: 8]: ${NC}"
    read RAM_GB
    [[ "$RAM_GB" =~ ^[0-9]+$ ]] || RAM_GB=8

    echo -ne "${BLUE}🔹 Enter CPU Cores (e.g., 2, 4, 8) [Default: 4]: ${NC}"
    read CPU_CORES
    [[ "$CPU_CORES" =~ ^[0-9]+$ ]] || CPU_CORES=4

    echo -ne "${BLUE}🔹 Enter Extra Disk Space to ADD in GB (e.g., 10, 20, 50) [Default: 20]: ${NC}"
    read DISK_ADD
    [[ "$DISK_ADD" =~ ^[0-9]+$ ]] || DISK_ADD=20

    echo -ne "${BLUE}🔹 Create Root/Admin Username [Default: skyeshan]: ${NC}"
    read USER_NAME
    USER_NAME=${USER_NAME:-skyeshan}

    echo -ne "${BLUE}🔹 Create Password [Default: MrSkyEshan123]: ${NC}"
    read USER_PASS
    USER_PASS=${USER_PASS:-MrSkyEshan123}

    TCP_HOST_PORT=${TCP_HOST_PORT:-2222}
    TCP_GUEST_PORT=22
    EXTRA_HOST_PORT=${EXTRA_HOST_PORT:-25565}
    EXTRA_GUEST_PORT=${EXTRA_GUEST_PORT:-25565}

    echo ""
    echo -e "${YELLOW}⏳ Installing virtualization & cloud packages in background...${NC}"
    $SUDO_CMD apt-get update -y > /dev/null 2>&1
    $SUDO_CMD apt-get install -y qemu-system-x86 qemu-utils wget cloud-image-utils curl net-tools > /dev/null 2>&1

    if [ ! -f "$IMG_FILE" ]; then
        echo -e "${YELLOW}📥 Downloading $OS_NAME Cloud Image...${NC}"
        $SUDO_CMD wget -q --show-progress "$IMG_URL" -O "$IMG_FILE"
        $SUDO_CMD chmod 666 "$IMG_FILE"
    else
        echo -e "${BGREEN}✅ Cached $OS_NAME image detected at $IMG_FILE.${NC}"
    fi

    loading_bar "Generating Cloud-Init User & Root SSH Matrix"
    cat <<EOF > "$WORK_DIR/user-data"
#cloud-config
hostname: mrskyeshan-vps
manage_etc_hosts: true
ssh_pwauth: true
disable_root: false
users:
  - name: ${USER_NAME}
    sudo: ALL=(ALL) NOPASSWD:ALL
    groups: users, admin, sudo
    shell: /bin/bash
    lock_passwd: false
chpasswd:
  list: |
    ${USER_NAME}:${USER_PASS}
    root:${USER_PASS}
  expire: false
runcmd:
  - sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
  - sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
  - systemctl restart ssh || systemctl restart sshd
EOF

    cat <<EOF > "$WORK_DIR/meta-data"
instance-id: mrskyeshan-vm-01
local-hostname: mrskyeshan-vps
EOF

    cloud-localds "$WORK_DIR/seed.img" "$WORK_DIR/user-data" "$WORK_DIR/meta-data" > /dev/null 2>&1

    loading_bar "Expanding Virtual NVMe/QCOW2 Disk (+${DISK_ADD}GB)"
    $SUDO_CMD qemu-img resize "$IMG_FILE" +${DISK_ADD}G > /dev/null 2>&1

    save_env
    boot_qemu
}

# ==========================================
# 🌐 OPTION 3: PORT FORWARDING MANAGER
# ==========================================
configure_tcp() {
    clear
    echo -e "${YELLOW}==================================================================${NC}"
    echo -e "${WHITE}🔄⚙️  MrSkyEshan PORT FORWARDING RULES MANAGER${NC}"
    echo -e "${YELLOW}==================================================================${NC}"
    echo ""
    if [ -f "$ENV_FILE" ]; then
        source "$ENV_FILE"
    fi
    echo -e "Current SSH Host Port     : ${BCYAN}${TCP_HOST_PORT:-2222}${NC} -> Guest Port ${BCYAN}${TCP_GUEST_PORT:-22}${NC}"
    echo -e "Current Extra Host Port   : ${BCYAN}${EXTRA_HOST_PORT:-25565}${NC} -> Guest Port ${BCYAN}${EXTRA_GUEST_PORT:-25565}${NC}"
    echo ""
    echo -ne "${BLUE}🔹 Enter NEW Host SSH Port [Default: 2222]: ${NC}"
    read NEW_HOST_PORT
    TCP_HOST_PORT=${NEW_HOST_PORT:-2222}

    echo -ne "${BLUE}🔹 Enter NEW Extra Host Port (e.g., 25565 / 8080) [Default: 25565]: ${NC}"
    read NEW_EXTRA_HOST
    EXTRA_HOST_PORT=${NEW_EXTRA_HOST:-25565}

    echo -ne "${BLUE}🔹 Enter Extra Guest VM Port [Default: 25565]: ${NC}"
    read NEW_EXTRA_GUEST
    EXTRA_GUEST_PORT=${NEW_EXTRA_GUEST:-25565}

    save_env
    echo ""
    echo -e "${BGREEN}✅ Port Forwarding Rules Updated Successfully!${NC}"
    sleep 2
    show_menu
}

# ==========================================
# 💾 SAVE ENVIRONMENT CONFIG
# ==========================================
save_env() {
    cat <<EOF > "$ENV_FILE"
OS_NAME="${OS_NAME:-Ubuntu 22.04 LTS}"
IMG_FILE="${IMG_FILE:-$WORK_DIR/ubuntu22.qcow2}"
RAM_GB=${RAM_GB:-8}
CPU_CORES=${CPU_CORES:-4}
USER_NAME="${USER_NAME:-skyeshan}"
USER_PASS="${USER_PASS:-MrSkyEshan123}"
TCP_HOST_PORT=${TCP_HOST_PORT:-2222}
TCP_GUEST_PORT=${TCP_GUEST_PORT:-22}
EXTRA_HOST_PORT=${EXTRA_HOST_PORT:-25565}
EXTRA_GUEST_PORT=${EXTRA_GUEST_PORT:-25565}
EOF
}

# ==========================================
# 📊 OPTION 4: SYSTEM DIAGNOSTICS & STATUS
# ==========================================
system_status() {
    clear
    echo -e "${BCYAN}==================================================================${NC}"
    echo -e "${WHITE}📊  MrSkyEshan HOST & VPS DIAGNOSTICS MONITOR${NC}"
    echo -e "${BCYAN}==================================================================${NC}"
    echo ""
    echo -e "${YELLOW}🖥️  Host Hardware Info:${NC}"
    echo -e "   • CPU Model : $(grep -m 1 'model name' /proc/cpuinfo | cut -d ':' -f2 | xargs)"
    echo -e "   • CPU Cores : $(nproc) Cores"
    echo -e "   • Total RAM : $(free -h | awk '/^Mem:/ {print $2 " (Used: " $3 " / Free: " $4 ")"}')"
    echo -e "   • Disk Space: $(df -h "$WORK_DIR" | awk 'NR==2 {print $2 " Total (" $4 " Available)"}')"

    if [ -e /dev/kvm ]; then
        echo -e "   • KVM Accel : ${BGREEN}ENABLED (/dev/kvm detected - High Speed)${NC}"
    else
        echo -e "   • KVM Accel : ${YELLOW}DISABLED (Using TCG Software Emulation)${NC}"
    fi

    echo ""
    echo -e "${YELLOW}📦 Saved VPS Configuration:${NC}"
    if [ -f "$ENV_FILE" ]; then
        source "$ENV_FILE"
        echo -e "   • OS Image  : ${WHITE}$OS_NAME${NC}"
        echo -e "   • Allocated : ${WHITE}${RAM_GB}GB RAM | ${CPU_CORES} vCPUs${NC}"
        echo -e "   • Username  : ${WHITE}$USER_NAME${NC}"
        echo -e "   • SSH Port  : ${WHITE}$TCP_HOST_PORT -> $TCP_GUEST_PORT${NC}"
        echo -e "   • App Port  : ${WHITE}$EXTRA_HOST_PORT -> $EXTRA_GUEST_PORT${NC}"
    else
        echo -e "   • ${RED}No VPS configuration found yet.${NC}"
    fi

    echo ""
    echo -e "${YELLOW}⚡ Active Processes:${NC}"
    if pgrep -f "qemu-system" > /dev/null; then
        echo -e "   • QEMU VM   : ${BGREEN}RUNNING${NC}"
    else
        echo -e "   • QEMU VM   : ${RED}STOPPED${NC}"
    fi

    if pgrep -f "sshx" > /dev/null; then
        echo -e "   • SSHX Web  : ${BGREEN}ACTIVE${NC}"
    else
        echo -e "   • SSHX Web  : ${RED}INACTIVE${NC}"
    fi

    echo ""
    echo -e "${BCYAN}==================================================================${NC}"
    echo -ne "${WHITE}Press [ENTER] to return to main menu...${NC}"
    read
    show_menu
}

# ==========================================
# 🔥 BOOT QEMU VIRTUAL MACHINE
# ==========================================
boot_qemu() {
    if [ -f "$ENV_FILE" ]; then
        source "$ENV_FILE"
    fi

    TCP_HOST_PORT=${TCP_HOST_PORT:-2222}
    TCP_GUEST_PORT=${TCP_GUEST_PORT:-22}
    EXTRA_HOST_PORT=${EXTRA_HOST_PORT:-25565}
    EXTRA_GUEST_PORT=${EXTRA_GUEST_PORT:-25565}
    RAM_VALUE="${RAM_GB:-8}G"
    IMG_FILE="${IMG_FILE:-$WORK_DIR/ubuntu22.qcow2}"

    # Auto-detect KVM Acceleration
    if [ -e /dev/kvm ] && [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
        KVM_OPTS="-enable-kvm -cpu host"
        ACCEL_STATUS="KVM Hardware Accelerated"
    else
        KVM_OPTS="-cpu qemu64"
        ACCEL_STATUS="Standard QEMU Emulation"
    fi

    clear
    echo -e "${BGREEN}==================================================================${NC}"
    type_effect "🔥 MrSkyEshan CLOUD ENGINE INITIALIZING... PIPING SSHX..." 0.02
    echo -e "${BGREEN}==================================================================${NC}"
    echo ""

    # Start SSHX Web Terminal cleanly
    pkill -f "sshx" > /dev/null 2>&1
    rm -f "$SSHX_LOG"
    curl -sSf https://sshx.io/get | sh -s run > "$SSHX_LOG" 2>&1 &

    sleep 5
    SSHX_URL=$(grep -o 'https://sshx.io/s/[a-zA-Z0-9#_-]*' "$SSHX_LOG" | head -n 1)

    clear
    echo -e "${BGREEN}==================================================================${NC}"
    echo -e "${WHITE}         🚀 MrSkyEshan CLOUD VPS - INSTANCE ONLINE 🚀             ${NC}"
    echo -e "${BGREEN}==================================================================${NC}"
    echo -e "${WHITE}💿 OS Image   : ${BCYAN}${OS_NAME:-Ubuntu 22.04 LTS}${NC}"
    echo -e "${WHITE}⚡ Mode       : ${BGREEN}${ACCEL_STATUS}${NC}"
    echo -e "${WHITE}👤 Username   : ${BCYAN}${USER_NAME:-skyeshan}${WHITE} (root also enabled)${NC}"
    echo -e "${WHITE}🔑 Password   : ${BCYAN}${USER_PASS:-MrSkyEshan123}${NC}"
    echo -e "${WHITE}⚙️  Resources  : ${BCYAN}${RAM_VALUE} RAM | ${CPU_CORES:-4} vCPU Cores${NC}"
    echo -e "${WHITE}🌐 SSH Rule   : ${YELLOW}Host ${TCP_HOST_PORT} -> VM ${TCP_GUEST_PORT}${NC}"
    echo -e "${WHITE}🎮 App Rule   : ${YELLOW}Host ${EXTRA_HOST_PORT} -> VM ${EXTRA_GUEST_PORT}${NC}"
    echo -e "${BRED}------------------------------------------------------------------${NC}"
    if [ -n "$SSHX_URL" ]; then
        echo -e "${YELLOW}🔥 LIVE WEB TERMINAL LINK (Open in Any Browser):${NC}"
        echo -e "${BGREEN}👉 $SSHX_URL 👈${NC}"
    else
        echo -e "${RED}⚠️ SSHX link took longer than 5s. Check $SSHX_LOG or use local SSH.${NC}"
    fi
    echo -e "${BRED}------------------------------------------------------------------${NC}"
    echo -e "${WHITE}💻 Local SSH  : ${BCYAN}ssh ${USER_NAME:-skyeshan}@localhost -p ${TCP_HOST_PORT}${NC}"
    echo -e "${WHITE}📺 Subscribe  : ${BRED}youtube.com/@MrSkyEshan${NC}"
    echo -e "${BGREEN}==================================================================${NC}"
    echo -e "${YELLOW}ℹ️  Tip: To exit VM console safely without killing it, press Ctrl+A then X${NC}"
    echo ""

    # Execute QEMU with dual port-forwarding and VirtIO disk/network optimization
    $SUDO_CMD qemu-system-x86_64 \
        $KVM_OPTS \
        -m "$RAM_VALUE" \
        -smp "${CPU_CORES:-4}" \
        -drive file="$IMG_FILE",format=qcow2,if=virtio \
        -drive file="$WORK_DIR/seed.img",format=raw,if=virtio \
        -nographic \
        -netdev user,id=net0,hostfwd=tcp::${TCP_HOST_PORT}-:${TCP_GUEST_PORT},hostfwd=tcp::${EXTRA_HOST_PORT}-:${EXTRA_GUEST_PORT} \
        -device virtio-net-pci,netdev=net0
}

# ==========================================
# 🔄 OPTION 2: RESTART EXISTING VPS
# ==========================================
restart_vps() {
    if [ -f "$ENV_FILE" ]; then
        source "$ENV_FILE"
    fi

    if [ -f "${IMG_FILE:-$WORK_DIR/ubuntu22.qcow2}" ] && [ -f "$WORK_DIR/seed.img" ]; then
        echo -e "${BGREEN}🔄 Booting existing MrSkyEshan VPS instance...${NC}"
        sleep 1
        boot_qemu
    else
        echo -e "${BRED}❌ No existing VPS image found! Please create one using Option [1].${NC}"
        sleep 2.5
        show_menu
    fi
}

# ==========================================
# 🛑 OPTION 5: STOP RUNNING PROCESSES
# ==========================================
stop_vps() {
    echo -e "${YELLOW}🛑 Stopping active QEMU & SSHX background processes...${NC}"
    $SUDO_CMD pkill -f "qemu-system" > /dev/null 2>&1
    pkill -f "sshx" > /dev/null 2>&1
    sleep 1
    echo -e "${BGREEN}✅ All VM and tunnel processes stopped cleanly!${NC}"
    sleep 2
    show_menu
}

# ==========================================
# 🗑️ OPTION 6: PURGE & CLEAN VPS FILES
# ==========================================
clean_vps() {
    echo -ne "${BRED}⚠️  Are you sure you want to delete ALL VPS disks & configs? (y/N): ${NC}"
    read CONFIRM
    if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
        echo -e "${RED}🗑️  Purging all MrSkyEshan VPS disks and configs...${NC}"
        $SUDO_CMD pkill -f "qemu-system" > /dev/null 2>&1
        pkill -f "sshx" > /dev/null 2>&1
        $SUDO_CMD rm -rf "$WORK_DIR/user-data" "$WORK_DIR/meta-data" "$WORK_DIR/seed.img" \
            "$WORK_DIR/ubuntu22.qcow2" "$WORK_DIR/ubuntu24.qcow2" "$WORK_DIR/debian12.qcow2" \
            "$ENV_FILE" "$SSHX_LOG"
        sleep 1
        echo -e "${BGREEN}✅ Workspace wiped completely fresh!${NC}"
    else
        echo -e "${YELLOW}❎ Cleanup cancelled.${NC}"
    fi
    sleep 2
    show_menu
}

# ==========================================
# 🚀 START DASHBOARD
# ==========================================
show_menu
