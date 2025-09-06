#!/bin/bash
source config.sh

# Ubuntu Application Installation Script - Complete Setup
# This script installs: VSCode, Postman, Joplin, RedisInsight, DBeaver, Google Chrome,
# Git, Fish Shell, Starship, Docker, Terraform, Minikube, kubectl, nvm with proper Fish support
set -e  # Exit on error

print_status "Starting installation of applications..."
print_status "Updating package lists..."
run_with_sudo apt update

# Ensure snapd is installed
print_status "Ensuring snap is installed..."
run_with_sudo apt install -y snapd

print_status "Installing applications from Ubuntu Store (snap)..."

# 1. Install VSCode (snap)
print_status "Installing Visual Studio Code..."
if ! snap list code &> /dev/null; then
    run_with_sudo snap install code --classic
    print_status "VSCode installed successfully from snap store!"
else
    print_warning "VSCode is already installed"
fi

# 2. Install Postman (snap)
print_status "Installing Postman..."
if ! snap list postman &> /dev/null; then
    run_with_sudo snap install postman
    print_status "Postman installed successfully from snap store!"
else
    print_warning "Postman is already installed"
fi

# 3. Install Joplin (snap)
print_status "Installing Joplin..."
if ! snap list joplin-desktop &> /dev/null; then
    run_with_sudo snap install joplin-desktop
    print_status "Joplin installed successfully from snap store!"
else
    print_warning "Joplin is already installed"
fi

# 4. Install RedisInsight (snap)
print_status "Installing RedisInsight..."
if ! snap list redisinsight &> /dev/null; then
    run_with_sudo snap install redisinsight
    print_status "RedisInsight installed successfully from snap store!"
else
    print_warning "RedisInsight is already installed"
fi

# 5. Install DBeaver (snap)
print_status "Installing DBeaver..."
if ! snap list dbeaver-ce &> /dev/null; then
    run_with_sudo snap install dbeaver-ce
    print_status "DBeaver installed successfully from snap store!"
else
    print_warning "DBeaver is already installed"
fi

# 6. Install Google Chrome from official Google repository
print_status "Installing Google Chrome from official Google repository..."
if ! command -v google-chrome &> /dev/null; then
    cd /tmp
    
    # Download and add Google's signing key
    wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | run_with_sudo gpg --dearmor -o /usr/share/keyrings/google-chrome.gpg
    
    # Add Google Chrome repository
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.gpg] http://dl.google.com/linux/chrome/deb/ stable main" | run_with_sudo tee /etc/apt/sources.list.d/google-chrome.list
    
    # Update package list and install Chrome
    run_with_sudo apt update
    run_with_sudo apt install -y google-chrome-stable
    
    print_status "Google Chrome installed successfully!"
else
    print_warning "Google Chrome is already installed"
fi

# 7. Install Git
print_status "Installing Git..."
if ! command -v git &> /dev/null; then
    run_with_sudo apt install -y git
    print_status "Git installed successfully!"
else
    print_warning "Git is already installed"
fi

# 7.1. Configure Git
print_status "Configuring Git..."
git config --global user.name "Mohamed Ammar"
git config --global user.email "mohamed.ammar.dev@gmail.com"
print_status "Git configured with:"
echo "  • Name: $(git config --global user.name)"
echo "  • Email: $(git config --global user.email)"

# 7.2. Install Fish Shell
print_status "Installing Fish Shell..."
if ! command -v fish &> /dev/null; then
    run_with_sudo apt install -y fish
    print_status "Fish Shell installed successfully!"
else
    print_warning "Fish Shell is already installed"
fi

# 7.3. Install Starship Prompt
print_status "Installing Starship Prompt..."
if ! command -v starship &> /dev/null; then
    curl -sS https://starship.rs/install.sh | sh -s -- --yes
    print_status "Starship Prompt installed successfully!"
else
    print_warning "Starship Prompt is already installed"
fi

# 7.4. Configure Fish Shell with Starship
print_status "Configuring Fish Shell with Starship..."

# Create Fish config directory if it doesn't exist
mkdir -p ~/.config/fish

# Create main Fish configuration
cat > ~/.config/fish/config.fish << 'EOF'
# Fish Shell Configuration

# Initialize Starship prompt
if status is-interactive
    starship init fish | source
end

# Set up useful aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias g='git'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias gs='git status'
alias gd='git diff'
alias gb='git branch'
alias gco='git checkout'
alias dc='docker-compose'
alias k='kubectl'

