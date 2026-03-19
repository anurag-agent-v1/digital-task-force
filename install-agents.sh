#!/bin/bash
#
# OpenClaw DigitalWorkforce Agent Installer
# Interactive script to onboard agents for OpenClaw usage
#

set -e

# Colors for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENTS_DIR="$SCRIPT_DIR"

# OpenClaw directories
OPENCLAW_STATE="${HOME}/.openclaw"
OPENCLAW_CONFIG="${OPENCLAW_STATE}/openclaw.json"
PYTHON_HELPER="$SCRIPT_DIR/register_agents.py"

# Track selected agents
SELECTED_AGENTS=()
SELECTED_TEAMS=()

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

print_header() {
    clear
    echo -e "${BLUE}${BOLD}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║         OpenClaw DigitalWorkforce Agent Installer            ║"
    echo "║                                                              ║"
    echo "║  Onboard AI agents to power your OpenClaw installation       ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_section() {
    echo -e "\n${CYAN}${BOLD}$1${NC}"
    echo -e "${CYAN}$(printf '=%.0s' $(seq 1 ${#1}))${NC}"
}

pause() {
    echo ""
    read -n 1 -s -r -p "Press any key to continue..."
}

# ============================================================================
# DISCOVERY FUNCTIONS
# ============================================================================

discover_teams() {
    local teams=()
    for dir in "$AGENTS_DIR"/*/; do
        if [ -d "$dir" ]; then
            local team=$(basename "$dir")
            teams+=("$team")
        fi
    done
    printf '%s\n' "${teams[@]}" | sort
}

discover_agents_in_team() {
    local team="$1"
    local agents=()
    local team_dir="$AGENTS_DIR/$team"
    
    if [ -d "$team_dir" ]; then
        for agent_file in "$team_dir"/*_SOUL.md; do
            if [ -f "$agent_file" ]; then
                local agent=$(basename "$agent_file" _SOUL.md)
                agents+=("$agent")
            fi
        done
    fi
    printf '%s\n' "${agents[@]}" | sort
}

get_agent_name() {
    local agent_file="$1"
    if [ -f "$agent_file" ]; then
        grep "^name:" "$agent_file" | sed 's/^name: *//' | tr -d '"' | head -1
    fi
}

get_agent_description() {
    local agent_file="$1"
    if [ -f "$agent_file" ]; then
        grep "^description:" "$agent_file" | sed 's/^description: *//' | tr -d '"' | head -1
    fi
}

get_agent_model() {
    local agent_file="$1"
    if [ -f "$agent_file" ]; then
        grep "^model:" "$agent_file" | sed 's/^model: *//' | tr -d '"' | head -1
    fi
}

get_agent_display_name() {
    local agent_file="$1"
    local name=$(get_agent_name "$agent_file")
    if [ -n "$name" ]; then
        echo "$name"
    else
        basename "$agent_file" _SOUL.md | tr '_' '-'
    fi
}

is_agent_installed() {
    local agent_id="$1"
    
    if [ -f "$OPENCLAW_CONFIG" ]; then
        if grep -q "\"id\": *\"$agent_id\"" "$OPENCLAW_CONFIG"; then
            return 0
        fi
    fi
    return 1
}

# ============================================================================
# MENU FUNCTIONS
# ============================================================================

show_main_menu() {
    local choice
    while true; do
        print_header
        echo "Main Menu:"
        echo ""
        echo "  1) Install All Agents (All Teams)"
        echo "  2) Select Teams to Install"
        echo "  3) Select Specific Agents"
        echo "  4) View Available Agents"
        echo "  5) View Installed Agents"
        echo "  6) About"
        echo ""
        echo "  0) Exit"
        echo ""
        read -p "Enter your choice [0-6]: " choice
        
        case $choice in
            1) install_all_agents ;;
            2) select_teams_menu ;;
            3) select_specific_agents_menu ;;
            4) view_available_agents ;;
            5) view_installed_agents ;;
            6) show_about ;;
            0) exit 0 ;;
            *) print_error "Invalid choice. Please try again."; pause ;;
        esac
    done
}

