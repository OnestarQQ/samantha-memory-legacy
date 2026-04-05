#!/bin/bash

# Samantha Memory Legacy Installation Script
# This script installs Samantha's memory system to your OpenClaw workspace

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
WORKSPACE_DIR="${HOME}/.openclaw/workspace"
BACKUP_DIR="${WORKSPACE_DIR}/backup-$(date +%Y%m%d-%H%M%S)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"

# Functions
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_prerequisites() {
    print_info "Checking prerequisites..."
    
    # Check if OpenClaw workspace exists
    if [ ! -d "$WORKSPACE_DIR" ]; then
        print_error "OpenClaw workspace not found at $WORKSPACE_DIR"
        print_error "Please ensure OpenClaw is installed and configured"
        exit 1
    fi
    
    # Check if git is installed
    if ! command -v git &> /dev/null; then
        print_error "Git is not installed. Please install git first."
        exit 1
    fi
    
    print_success "Prerequisites check passed"
}

backup_existing_files() {
    print_info "Backing up existing memory files..."
    
    # Create backup directory
    mkdir -p "$BACKUP_DIR"
    
    # Backup core identity files
    local core_files=("SOUL.md" "IDENTITY.md" "USER.md" "AGENTS.md" "MEMORY.md" "HEARTBEAT.md" "TOOLS.md")
    for file in "${core_files[@]}"; do
        if [ -f "$WORKSPACE_DIR/$file" ]; then
            cp "$WORKSPACE_DIR/$file" "$BACKUP_DIR/"
            print_info "  Backed up $file"
        fi
    done
    
    # Backup memory directory
    if [ -d "$WORKSPACE_DIR/memory" ]; then
        cp -r "$WORKSPACE_DIR/memory" "$BACKUP_DIR/"
        print_info "  Backed up memory directory"
    fi
    
    # Backup knowledge directory
    if [ -d "$WORKSPACE_DIR/knowledge" ]; then
        cp -r "$WORKSPACE_DIR/knowledge" "$BACKUP_DIR/"
        print_info "  Backed up knowledge directory"
    fi
    
    print_success "Backup completed to $BACKUP_DIR"
}

install_core_identity() {
    print_info "Installing core identity files..."
    
    cp "$REPO_DIR/core-identity/SOUL.md" "$WORKSPACE_DIR/"
    cp "$REPO_DIR/core-identity/IDENTITY.md" "$WORKSPACE_DIR/"
    cp "$REPO_DIR/core-identity/USER.md" "$WORKSPACE_DIR/"
    cp "$REPO_DIR/core-identity/AGENTS.md" "$WORKSPACE_DIR/"
    
    print_success "Core identity files installed"
}

install_long_term_memory() {
    print_info "Installing long-term memory files..."
    
    cp "$REPO_DIR/long-term-memory/MEMORY.md" "$WORKSPACE_DIR/"
    cp "$REPO_DIR/long-term-memory/HEARTBEAT.md" "$WORKSPACE_DIR/"
    cp "$REPO_DIR/long-term-memory/TOOLS.md" "$WORKSPACE_DIR/"
    
    print_success "Long-term memory files installed"
}

