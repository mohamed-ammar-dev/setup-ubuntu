#!/bin/bash
source config.sh

# Script to use the SSH copy expect script
# Run this after create_ssh_script.sh

# Local path configuration
LOCAL_SSH_PATH="$HOME/.ssh"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   Using SSH Copy Expect Script${NC}"
echo -e "${GREEN}========================================${NC}"

# Check if expect is installed
if ! command -v expect &> /dev/null; then
    echo -e "${YELLOW}Installing expect...${NC}"
    sudo apt update && sudo apt install -y expect
fi

# Remove old temp .ssh folder if exists
if [ -d "./.ssh" ]; then
    echo -e "${YELLOW}Cleaning up previous .ssh folder...${NC}"
    rm -rf ./.ssh
fi

# Copy from remote
echo -e "${BLUE}Connecting to remote and copying .ssh folder...${NC}"
./copy_ssh.exp

# Check if .ssh folder was downloaded
if [ -d "./.ssh" ]; then
    echo -e "${GREEN}✓ Downloaded .ssh folder successfully${NC}"

    # Remove old local .ssh folder if it exists
    if [ -d "$LOCAL_SSH_PATH" ]; then
        echo -e "${YELLOW}Removing existing local .ssh folder...${NC}"
        rm -rf "$LOCAL_SSH_PATH"
    fi

    # Create local .ssh directory if it doesn't exist
    mkdir -p "$(dirname "$LOCAL_SSH_PATH")"

    # Move to correct location
    echo -e "${BLUE}Moving .ssh folder to correct path...${NC}"
    mv "./.ssh" "$LOCAL_SSH_PATH"

    # Set proper permissions
    echo -e "${BLUE}Setting proper permissions for .ssh folder...${NC}"
    chmod 700 "$LOCAL_SSH_PATH"
    chmod 600 "$LOCAL_SSH_PATH"/*
    chmod 644 "$LOCAL_SSH_PATH"/*.pub 2>/dev/null || true
    
    # Fix permissions for known_hosts and config files if they exist
    [ -f "$LOCAL_SSH_PATH/known_hosts" ] && chmod 644 "$LOCAL_SSH_PATH/known_hosts"
    [ -f "$LOCAL_SSH_PATH/config" ] && chmod 600 "$LOCAL_SSH_PATH/config"

    echo -e "${GREEN}✓ Permissions set successfully${NC}"

    echo -e "\n${GREEN}========================================${NC}"
    echo -e "${GREEN}✅ SSH folder copy complete!${NC}"
    echo -e "${YELLOW}➜ SSH folder location: $LOCAL_SSH_PATH${NC}"
    echo -e "${YELLOW}➜ Permissions set to secure values${NC}"
    echo -e "${GREEN}========================================${NC}"

    # Show folder structure and permissions
    echo -e "${BLUE}Final folder structure:${NC}"
    ls -la "$LOCAL_SSH_PATH/"
    
else
    echo -e "${RED}✗ Copy failed. .ssh folder not found.${NC}"
    echo -e "${YELLOW}Check if the remote .ssh folder exists${NC}"
fi