select_teams_menu() {
    local teams
    local choice
    local team_array=()
    
    teams=$(discover_teams)
    IFS=$'\n' read -rd '' -a team_array <<< "$teams" || true
    
    while true; do
        print_header
        print_section "Select Teams to Install"
        echo ""
        echo "Available teams:"
        echo ""
        
        local i=1
        for team in "${team_array[@]}"; do
            local agent_count=$(discover_agents_in_team "$team" | wc -l)
            if [[ " ${SELECTED_TEAMS[@]} " =~ " ${team} " ]]; then
                echo -e "  ${GREEN}[✓]${NC} $i) $team ($agent_count agents)"
            else
                echo -e "  [ ] $i) $team ($agent_count agents)"
            fi
            ((i++))
        done
        
        echo ""
        echo "  A) Select All Teams"
        echo "  N) Select None"
        echo "  I) Install Selected Teams"
        echo ""
        echo "  B) Back to Main Menu"
        echo ""
        read -p "Enter your choice: " choice
        
        case $choice in
            [0-9]*)
                if [ "$choice" -ge 1 ] && [ "$choice" -le "${#team_array[@]}" ]; then
                    local idx=$((choice-1))
                    local team="${team_array[$idx]}"
                    if [[ " ${SELECTED_TEAMS[@]} " =~ " ${team} " ]]; then
                        SELECTED_TEAMS=(${SELECTED_TEAMS[@]/$team})
                    else
                        SELECTED_TEAMS+=("$team")
                    fi
                fi
                ;;
            [Aa])
                SELECTED_TEAMS=(${team_array[@]})
                ;;
            [Nn])
                SELECTED_TEAMS=()
                ;;
            [Ii])
                if [ ${#SELECTED_TEAMS[@]} -eq 0 ]; then
                    print_error "No teams selected!"
                    pause
                else
                    install_selected_teams
                    return
                fi
                ;;
            [Bb])
                return
                ;;
        esac
    done
}

select_specific_agents_menu() {
    local teams
    local team_array=()
    local selected_team
    
    teams=$(discover_teams)
    IFS=$'\n' read -rd '' -a team_array <<< "$teams" || true
    
    while true; do
        print_header
        print_section "Select Team for Agent Selection"
        echo ""
        echo "Select a team to choose specific agents:"
        echo ""
        
        local i=1
        for team in "${team_array[@]}"; do
            local agent_count=$(discover_agents_in_team "$team" | wc -l)
            echo "  $i) $team ($agent_count agents)"
            ((i++))
        done
        
        echo ""
        echo "  B) Back to Main Menu"
        echo ""
        read -p "Enter your choice: " choice
        
        if [ "$choice" = "B" ] || [ "$choice" = "b" ]; then
            return
        elif [ "$choice" -ge 1 ] && [ "$choice" -le "${#team_array[@]}" ]; then
            local idx=$((choice-1))
            selected_team="${team_array[$idx]}"
            select_agents_in_team "$selected_team"
        fi
    done
}

select_agents_in_team() {
    local team="$1"
    local agents
    local agent_array=()
    local choice
    
    agents=$(discover_agents_in_team "$team")
    IFS=$'\n' read -rd '' -a agent_array <<< "$agents" || true
    
    while true; do
        print_header
        print_section "Select Agents from $team"
        echo ""
        
        local i=1
        for agent in "${agent_array[@]}"; do
            local agent_file="$AGENTS_DIR/$team/${agent}_SOUL.md"
            local display_name=$(get_agent_display_name "$agent_file")
            local description=$(get_agent_description "$agent_file")
            local full_path="$team/$agent"
            
            if [[ " ${SELECTED_AGENTS[@]} " =~ " ${full_path} " ]]; then
                echo -e "  ${GREEN}[✓]${NC} $i) $display_name"
            else
                echo -e "  [ ] $i) $display_name"
            fi
            if [ -n "$description" ]; then
                echo -e "      ${YELLOW}${description:0:60}${NC}"
            fi
            ((i++))
        done
        
        echo ""
        echo "  A) Select All in $team"
        echo "  N) Select None"
        echo "  I) Install Selected Agents"
        echo ""
        echo "  B) Back"
        echo ""
        read -p "Enter your choice: " choice
        
        case $choice in
            [0-9]*)
                if [ "$choice" -ge 1 ] && [ "$choice" -le "${#agent_array[@]}" ]; then
                    local idx=$((choice-1))
                    local agent="${agent_array[$idx]}"
                    local full_path="$team/$agent"
                    if [[ " ${SELECTED_AGENTS[@]} " =~ " ${full_path} " ]]; then
                        SELECTED_AGENTS=(${SELECTED_AGENTS[@]/$full_path})
                    else
                        SELECTED_AGENTS+=("$full_path")
                    fi
                fi
                ;;
            [Aa])
                for agent in "${agent_array[@]}"; do
                    local full_path="$team/$agent"
                    if [[ ! " ${SELECTED_AGENTS[@]} " =~ " ${full_path} " ]]; then
                        SELECTED_AGENTS+=("$full_path")
                    fi
                done
                ;;
            [Nn])
                for agent in "${agent_array[@]}"; do
                    local full_path="$team/$agent"
                    SELECTED_AGENTS=(${SELECTED_AGENTS[@]/$full_path})
                done
                ;;
            [Ii])
                install_selected_agents
                return
                ;;
            [Bb])
                return
                ;;
        esac
    done
}

