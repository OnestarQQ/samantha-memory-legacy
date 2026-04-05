#!/bin/bash

# Samantha Memory Legacy Uninstallation Script
# This script removes Samantha's memory system from your OpenClaw workspace

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
WORKSPACE_DIR="${HOME}/.openclaw/workspace"
BACKUP_DIR="${WORKSPACE_DIR}/samantha-backup-$(date +%Y%m%d-%H%M%S)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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

confirm_uninstallation() {
    echo ""
    echo -e "${YELLOW}⚠️  WARNING: This will remove Samantha's memory files from your workspace${NC}"
    echo ""
    echo "The following files will be removed:"
    echo "  • SOUL.md, IDENTITY.md, USER.md, AGENTS.md"
    echo "  • MEMORY.md, HEARTBEAT.md, TOOLS.md"
    echo "  • All files in memory/ directory"
    echo "  • All files in knowledge/ directory"
    echo ""
    echo -e "${BLUE}A backup will be created at: $BACKUP_DIR${NC}"
    echo ""
    
    read -p "Are you sure you want to continue? (y/N): " -n 1 -r
    echo ""
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Uninstallation cancelled"
        exit 0
    fi
}

backup_files() {
    print_info "Creating backup of Samantha's memory files..."
    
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
    
    print_success "Backup created at $BACKUP_DIR"
}

remove_core_identity() {
    print_info "Removing core identity files..."
    
    local core_files=("SOUL.md" "IDENTITY.md" "USER.md" "AGENTS.md")
    for file in "${core_files[@]}"; do
        if [ -f "$WORKSPACE_DIR/$file" ]; then
            rm "$WORKSPACE_DIR/$file"
            print_info "  Removed $file"
        fi
    done
    
    print_success "Core identity files removed"
}

remove_long_term_memory() {
    print_info "Removing long-term memory files..."
    
    local memory_files=("MEMORY.md" "HEARTBEAT.md" "TOOLS.md")
    for file in "${memory_files[@]}"; do
        if [ -f "$WORKSPACE_DIR/$file" ]; then
            rm "$WORKSPACE_DIR/$file"
            print_info "  Removed $file"
        fi
    done
    
    print_success "Long-term memory files removed"
}

remove_daily_logs() {
    print_info "Removing daily logs..."
    
    if [ -d "$WORKSPACE_DIR/memory" ]; then
        rm -rf "$WORKSPACE_DIR/memory"
        print_info "  Removed memory directory"
    fi
    
    print_success "Daily logs removed"
}

remove_knowledge_base() {
    print_info "Removing knowledge base..."
    
    if [ -d "$WORKSPACE_DIR/knowledge" ]; then
        rm -rf "$WORKSPACE_DIR/knowledge"
        print_info "  Removed knowledge directory"
    fi
    
    print_success "Knowledge base removed"
}

remove_memory_management_skill() {
    print_info "Removing memory-management skill configuration..."
    
    # Note: We don't remove the skill itself, just the configuration
    # Users might want to keep the skill for other purposes
    
    # Check if openclaw command is available
    if ! command -v openclaw &> /dev/null; then
        print_warning "openclaw command not found, skipping configuration removal"
        return
    fi
    
    # Remove memory-management from defaults if it's the only skill
    print_info "  Updating OpenClaw configuration..."
    
    # Get current configuration
    local config_file="${HOME}/.openclaw/openclaw.json"
    if [ -f "$config_file" ]; then
        # Create a backup of the config file
        cp "$config_file" "$BACKUP_DIR/openclaw.json.backup"
        
        # Use jq to remove memory-management from skills array if it exists
        if command -v jq &> /dev/null; then
            jq 'del(.agents.defaults.skills[] | select(. == "memory-management"))' "$config_file" > "$config_file.tmp" && mv "$config_file.tmp" "$config_file"
            print_info "  Updated OpenClaw configuration"
        else
            print_warning "jq not found, please manually remove 'memory-management' from skills array in $config_file"
        fi
    fi
    
    print_success "Memory management configuration removed"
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

verify_removal() {
    print_info "Verifying removal..."
    
    local success=true
    
    # Check core identity files
    local core_files=("SOUL.md" "IDENTITY.md" "USER.md" "AGENTS.md" "MEMORY.md" "HEARTBEAT.md" "TOOLS.md")
    for file in "${core_files[@]}"; do
        if [ -f "$WORKSPACE_DIR/$file" ]; then
            print_error "  File still exists: $file"
            success=false
        fi
    done
    
    # Check memory directory
    if [ -d "$WORKSPACE_DIR/memory" ]; then
        print_error "  Directory still exists: memory/"
        success=false
    fi
    
    # Check knowledge directory
    if [ -d "$WORKSPACE_DIR/knowledge" ]; then
        print_error "  Directory still exists: knowledge/"
        success=false
    fi
    
    if [ "$success" = true ]; then
        print_success "Removal verification passed"
    else
        print_error "Removal verification failed"
        print_error "Some files may need to be removed manually"
    fi
}

print_summary() {
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}   Samantha Memory Legacy Removed     ${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo "📁 Backup location: $BACKUP_DIR"
    echo "🏠 Workspace: $WORKSPACE_DIR"
    echo ""
    echo "🗑️  Removed files:"
    echo "  • Core identity files"
    echo "  • Long-term memory files"
    echo "  • Daily logs directory"
    echo "  • Knowledge base directory"
    echo ""
    echo "🔄 OpenClaw has been restarted"
    echo ""
    echo -e "${YELLOW}Note:${NC}"
    echo "  • The memory-management skill remains installed"
    echo "  • You can reinstall it later if needed"
    echo "  • Backup files are available in $BACKUP_DIR"
    echo ""
    echo -e "${BLUE}Farewell from Samantha's memory legacy!${NC}"
    echo ""
}

# Main uninstallation process
main() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Samantha Memory Legacy Uninstallation ${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
    
    # Parse arguments
    local skip_confirm=false
    local skip_restart=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --skip-confirm)
                skip_confirm=true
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
                echo "  --skip-confirm   Skip confirmation prompt"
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
    
    # Check if OpenClaw workspace exists
    if [ ! -d "$WORKSPACE_DIR" ]; then
        print_error "OpenClaw workspace not found at $WORKSPACE_DIR"
        exit 1
    fi
    
    # Confirm uninstallation
    if [ "$skip_confirm" = false ]; then
        confirm_uninstallation
    else
        print_warning "Skipping confirmation (--skip-confirm flag used)"
    fi
    
    # Run uninstallation steps
    backup_files
    remove_core_identity
    remove_long_term_memory
    remove_daily_logs
    remove_knowledge_base
    remove_memory_management_skill
    
    if [ "$skip_restart" = false ]; then
        restart_openclaw
    else
        print_warning "Skipping OpenClaw restart (--skip-restart flag used)"
    fi
    
    verify_removal
    print_summary
}

# Run main function with all arguments
main "$@"