# Docker aliases
alias dps='docker ps'
alias dpsa='docker ps -a'
alias dimg='docker images'
alias drm='docker rm'
alias drmi='docker rmi'

# Add local bin to PATH if it exists
if test -d $HOME/.local/bin
    set -gx PATH $HOME/.local/bin $PATH
end

# Set default editor (change to 'code' for VSCode if preferred)
set -gx EDITOR nano

# Enable colors in ls
set -gx LS_COLORS 'di=34:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43'

# Fish greeting (set to empty to disable)
set -g fish_greeting ""

# Source nvm configuration if it exists
if test -f ~/.config/fish/nvm_config.fish
    source ~/.config/fish/nvm_config.fish
end
EOF

# Create Starship configuration (FIXED VERSION)
mkdir -p ~/.config
cat > ~/.config/starship.toml << 'EOF'
# Starship configuration
format = """
$username\
$hostname\
$directory\
$git_branch\
$git_status\
$nodejs\
$python\
$docker_context\
$terraform\
$kubernetes\
$line_break\
$character"""

[username]
style_user = "white bold"
style_root = "black bold"
format = "[$user]($style) "
disabled = false
show_always = true

[hostname]
ssh_only = false
format = "on [$hostname](bold red) "
disabled = false

[directory]
style = "blue bold"
truncation_length = 3
truncate_to_repo = true

[git_branch]
symbol = "🌱 "
format = "[$symbol$branch]($style) "
style = "bright-green bold"

[git_status]
format = '([\[$all_status$ahead_behind\]]($style) )'
style = "cyan"
conflicted = "🏳"
ahead = "⇡${count}"
behind = "⇣${count}"
diverged = "⇕⇡${ahead_count}⇣${behind_count}"
untracked = "🤷"
stashed = "📦"
modified = "📝"
staged = '[++\($count\)](green)'
renamed = "👅"
deleted = "🗑"

[nodejs]
symbol = " "
format = "[$symbol($version )]($style)"
style = "green"

[python]
symbol = "🐍 "
format = "[$symbol$pyenv_prefix($version )(\\($virtualenv\\) )]($style)"
style = "yellow"

[docker_context]
symbol = "🐳 "
format = "[$symbol$context]($style) "
style = "blue"

[terraform]
symbol = "💠 "
format = "[$symbol$workspace]($style) "
style = "purple"

[kubernetes]
symbol = "⎈ "
format = "[$symbol$context( \\($namespace\\))]($style) "
disabled = false
style = "cyan"

[character]
success_symbol = "[❯](purple)"
error_symbol = "[❯](red)"
vicmd_symbol = "[❮](green)"

[time]
disabled = true
format = '[$time]($style) '
style = "yellow"
use_12hr = false

[memory_usage]
disabled = true
threshold = 75
format = "[$symbol[$ram_pct]($style) ]($style)"
style = "white"
symbol = "🐏 "

[battery]
full_symbol = "🔋"
charging_symbol = "⚡️"
discharging_symbol = "💀"

[[battery.display]]
threshold = 10
style = "red"

[[battery.display]]
threshold = 30
style = "yellow"
EOF

print_status "Fish Shell configured with Starship!"

# 7.5. Set Fish as default shell
print_status "Setting Fish as default shell..."
# Add fish to /etc/shells if not already there
if ! grep -q "$(which fish)" /etc/shells 2>/dev/null; then
    which fish | run_with_sudo tee -a /etc/shells > /dev/null
fi

# Change default shell to fish
FISH_PATH=$(which fish)
if [ "$SHELL" != "$FISH_PATH" ]; then
    echo "Changing default shell to Fish..."
    echo "You may be prompted for your password to change the default shell."
    chsh -s "$FISH_PATH" || {
        print_warning "Failed to change default shell automatically."
        print_warning "You can change it manually later with: chsh -s $FISH_PATH"
    }
    
    if [ "$SHELL" != "$FISH_PATH" ]; then
        print_warning "Shell change may require a logout/login to take effect."
    fi
else
    print_status "Fish is already set as default shell!"
fi