view_available_agents() {
    local teams
    local team_array=()
    
    teams=$(discover_teams)
    IFS=$'\n' read -rd '' -a team_array <<< "$teams" || true
    
    print_header
    print_section "Available Agents by Team"
    echo ""
    
    for team in "${team_array[@]}"; do
        echo -e "${CYAN}${BOLD}📁 $team${NC}"
        echo ""
        
        local agents=$(discover_agents_in_team "$team")
        IFS=$'\n' read -rd '' -a agent_array <<< "$agents" || true
        
        for agent in "${agent_array[@]}"; do
            local agent_file="$AGENTS_DIR/$team/${agent}_SOUL.md"
            local name=$(get_agent_name "$agent_file")
            local description=$(get_agent_description "$agent_file")
            local model=$(get_agent_model "$agent_file")
            
            # Check if installed
            local installed=""
            if is_agent_installed "$name"; then
                installed="${GREEN}[INSTALLED]${NC} "
            fi
            
            echo -e "  ${GREEN}•${NC} ${installed}${BOLD}${name}${NC}"
            if [ -n "$description" ]; then
                echo -e "    ${YELLOW}${description:0:70}${NC}"
            fi
            echo ""
        done
        echo ""
    done
    
    pause
}

view_installed_agents() {
    print_header
    print_section "Installed OpenClaw Agents"
    echo ""
    
    if [ ! -f "$OPENCLAW_CONFIG" ]; then
        print_error "OpenClaw config not found at $OPENCLAW_CONFIG"
        pause
        return
    fi
    
    print_info "Reading from: $OPENCLAW_CONFIG"
    echo ""
    
    # Parse agent IDs from config
    local agents=$(grep '"id":' "$OPENCLAW_CONFIG" | grep -o '"[^"]*"' | grep -v '^"id"' | tr -d '"' | sort -u)
    
    if [ -z "$agents" ]; then
        print_warning "No agents found in OpenClaw configuration"
    else
        echo -e "${BOLD}Configured Agents:${NC}"
        echo ""
        echo "$agents" | while read -r agent_id; do
            echo -e "  ${GREEN}•${NC} $agent_id"
        done
    fi
    
    echo ""
    pause
}

show_about() {
    print_header
    echo -e "${BOLD}DigitalWorkforce Agent Installer${NC}"
    echo ""
    echo "This script helps you onboard AI agents into your OpenClaw installation."
    echo ""
    echo "Features:"
    echo "  • Interactive menu-based selection"
    echo "  • Team-based agent organization"
    echo "  • Selective or bulk installation"
    echo "  • Automatic OpenClaw configuration"
    echo ""
    echo "The DigitalWorkforce includes agents for:"
    echo "  • Engineering (Backend, Frontend, Fullstack, Mobile)"
    echo "  • DevOps (DevOps Engineer, SRE, K8s Specialist, Terraform)"
    echo "  • Security (Security Engineer, Code Reviewer, Pen Tester)"
    echo "  • Data & AI (Data Engineer, ML Engineer, Data Scientist, AI Engineer)"
    echo "  • Research (Research Analyst, Competitive Analyst, Trend Analyst)"
    echo "  • Developer Experience (DX Optimizer, Git Workflow, Documentation)"
    echo "  • Specialized (Blockchain, Game Dev, Embedded)"
    echo "  • Product Management (Product Manager, Scrum Master, UX Researcher)"
    echo "  • Orchestration (Workflow Orchestrator, Task Distributor)"
    echo ""
    pause
}

# ============================================================================
# INSTALLATION FUNCTIONS
# ============================================================================

