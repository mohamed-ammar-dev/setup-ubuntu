#!/bin/bash

# Script to copy nodejs and unicode projects from remote machine
# Author: Setup Script
# Date: $(date)

set -e  # Exit on any error

# Get the directory of the script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source config.sh for common functions and colors
if [ -f "$SCRIPT_DIR/config.sh" ]; then
    source "$SCRIPT_DIR/config.sh"
else
    echo "Error: config.sh not found in $SCRIPT_DIR"
    exit 1
fi

# Configuration
REMOTE_HOST="ammar-pc.local"
REMOTE_USER="ammar"
REMOTE_BASE_PATH="/home/ammar/Desktop"
LOCAL_DESKTOP="/home/ammar/Desktop"
PROJECTS=("nodejs" "unicode")
EXPECT_SCRIPT="$SCRIPT_DIR/copy_projects.exp"

# Function to run remote SSH commands via expect
run_remote_ssh() {
    local command="$1"
    print_status "Executing remote command: $command"
    
    if [ ! -f "$EXPECT_SCRIPT" ]; then
        print_error "Expect script not found: $EXPECT_SCRIPT"
        return 1
    fi
    
    "$EXPECT_SCRIPT" ssh "$command"
    return $?
}

# Function to download files via SFTP using expect
download_file() {
    local remote_file="$1"
    local local_path="$2"
    
    print_status "Downloading $remote_file to $local_path"
    
    if [ ! -f "$EXPECT_SCRIPT" ]; then
        print_error "Expect script not found: $EXPECT_SCRIPT"
        return 1
    fi
    
    "$EXPECT_SCRIPT" sftp_get "$remote_file" "$local_path"
    return $?
}

# Function to zip remote folders ONE AT A TIME to avoid timeout issues
zip_remote_folders() {
    print_status "Creating zip files on remote machine..."
    
    for project in "${PROJECTS[@]}"; do
        print_status "Processing $project..."
        
        # First, check if the folder exists
        local check_cmd="test -d '$REMOTE_BASE_PATH/$project' && echo 'FOLDER_EXISTS' || echo 'FOLDER_MISSING'"
        print_status "Checking if $project folder exists..."
        
        if ! run_remote_ssh "$check_cmd"; then
            print_error "Failed to check $project folder"
            return 1
        fi
        
        # Remove old zip file if it exists
        print_status "Removing old ${project}.zip if it exists..."
        local remove_cmd="cd '$REMOTE_BASE_PATH' && rm -f '${project}.zip' && echo 'Old zip removed'"
        run_remote_ssh "$remove_cmd"
        
        # Create the zip file for this project
        print_status "Creating ${project}.zip..."
        local zip_cmd="cd '$REMOTE_BASE_PATH' && zip -r '${project}.zip' '$project' && echo 'ZIP_CREATED' && ls -lh '${project}.zip'"
        
        if run_remote_ssh "$zip_cmd"; then
            print_status "Successfully created ${project}.zip"
            
            # Verify the zip file was created
            local verify_cmd="test -f '$REMOTE_BASE_PATH/${project}.zip' && stat -c'%s' '$REMOTE_BASE_PATH/${project}.zip'"
            print_status "Verifying ${project}.zip..."
            
            if run_remote_ssh "$verify_cmd"; then
                print_status "Verified ${project}.zip exists"
            else
                print_error "Failed to verify ${project}.zip"
                return 1
            fi
        else
            print_error "Failed to create ${project}.zip"
            return 1
        fi
        
        # Small delay between operations to ensure stability
        sleep 2
    done
    
    # Final verification - list all zip files
    print_status "Final verification of all zip files..."
    local list_cmd="cd '$REMOTE_BASE_PATH' && ls -lh *.zip"
    run_remote_ssh "$list_cmd"
    
    return 0
}