# 8. Install Docker
print_status "Installing Docker..."
if ! command -v docker &> /dev/null; then
    # Remove any old Docker packages
    run_with_sudo apt remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
    
    # Install prerequisites
    run_with_sudo apt install -y apt-transport-https ca-certificates curl gnupg lsb-release
    
    # Add Docker's official GPG key
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | run_with_sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    
    # Add Docker repository
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | run_with_sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Update package list and install Docker
    run_with_sudo apt update
    run_with_sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    
    # Add current user to docker group
    run_with_sudo usermod -aG docker $USER
    
    print_status "Docker installed successfully!"
    print_warning "Please log out and back in for Docker group permissions to take effect"
else
    print_warning "Docker is already installed"
fi

# 9. Install Terraform
print_status "Installing Terraform..."
if ! command -v terraform &> /dev/null; then
    cd /tmp
    
    # Add HashiCorp GPG key
    wget -O- https://apt.releases.hashicorp.com/gpg | run_with_sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
    
    # Add HashiCorp repository
    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | run_with_sudo tee /etc/apt/sources.list.d/hashicorp.list
    
    # Update package list and install Terraform
    run_with_sudo apt update
    run_with_sudo apt install -y terraform
    
    print_status "Terraform installed successfully!"
else
    print_warning "Terraform is already installed"
fi

# 10. Install Minikube
print_status "Installing Minikube..."
if ! command -v minikube &> /dev/null; then
    cd /tmp
    
    # Download and install Minikube
    curl -Lo minikube https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
    chmod +x minikube
    run_with_sudo mv minikube /usr/local/bin/
    
    print_status "Minikube installed successfully!"
else
    print_warning "Minikube is already installed"
fi

# 11. Install kubectl (Kubernetes CLI)
print_status "Installing kubectl..."
if ! command -v kubectl &> /dev/null; then
    cd /tmp
    
    # Download kubectl
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    
    # Make it executable and move to PATH
    chmod +x kubectl
    run_with_sudo mv kubectl /usr/local/bin/
    
    print_status "kubectl installed successfully!"
else
    print_warning "kubectl is already installed"
fi

# 12. Install nvm (Node Version Manager) with Fish support
print_status "Installing nvm (Node Version Manager)..."
if [ ! -d "$HOME/.nvm" ]; then
    # Download and install nvm
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.3/install.sh | bash
    
    # Source nvm for immediate use (in this session)
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
    
    print_status "nvm installed successfully!"
else
    print_warning "nvm is already installed"
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
fi

# 12.1. Configure nvm for Fish Shell with proper integration
print_status "Configuring nvm for Fish Shell..."

# Install fisher (Fish plugin manager) if Fish is installed
if command -v fish &> /dev/null; then
    print_status "Installing Fisher plugin manager for Fish..."
    fish -c "curl -sL https://git.io/fisher | source && fisher install jorgebucaran/fisher" 2>/dev/null || true
    
    print_status "Installing nvm.fish plugin..."
    fish -c "fisher install jorgebucaran/nvm.fish" 2>/dev/null || true
    
    print_status "Installing bass plugin (for bash utilities in fish)..."
    fish -c "fisher install edc/bass" 2>/dev/null || true
fi

# Create comprehensive nvm configuration for Fish
cat > ~/.config/fish/nvm_config.fish << 'EOF'
# NVM Configuration for Fish Shell

# Method 1: Using nvm.fish (Recommended - if installed via fisher)
# The nvm.fish plugin handles everything automatically if installed

# Method 2: Using bass (Fallback for running bash nvm in fish)
if type -q bass
    function nvm
        bass source ~/.nvm/nvm.sh --no-use ';' nvm $argv
    end
    
    function nvm_use
        bass source ~/.nvm/nvm.sh ';' nvm use $argv
    end
end

# Method 3: Direct Node.js path management (Always available)
# Automatically add default Node version to PATH
if test -d $HOME/.nvm
    # Find default Node version
    set -l default_node_version (bash -c 'source ~/.nvm/nvm.sh && nvm version default' 2>/dev/null)
    if test -n "$default_node_version"
        set -l node_path $HOME/.nvm/versions/node/$default_node_version/bin
        if test -d $node_path
            if not contains $node_path $PATH
                set -gx PATH $node_path $PATH
            end
        end
    end
end