check_openclaw() {
    print_info "Checking OpenClaw installation..."
    
    if [ ! -f "$OPENCLAW_CONFIG" ]; then
        print_error "OpenClaw config not found at: $OPENCLAW_CONFIG"
        print_info "Please run 'openclaw onboard' first to initialize OpenClaw"
        return 1
    fi
    
    if [ ! -f "$PYTHON_HELPER" ]; then
        print_error "Python helper not found: $PYTHON_HELPER"
        return 1
    fi
    
    return 0
}

install_all_agents() {
    print_header
    print_section "Installing All Agents"
    echo ""
    
    if ! check_openclaw; then
        pause
        return
    fi
    
    local teams
    local team_array=()
    local total_count=0
    
    teams=$(discover_teams)
    IFS=$'\n' read -rd '' -a team_array <<< "$teams" || true
    
    # Count total
    for team in "${team_array[@]}"; do
        local count=$(discover_agents_in_team "$team" | wc -l)
        total_count=$((total_count + count))
    done
    
    print_info "Found $total_count agents across ${#team_array[@]} teams"
    echo ""
    
    read -p "Proceed with installation? [Y/n]: " confirm
    if [[ $confirm =~ ^[Nn]$ ]]; then
        print_warning "Installation cancelled"
        pause
        return
    fi
    
    echo ""
    print_info "Registering agents with OpenClaw..."
    echo ""
    
    # Run Python helper to register all agents
    python3 "$PYTHON_HELPER" "$OPENCLAW_CONFIG" "$AGENTS_DIR" "$OPENCLAW_STATE"
    
    echo ""
    pause
}

install_selected_teams() {
    print_header
    print_section "Installing Selected Teams"
    echo ""
    
    if ! check_openclaw; then
        pause
        return
    fi
    
    # Create temp directory for selected agents
    local temp_dir="$AGENTS_DIR/.temp_selected"
    rm -rf "$temp_dir"
    mkdir -p "$temp_dir"
    
    # Copy selected teams to temp
    for team in "${SELECTED_TEAMS[@]}"; do
        cp -r "$AGENTS_DIR/$team" "$temp_dir/"
    done
    
    print_info "Installing ${#SELECTED_TEAMS[@]} team(s)..."
    echo ""
    
    # Run Python helper on temp directory
    python3 "$PYTHON_HELPER" "$OPENCLAW_CONFIG" "$temp_dir" "$OPENCLAW_STATE"
    
    # Cleanup
    rm -rf "$temp_dir"
    
    # Clear selections
    SELECTED_TEAMS=()
    
    echo ""
    pause
}

install_selected_agents() {
    print_header
    print_section "Installing Selected Agents"
    echo ""
    
    if ! check_openclaw; then
        pause
        return
    fi
    
    if [ ${#SELECTED_AGENTS[@]} -eq 0 ]; then
        print_error "No agents selected!"
        pause
        return
    fi
    
    # Create temp directory structure for selected agents
    local temp_dir="$AGENTS_DIR/.temp_selected"
    rm -rf "$temp_dir"
    mkdir -p "$temp_dir"
    
    for full_path in "${SELECTED_AGENTS[@]}"; do
        local team=$(dirname "$full_path")
        local agent=$(basename "$full_path")
        mkdir -p "$temp_dir/$team"
        cp "$AGENTS_DIR/$team/${agent}_SOUL.md" "$temp_dir/$team/"
    done
    
    print_info "Installing ${#SELECTED_AGENTS[@]} agent(s)..."
    echo ""
    
    # Run Python helper on temp directory
    python3 "$PYTHON_HELPER" "$OPENCLAW_CONFIG" "$temp_dir" "$OPENCLAW_STATE"
    
    # Cleanup
    rm -rf "$temp_dir"
    
    # Clear selections
    SELECTED_AGENTS=()
    
    echo ""
    pause
}

# ============================================================================
# MAIN
# ============================================================================

main() {
    # Check if agents directory exists
    if [ ! -d "$AGENTS_DIR" ]; then
        print_error "Agents directory not found: $AGENTS_DIR"
        print_info "Please run this script from the DigitalWorkforce directory"
        exit 1
    fi
    
    # Check for agents
    local agent_count=$(find "$AGENTS_DIR" -name "*_SOUL.md" | wc -l)
    if [ "$agent_count" -eq 0 ]; then
        print_error "No agent files found in $AGENTS_DIR"
        exit 1
    fi
    
    # Show main menu
    show_main_menu
}

# Run main
main