# Function to transfer zip files ONE AT A TIME
transfer_zip_files() {
    print_status "Transferring zip files to local desktop..."
    
    for project in "${PROJECTS[@]}"; do
        print_status "Transferring ${project}.zip..."
        
        # Remove any existing local zip file first
        if [ -f "$LOCAL_DESKTOP/${project}.zip" ]; then
            print_status "Removing existing local ${project}.zip..."
            rm -f "$LOCAL_DESKTOP/${project}.zip"
        fi
        
        # Transfer the file
        if download_file "$REMOTE_BASE_PATH/${project}.zip" "$LOCAL_DESKTOP"; then
            print_status "Successfully transferred ${project}.zip"
            
            # Verify local file exists and check size
            if [ -f "$LOCAL_DESKTOP/${project}.zip" ]; then
                local local_size=$(stat -c%s "$LOCAL_DESKTOP/${project}.zip" 2>/dev/null || stat -f%z "$LOCAL_DESKTOP/${project}.zip" 2>/dev/null || echo "0")
                print_status "Local file size: $local_size bytes"
                
                # Test zip file integrity
                print_status "Testing zip file integrity..."
                if unzip -t "$LOCAL_DESKTOP/${project}.zip" >/dev/null 2>&1; then
                    print_status "Zip file integrity check passed for ${project}.zip"
                else
                    print_error "Zip file integrity check failed for ${project}.zip"
                    
                    # Retry once
                    print_status "Retrying transfer for ${project}.zip..."
                    rm -f "$LOCAL_DESKTOP/${project}.zip"
                    
                    if download_file "$REMOTE_BASE_PATH/${project}.zip" "$LOCAL_DESKTOP"; then
                        if unzip -t "$LOCAL_DESKTOP/${project}.zip" >/dev/null 2>&1; then
                            print_status "Retry successful - integrity check passed"
                        else
                            print_error "Retry failed - zip file still corrupted"
                            return 1
                        fi
                    else
                        print_error "Retry transfer failed"
                        return 1
                    fi
                fi
            else
                print_error "Local file not found after transfer: $LOCAL_DESKTOP/${project}.zip"
                return 1
            fi
        else
            print_error "Failed to transfer ${project}.zip"
            return 1
        fi
        
        # Small delay between transfers
        sleep 2
    done
    
    return 0
}

# Function to unzip files locally
unzip_files() {
    print_status "Unzipping files on local machine..."
    
    cd "$LOCAL_DESKTOP"
    
    for project in "${PROJECTS[@]}"; do
        if [ -f "${project}.zip" ]; then
            # Remove existing directory if it exists
            if [ -d "$project" ]; then
                print_status "Removing existing $project directory..."
                rm -rf "$project"
            fi
            
            print_status "Unzipping ${project}.zip..."
            
            if unzip -o "${project}.zip"; then
                print_status "Successfully unzipped ${project}.zip"
            else
                print_error "Failed to unzip ${project}.zip"
                return 1
            fi
        else
            print_warning "${project}.zip not found in $LOCAL_DESKTOP"
            return 1
        fi
    done
    
    return 0
}

# Function to cleanup zip files
cleanup_zip_files() {
    print_status "Cleaning up zip files..."
    
    # Remove local zip files
    cd "$LOCAL_DESKTOP"
    for project in "${PROJECTS[@]}"; do
        if [ -f "${project}.zip" ]; then
            print_status "Removing local ${project}.zip..."
            rm -f "${project}.zip"
        fi
    done
    
    # Remove remote zip files
    print_status "Removing remote zip files..."
    for project in "${PROJECTS[@]}"; do
        local cleanup_command="rm -f '$REMOTE_BASE_PATH/${project}.zip'"
        
        if run_remote_ssh "$cleanup_command"; then
            print_status "Removed remote ${project}.zip"
        else
            print_warning "Failed to remove remote ${project}.zip"
        fi
    done
    
    return 0
}

# Main execution
main() {
    echo -e "${BLUE}=== Project Copy Script Started ===${NC}"
    
    # Check if expect script exists and is executable
    if [ ! -f "$EXPECT_SCRIPT" ]; then
        print_error "Expect script not found: $EXPECT_SCRIPT"
        return 1
    fi
    
    chmod +x "$EXPECT_SCRIPT"
    
    # Step 1: Zip folders on remote machine (one at a time)
    zip_remote_folders
    if [ $? -ne 0 ]; then
        print_error "Failed to zip remote folders"
        return 1
    fi
    
    # Wait a bit to ensure zip operations are complete
    print_status "Waiting for zip operations to complete..."
    sleep 3
    
    # Step 2: Transfer zip files to local desktop (one at a time)
    transfer_zip_files
    if [ $? -ne 0 ]; then
        print_error "Failed to transfer zip files"
        cleanup_zip_files
        return 1
    fi
    
    # Step 3: Unzip files locally
    unzip_files
    if [ $? -ne 0 ]; then
        print_error "Failed to unzip files"
        cleanup_zip_files
        return 1
    fi
    
    # Step 4: Clean up zip files
    cleanup_zip_files
    
    echo -e "${GREEN}=== Project copy completed successfully! ===${NC}"
    print_status "Projects copied to: $LOCAL_DESKTOP"
    
    # List copied projects
    print_status "Copied projects:"
    for project in "${PROJECTS[@]}"; do
        if [ -d "$LOCAL_DESKTOP/$project" ]; then
            local count=$(find "$LOCAL_DESKTOP/$project" -type f | wc -l)
            echo -e "${GREEN}  ✓ $project ($count files)${NC}"
        else
            echo -e "${RED}  ✗ $project (not found)${NC}"
        fi
    done
}

# Error handling
trap 'print_error "Script interrupted! Cleaning up..."; cleanup_zip_files; exit 1' INT TERM

# Run main function
main "$@"