# Helper function to switch Node versions
function node_use
    if test -z $argv[1]
        echo "Usage: node_use <version>"
        echo "Example: node_use 18"
        echo "Example: node_use lts"
        return 1
    end
    
    set -l version $argv[1]
    
    # Handle 'lts' keyword
    if test "$version" = "lts"
        set version (bash -c 'source ~/.nvm/nvm.sh && nvm version lts/*' 2>/dev/null | string trim)
    else if not string match -q "v*" $version
        set version "v$version"
    end
    
    # Get full version
    set -l full_version (bash -c "source ~/.nvm/nvm.sh && nvm version $version" 2>/dev/null | string trim)
    
    if test -z "$full_version" -o "$full_version" = "N/A"
        echo "Version $version not found. Installing..."
        bash -c "source ~/.nvm/nvm.sh && nvm install $version"
        set full_version (bash -c "source ~/.nvm/nvm.sh && nvm version $version" 2>/dev/null | string trim)
    end
    
    set -l node_path $HOME/.nvm/versions/node/$full_version/bin
    
    if test -d $node_path
        # Remove existing Node paths and add new one
        set -l new_path
        for p in $PATH
            if not string match -q "*/.nvm/versions/node/*" $p
                set new_path $new_path $p
            end
        end
        set -gx PATH $node_path $new_path
        echo "Now using Node.js $full_version"
        node --version
    else
        echo "Error: Node.js $version not found"
        return 1
    end
end

