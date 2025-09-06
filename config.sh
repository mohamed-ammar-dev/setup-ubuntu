GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

run_script() {
    local script_name="$1"
    local description="$2"
    shift 2  # Remove the first two arguments
    
    echo -e "${BLUE}Running: $description...${NC}"
    
    if [ -f "$script_name" ]; then
        if [ -x "$script_name" ]; then
            ./"$script_name" "$@"  # Pass all remaining arguments
            check_success "$description"
        else
            echo -e "${YELLOW}Making $script_name executable...${NC}"
            chmod +x "$script_name"
            ./"$script_name" "$@"  # Pass all remaining arguments
            check_success "$description"
        fi
    else
        echo -e "${RED}Error: $script_name not found!${NC}"
        return 1
    fi
}

# Function to check if a command succeeded
check_success() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Success: $1${NC}"
        echo -e "${GREEN}----------------------------------------${NC}"
        return 0
    else
        echo -e "${RED}✗ Failed: $1${NC}"
        echo -e "${GREEN}----------------------------------------${NC}"
        return 1
    fi
}

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Function to run commands with sudo when needed
run_with_sudo() {
    if [ "$EUID" -ne 0 ]; then
        sudo "$@"
    else
        "$@"
    fi
}
