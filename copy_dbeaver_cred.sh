#!/bin/bash
source config.sh

# Script to use the SFTP expect script
# Run this after create_sftp_script.sh

# Local path configuration
LOCAL_BASE_PATH="$HOME/snap/dbeaver-ce/400/.local/share/DBeaverData"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   Using SFTP Expect Script${NC}"
echo -e "${GREEN}========================================${NC}"

# Check if expect script exists
if [ ! -f "sftp_connect.exp" ]; then
    echo -e "${RED}Error: sftp_connect.exp not found!${NC}"
    echo -e "${YELLOW}Please run create_sftp_script.sh first${NC}"
    exit 1
fi

# Check if expect is installed
if ! command -v expect &> /dev/null; then
    echo -e "${YELLOW}Installing expect...${NC}"
    sudo apt update && sudo apt install -y expect
fi

# Remove old temp folder if exists
if [ -d "./workspace6" ]; then
    echo -e "${YELLOW}Cleaning up previous temp folders...${NC}"
    rm -rf ./workspace6
fi

# Download from remote
echo -e "${BLUE}Connecting to remote and downloading workspace6...${NC}"
./copy_dbeaver_cred.exp

# Check if it was downloaded (SFTP downloads to current directory)
if [ -d "./workspace6" ]; then
    echo -e "${GREEN}✓ Downloaded workspace6 successfully${NC}"

    # Remove old local workspace if it exists
    if [ -d "$LOCAL_BASE_PATH/workspace6" ]; then
        echo -e "${YELLOW}Removing existing local workspace6...${NC}"
        rm -rf "$LOCAL_BASE_PATH/workspace6"
    fi

    # Create local directory if it doesn't exist
    mkdir -p "$LOCAL_BASE_PATH"

    # Move to correct location
    echo -e "${BLUE}Moving downloaded workspace to DBeaver path...${NC}"
    mv "./workspace6" "$LOCAL_BASE_PATH/"

    echo -e "\n${GREEN}========================================${NC}"
    echo -e "${GREEN}✅ Workspace sync complete!${NC}"
    echo -e "${YELLOW}➜ Restart DBeaver to apply changes${NC}"
    echo -e "${GREEN}========================================${NC}"
else
    echo -e "${RED}✗ Download failed. workspace6 not found.${NC}"
    echo -e "${YELLOW}Check if the remote path exists${NC}"
fi