# List installed Node versions
function node_list
    if test -d $HOME/.nvm/versions/node
        echo "Installed Node.js versions:"
        for version in $HOME/.nvm/versions/node/*
            set -l v (basename $version)
            set -l current ""
            if string match -q "*$v*" $PATH
                set current " (current)"
            end
            echo "  $v$current"
        end
    else
        echo "No Node.js versions installed"
    end
end

# Install Node version
function node_install
    if test -z $argv[1]
        echo "Usage: node_install <version>"
        return 1
    end
    bash -c "source ~/.nvm/nvm.sh && nvm install $argv[1]"
    node_use $argv[1]
end

# Convenience aliases
alias nls='node_list'
alias nuse='node_use'
alias ninst='node_install'
EOF

# 12.2. Install Node.js LTS if nvm is installed
if [ -d "$HOME/.nvm" ]; then
    print_status "Checking for Node.js installation..."
    
    # Check if any Node version is installed
    if [ ! -d "$HOME/.nvm/versions/node" ] || [ -z "$(ls -A $HOME/.nvm/versions/node 2>/dev/null)" ]; then
        print_status "Installing Node.js LTS version..."
        source "$NVM_DIR/nvm.sh"
        nvm install --lts
        nvm use --lts
        nvm alias default lts/*
        
        print_status "Node.js LTS installed successfully!"
        print_status "Node.js version: $(node --version)"
        print_status "npm version: $(npm --version)"
    else
        print_status "Node.js already installed"
    fi
fi

# Clean up
print_status "Cleaning up..."
run_with_sudo apt autoremove -y
run_with_sudo apt autoclean

print_status "============================================"
print_status "Installation complete!"
print_status "The following applications have been installed:"
echo "  1. Visual Studio Code (snap)"
echo "  2. Postman (snap)"
echo "  3. Joplin (snap)"
echo "  4. RedisInsight (snap)"
echo "  5. DBeaver (snap)"
echo "  6. Google Chrome (official .deb)"
echo "  7. Git (apt)"
echo "  8. Fish Shell (apt) with Fisher plugin manager"
echo "  9. Starship Prompt (curl install)"
echo "  10. Docker (official repository)"
echo "  11. Terraform (HashiCorp repository)"
echo "  12. Minikube (binary install)"
echo "  13. kubectl (binary install)"
echo "  14. nvm & Node.js LTS with Fish support"
print_status "============================================"

# Check installation status
print_status "Verifying installations..."
echo ""
snap list code &> /dev/null && echo "✓ VSCode: $(snap info code | grep installed | awk '{print $2}')" || echo "✗ VSCode: Not found"
snap list postman &> /dev/null && echo "✓ Postman: $(snap info postman | grep installed | awk '{print $2}')" || echo "✗ Postman: Not found"
snap list joplin-desktop &> /dev/null && echo "✓ Joplin: $(snap info joplin-desktop | grep installed | awk '{print $2}')" || echo "✗ Joplin: Not found"
snap list redisinsight &> /dev/null && echo "✓ RedisInsight: $(snap info redisinsight | grep installed | awk '{print $2}')" || echo "✗ RedisInsight: Not found"
snap list dbeaver-ce &> /dev/null && echo "✓ DBeaver: $(snap info dbeaver-ce | grep installed | awk '{print $2}')" || echo "✗ DBeaver: Not found"
command -v google-chrome &> /dev/null && echo "✓ Google Chrome: $(google-chrome --version)" || echo "✗ Google Chrome: Not found"
command -v git &> /dev/null && echo "✓ Git: $(git --version)" || echo "✗ Git: Not found"
command -v fish &> /dev/null && echo "✓ Fish Shell: $(fish --version 2>&1 | head -n1)" || echo "✗ Fish Shell: Not found"
command -v starship &> /dev/null && echo "✓ Starship: $(starship --version 2>&1 | head -n1)" || echo "✗ Starship: Not found"
command -v docker &> /dev/null && echo "✓ Docker: $(docker --version)" || echo "✗ Docker: Not found"
command -v terraform &> /dev/null && echo "✓ Terraform: $(terraform --version | head -n1)" || echo "✗ Terraform: Not found"
command -v minikube &> /dev/null && echo "✓ Minikube: $(minikube version --short 2>&1)" || echo "✗ Minikube: Not found"
command -v kubectl &> /dev/null && echo "✓ kubectl: $(kubectl version --client --short 2>&1 | head -n1)" || echo "✗ kubectl: Not found"
[ -d "$HOME/.nvm" ] && echo "✓ nvm: $(bash -c 'source ~/.nvm/nvm.sh && nvm --version' 2>/dev/null || echo 'installed')" || echo "✗ nvm: Not found"
command -v node &> /dev/null && echo "✓ Node.js: $(node --version)" || echo "✗ Node.js: Not found (will be available in Fish)"
command -v npm &> /dev/null && echo "✓ npm: $(npm --version)" || echo "✗ npm: Not found (will be available in Fish)"
fish -c "type -q fisher" 2>/dev/null && echo "✓ Fisher: installed (Fish plugin manager)" || echo "✗ Fisher: Not found"
fish -c "type -q nvm" 2>/dev/null && echo "✓ nvm.fish: plugin installed" || echo "✗ nvm.fish: Not installed (fallback functions available)"
echo ""

print_status "Application launch commands:"
echo "  • VSCode: code"
echo "  • Postman: postman"
echo "  • Joplin: joplin-desktop"
echo "  • RedisInsight: redisinsight"
echo "  • DBeaver: dbeaver-ce"
echo "  • Google Chrome: google-chrome"
echo "  • Git: git"
echo "  • Fish Shell: fish"
echo "  • Docker: docker"
echo "  • Terraform: terraform"
echo "  • Minikube: minikube"
echo "  • kubectl: kubectl"
echo ""

print_status "Node.js commands in Fish Shell:"
echo "  WITH nvm.fish plugin (if installed):"
echo "    • nvm install <version>  - Install Node version"
echo "    • nvm use <version>      - Switch Node version"
echo "    • nvm list               - List installed versions"
echo ""
echo "  WITH fallback functions (always available):"
echo "    • node_install <version> - Install Node (alias: ninst)"
echo "    • node_use <version>     - Switch Node (alias: nuse)"
echo "    • node_list              - List versions (alias: nls)"
echo ""

print_status "Configuration files created:"
echo "  • ~/.config/fish/config.fish        - Main Fish configuration"
echo "  • ~/.config/fish/nvm_config.fish    - nvm integration for Fish"
echo "  • ~/.config/starship.toml           - Starship prompt theme"
echo "  • ~/.nvm/                           - Node Version Manager"
echo ""

# Test Starship configuration
print_status "Testing configurations..."
if starship print-config &>/dev/null; then
    echo "  ✓ Starship configuration is valid!"
else
    echo "  ✗ Starship configuration has issues - will use defaults"
fi

# Test Node in Fish
if fish -c "source ~/.config/fish/config.fish && node --version" &>/dev/null; then
    echo "  ✓ Node.js is accessible in Fish!"
else
    echo "  ⚠ Node.js will be available after starting Fish"
fi

echo ""
print_warning "IMPORTANT: Please log out and back in for the following to take effect:"
echo "  • Fish as default shell"
echo "  • Docker group permissions"
echo ""
print_status "To start using Fish immediately with Node.js support:"
echo "  fish"
echo ""
echo "Then test Node.js with:"
echo "  node --version"
echo "  npm --version"
echo "  nvm list  (or node_list)"
echo ""
print_status "Setup complete! Enjoy your development environment! 🚀"