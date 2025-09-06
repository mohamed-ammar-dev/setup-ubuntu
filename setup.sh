#!/bin/bash
source config.sh

# Master script to run all DBeaver sync scripts in sequence

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}    	Master Script${NC}"
echo -e "${GREEN}========================================${NC}"



# Check if expect is installed
if ! command -v expect &> /dev/null; then
    echo -e "${YELLOW}Installing expect...${NC}"
    sudo apt update && sudo apt install -y expect
    check_success "Expect installation"
fi

run_script "install_apps.sh" "Install Apps"

run_script "copy_ssh.sh" "Copy SSH Secrets Keys"

run_script "copy_dbeaver_cred.sh" "Copy DB Credentials"

run_script "copy_projects.sh" "Copy Projects"


# Final status
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   Master Script Execution Complete${NC}"
echo -e "${GREEN}========================================${NC}"

# Check if both scripts succeeded
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ All scripts executed successfully!${NC}"
else
    echo -e "${YELLOW}⚠️  Some scripts may have encountered issues${NC}"
fi