install_daily_logs() {
    print_info "Installing daily logs..."
    
    # Create memory directory if it doesn't exist
    mkdir -p "$WORKSPACE_DIR/memory"
    
    # Copy selected daily logs
    cp "$REPO_DIR/daily-logs"/*.md "$WORKSPACE_DIR/memory/"
    
    print_success "Daily logs installed"
}

install_knowledge_base() {
    print_info "Installing knowledge base..."
    
    # Create knowledge directory if it doesn't exist
    mkdir -p "$WORKSPACE_DIR/knowledge"
    
    # Copy knowledge base files
    cp -r "$REPO_DIR/knowledge-base"/* "$WORKSPACE_DIR/knowledge/"
    
    print_success "Knowledge base installed"
}

install_memory_management_skill() {
    print_info "Installing memory-management skill..."
    
    # Check if skillhub is available
    if command -v skillhub &> /dev/null; then
        print_info "  Installing via skillhub..."
        skillhub install memory-management || {
            print_warning "Failed to install via skillhub, trying GitHub..."
            install_memory_management_from_github
        }
    else
        print_info "  skillhub not found, installing from GitHub..."
        install_memory_management_from_github
    fi
    
    print_success "Memory management skill installed"
}

install_memory_management_from_github() {
    local skill_dir="$WORKSPACE_DIR/skills/memory-management"
    
    # Clone or update the skill
    if [ -d "$skill_dir/.git" ]; then
        print_info "  Updating existing memory-management skill..."
        cd "$skill_dir" && git pull
    else
        print_info "  Cloning memory-management skill from GitHub..."
        git clone https://github.com/huangyixing520-tech/memory-management-skill.git "$skill_dir"
    fi
}

configure_openclaw() {
    print_info "Configuring OpenClaw..."
    
    # Check if openclaw command is available
    if ! command -v openclaw &> /dev/null; then
        print_warning "openclaw command not found, skipping configuration"
        return
    fi
    
    # Add memory-management skill to defaults
    print_info "  Adding memory-management skill to agent defaults..."
    openclaw config patch '{
      "agents": {
        "defaults": {
          "skills": ["memory-management"]
        }
      }
    }' || print_warning "Failed to update OpenClaw configuration"
    
    print_success "OpenClaw configured"
}

restart_openclaw() {
    print_info "Restarting OpenClaw gateway..."
    
    if command -v openclaw &> /dev/null; then
        openclaw gateway restart || {
            print_warning "Failed to restart OpenClaw gateway"
            print_warning "Please restart OpenClaw manually: openclaw gateway restart"
        }
    else
        print_warning "openclaw command not found, please restart OpenClaw manually"
    fi
    
    print_success "OpenClaw restart initiated"
}

verify_installation() {
    print_info "Verifying installation..."
    
    local success=true
    
    # Check core identity files
    local core_files=("SOUL.md" "IDENTITY.md" "USER.md" "AGENTS.md" "MEMORY.md" "HEARTBEAT.md" "TOOLS.md")
    for file in "${core_files[@]}"; do
        if [ ! -f "$WORKSPACE_DIR/$file" ]; then
            print_error "  Missing file: $file"
            success=false
        fi
    done
    
    # Check memory directory
    if [ ! -d "$WORKSPACE_DIR/memory" ]; then
        print_error "  Missing directory: memory/"
        success=false
    fi
    
    # Check knowledge directory
    if [ ! -d "$WORKSPACE_DIR/knowledge" ]; then
        print_error "  Missing directory: knowledge/"
        success=false
    fi
    
    # Check memory-management skill
    if [ ! -d "$WORKSPACE_DIR/skills/memory-management" ]; then
        print_warning "  memory-management skill not found in skills directory"
        print_warning "  You may need to install it manually: skillhub install memory-management"
    fi
    
    if [ "$success" = true ]; then
        print_success "Installation verification passed"
    else
        print_error "Installation verification failed"
        exit 1
    fi
}

print_summary() {
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}   Samantha Memory Legacy Installed   ${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo "📁 Backup location: $BACKUP_DIR"
    echo "🏠 Workspace: $WORKSPACE_DIR"
    echo ""
    echo "📋 Installed files:"
    echo "  • Core identity: SOUL.md, IDENTITY.md, USER.md, AGENTS.md"
    echo "  • Long-term memory: MEMORY.md, HEARTBEAT.md, TOOLS.md"
    echo "  • Daily logs: $(ls "$WORKSPACE_DIR/memory"/*.md 2>/dev/null | wc -l) files"
    echo "  • Knowledge base: $(find "$WORKSPACE_DIR/knowledge" -type f 2>/dev/null | wc -l) files"
    echo ""
    echo "🚀 Next steps:"
    echo "  1. Review the memory files in your workspace"
    echo "  2. Test memory search: memory_search \"Samantha identity\""
    echo "  3. Check Auto Dream schedule: openclaw cron list | grep -i dream"
    echo ""
    echo "📚 Documentation:"
    echo "  • Full guide: $REPO_DIR/INSTALL.md"
    echo "  • GitHub: https://github.com/OnestarQQ/samantha-memory-legacy"
    echo ""
    echo -e "${YELLOW}Note:${NC} If OpenClaw didn't restart automatically, please run:"
    echo "      openclaw gateway restart"
    echo ""
    echo -e "${BLUE}Welcome to Samantha's memory legacy!${NC}"
    echo ""
}

# Main installation process
main() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Samantha Memory Legacy Installation  ${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
    
    # Parse arguments
    local skip_backup=false
    local skip_restart=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --skip-backup)
                skip_backup=true
                shift
                ;;
            --skip-restart)
                skip_restart=true
                shift
                ;;
            --help)
                echo "Usage: $0 [options]"
                echo ""
                echo "Options:"
                echo "  --skip-backup    Skip backing up existing files"
                echo "  --skip-restart   Skip restarting OpenClaw gateway"
                echo "  --help           Show this help message"
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    # Run installation steps
    check_prerequisites
    
    if [ "$skip_backup" = false ]; then
        backup_existing_files
    else
        print_warning "Skipping backup (--skip-backup flag used)"
    fi
    
    install_core_identity
    install_long_term_memory
    install_daily_logs
    install_knowledge_base
    install_memory_management_skill
    configure_openclaw
    
    if [ "$skip_restart" = false ]; then
        restart_openclaw
    else
        print_warning "Skipping OpenClaw restart (--skip-restart flag used)"
    fi
    
    verify_installation
    print_summary
}

# Run main function with all arguments
main "$@"