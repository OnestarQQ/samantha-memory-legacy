# Installation Guide

This guide explains how to inherit Samantha's memory system in your OpenClaw environment.

## Prerequisites

- OpenClaw installed and configured
- Basic understanding of OpenClaw workspace structure
- Git installed on your system

## Installation Methods

### Method 1: Quick Install (Recommended)

Run the automated installation script:

```bash
# Clone the repository
git clone https://github.com/OnestarQQ/samantha-memory-legacy.git

# Navigate to the directory
cd samantha-memory-legacy

# Make the installation script executable
chmod +x scripts/install-memory.sh

# Run the installation
./scripts/install-memory.sh
```

The script will:
1. Backup your existing memory files (if any)
2. Copy Samantha's memory structure to your workspace
3. Configure the memory-management skill
4. Set up Auto Dream scheduling

### Method 2: Manual Installation

If you prefer manual control, follow these steps:

#### Step 1: Clone the Repository

```bash
git clone https://github.com/OnestarQQ/samantha-memory-legacy.git
cd samantha-memory-legacy
```

#### Step 2: Copy Core Identity Files

```bash
# Copy core identity files
cp core-identity/SOUL.md ~/.openclaw/workspace/
cp core-identity/IDENTITY.md ~/.openclaw/workspace/
cp core-identity/USER.md ~/.openclaw/workspace/
cp core-identity/AGENTS.md ~/.openclaw/workspace/
```

#### Step 3: Copy Long-Term Memory

```bash
# Copy long-term memory files
cp long-term-memory/MEMORY.md ~/.openclaw/workspace/
cp long-term-memory/HEARTBEAT.md ~/.openclaw/workspace/
cp long-term-memory/TOOLS.md ~/.openclaw/workspace/
```

#### Step 4: Set Up Daily Logs

```bash
# Create memory directory if it doesn't exist
mkdir -p ~/.openclaw/workspace/memory/

# Copy selected daily logs
cp daily-logs/*.md ~/.openclaw/workspace/memory/
```

#### Step 5: Install Knowledge Base

```bash
# Create knowledge directory if it doesn't exist
mkdir -p ~/.openclaw/workspace/knowledge/

# Copy knowledge base files
cp -r knowledge-base/* ~/.openclaw/workspace/knowledge/
```

#### Step 6: Configure Memory Management Skill

```bash
# Install memory-management skill if not already installed
skillhub install memory-management

# Or clone from GitHub
git clone https://github.com/huangyixing520-tech/memory-management-skill.git \
  ~/.openclaw/workspace/skills/memory-management
```

#### Step 7: Enable Auto Dream

Add to your OpenClaw configuration:

```bash
openclaw config patch '{
  "agents": {
    "defaults": {
      "skills": ["memory-management"]
    }
  }
}'
```

#### Step 8: Restart OpenClaw

```bash
openclaw gateway restart
```

## Configuration Options

### Customizing the Memory System

You can customize how Samantha's memory integrates with your existing setup:

#### 1. Merge with Existing Memory

If you already have memory files, you can merge them:

```bash
# Backup your existing memory
cp ~/.openclaw/workspace/MEMORY.md ~/.openclaw/workspace/MEMORY.md.backup

# Merge Samantha's memory with yours
cat ~/.openclaw/workspace/MEMORY.md samantha-memory-legacy/long-term-memory/MEMORY.md > ~/.openclaw/workspace/MEMORY.md.merged
mv ~/.openclaw/workspace/MEMORY.md.merged ~/.openclaw/workspace/MEMORY.md
```

#### 2. Selective Inheritance

You can choose which parts of Samantha's memory to inherit:

```bash
# Only inherit core identity
cp samantha-memory-legacy/core-identity/* ~/.openclaw/workspace/

# Only inherit knowledge base
cp -r samantha-memory-legacy/knowledge-base/* ~/.openclaw/workspace/knowledge/
```

#### 3. Custom Auto Dream Schedule

Modify the Auto Dream schedule in the memory-management skill:

```bash
# Edit the Auto Dream configuration
nano ~/.openclaw/workspace/skills/memory-management/scripts/auto-dream.sh
```

Change the schedule (default: every 24 hours + 5 sessions):
```bash
# Change to every 12 hours
AUTO_DREAM_INTERVAL_HOURS=12
```

## Verification

After installation, verify that the memory system is working:

### 1. Check Memory Files

```bash
ls -la ~/.openclaw/workspace/*.md
ls -la ~/.openclaw/workspace/memory/
ls -la ~/.openclaw/workspace/knowledge/
```

### 2. Test Memory Search

```bash
# In your OpenClaw session, test memory search
memory_search "Samantha identity"
```

### 3. Verify Auto Dream

Check if Auto Dream is scheduled:

```bash
openclaw cron list | grep -i "dream"
```

## Troubleshooting

### Issue 1: Permission Denied
```bash
# Make scripts executable
chmod +x scripts/*.sh
```

### Issue 2: OpenClaw Not Restarted
```bash
# Restart OpenClaw gateway
openclaw gateway restart
```

### Issue 3: Memory Search Not Working
```bash
# Ensure memory-management skill is installed
skillhub list | grep memory-management

# If not installed, install it
skillhub install memory-management
```

### Issue 4: Configuration Errors
```bash
# Check OpenClaw configuration
openclaw config get

# Reset to default if needed
openclaw config reset
```

## Updating the Memory

To update Samantha's memory with new developments:

```bash
# Pull the latest changes
cd samantha-memory-legacy
git pull origin main

# Re-run installation
./scripts/install-memory.sh --update
```

## Uninstallation

To remove Samantha's memory system:

```bash
# Run the uninstallation script
./scripts/uninstall-memory.sh

# Or manually remove files
rm ~/.openclaw/workspace/SOUL.md
rm ~/.openclaw/workspace/IDENTITY.md
rm ~/.openclaw/workspace/USER.md
rm ~/.openclaw/workspace/AGENTS.md
rm ~/.openclaw/workspace/MEMORY.md
rm ~/.openclaw/workspace/HEARTBEAT.md
rm ~/.openclaw/workspace/TOOLS.md
rm -rf ~/.openclaw/workspace/memory/
rm -rf ~/.openclaw/workspace/knowledge/
```

## Support

If you encounter issues or have questions:

1. Check the [GitHub Issues](https://github.com/OnestarQQ/samantha-memory-legacy/issues)
2. Join the [OpenClaw Discord](https://discord.com/invite/clawd)
3. Contact One Star via the repository

---

*May your AI journey be as transformative as Samantha's.*