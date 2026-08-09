#!/bin/bash
# KIF Mod Manager - Installer (Mac/Linux)

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "============================================"
echo "   KIF Mod Manager - Installer"
echo "============================================"
echo ""
echo "This will install the Mod Manager into your"
echo "KIF Multiplayer game folder."
echo ""
echo "IMPORTANT: Run this script from inside your"
echo "game folder (where Game.exe / Game.rxproj is)."
echo ""

# Check if we're in the right folder
if [ ! -f "Game.exe" ] && [ ! -f "Game.rxproj" ] && [ ! -f "mkxp.conf" ]; then
    echo -e "${RED}[ERROR] Game folder not detected.${NC}"
    echo ""
    echo "Please move this script into your KIF Multiplayer"
    echo "game folder and run it again."
    echo ""
    read -p "Press Enter to exit..."
    exit 1
fi

echo -e "${GREEN}[OK]${NC} Game folder detected."
echo ""

# Check if already installed
if [ -f "Data/Scripts/998_ModManager/001_ModData.rb" ]; then
    echo -e "${YELLOW}[!] Mod Manager is already installed.${NC}"
    echo ""
    read -p "Reinstall/Update? (Y/N): " reinstall
    if [[ ! "$reinstall" =~ ^[Yy]$ ]]; then
        echo "Cancelled."
        exit 0
    fi
    echo ""
fi

# Download
DOWNLOAD_URL="https://github.com/KIF-Mods/mod-manager/raw/main/KIF-ModManager.rar"
TEMP_DIR=$(mktemp -d)
TEMP_FILE="$TEMP_DIR/KIF-ModManager.rar"

echo "============================================"
echo " Step 1: Downloading Mod Manager..."
echo "============================================"
echo ""

if command -v curl &> /dev/null; then
    curl -L -o "$TEMP_FILE" "$DOWNLOAD_URL" 2>&1
elif command -v wget &> /dev/null; then
    wget -O "$TEMP_FILE" "$DOWNLOAD_URL" 2>&1
else
    echo -e "${RED}[ERROR] Neither curl nor wget found.${NC}"
    echo "Install curl: sudo apt install curl"
    rm -rf "$TEMP_DIR"
    read -p "Press Enter to exit..."
    exit 1
fi

if [ ! -f "$TEMP_FILE" ]; then
    echo -e "${RED}[ERROR] Download failed. Check your internet connection.${NC}"
    echo ""
    echo "You can manually download from:"
    echo "  $DOWNLOAD_URL"
    rm -rf "$TEMP_DIR"
    read -p "Press Enter to exit..."
    exit 1
fi

echo -e "${GREEN}[OK]${NC} Downloaded successfully."
echo ""

# Extract
echo "============================================"
echo " Step 2: Extracting files..."
echo "============================================"
echo ""

EXTRACT_DIR="$TEMP_DIR/extracted"
mkdir -p "$EXTRACT_DIR"

if command -v unrar &> /dev/null; then
    echo "Extracting with unrar..."
    unrar x -o+ "$TEMP_FILE" "$EXTRACT_DIR/" > /dev/null 2>&1
elif command -v 7z &> /dev/null; then
    echo "Extracting with 7z..."
    7z x -o"$EXTRACT_DIR" -y "$TEMP_FILE" > /dev/null 2>&1
elif command -v unar &> /dev/null; then
    echo "Extracting with unar..."
    unar -o "$EXTRACT_DIR" "$TEMP_FILE" > /dev/null 2>&1
else
    echo -e "${RED}[ERROR] No RAR extractor found.${NC}"
    echo ""
    echo "Install one of the following:"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "  brew install unar"
        echo "  brew install unrar"
    else
        echo "  sudo apt install unrar"
        echo "  sudo apt install p7zip-full"
    fi
    echo ""
    echo "Or manually extract:"
    echo "  $TEMP_FILE"
    echo "into your game folder."
    read -p "Press Enter to exit..."
    rm -rf "$TEMP_DIR"
    exit 1
fi

# Find the source directory (handle nesting)
SOURCE=""
if [ -d "$EXTRACT_DIR/Data" ]; then
    SOURCE="$EXTRACT_DIR"
elif [ -d "$EXTRACT_DIR/KIF-ModManager/Data" ]; then
    SOURCE="$EXTRACT_DIR/KIF-ModManager"
else
    # Check one level deeper
    for dir in "$EXTRACT_DIR"/*/; do
        if [ -d "$dir/Data" ]; then
            SOURCE="$dir"
            break
        fi
    done
fi

if [ -z "$SOURCE" ]; then
    echo -e "${RED}[ERROR] Extraction failed or unexpected archive structure.${NC}"
    echo "Please manually extract and copy the files."
    rm -rf "$TEMP_DIR"
    read -p "Press Enter to exit..."
    exit 1
fi

echo -e "${GREEN}[OK]${NC} Extracted successfully."
echo ""

# Install
echo "============================================"
echo " Step 3: Installing files..."
echo "============================================"
echo ""

mkdir -p "Data/Scripts/998_ModManager"
mkdir -p "Mods"
mkdir -p "ModDev"

echo "Copying 998_ModManager scripts..."
cp -r "$SOURCE/Data/Scripts/998_ModManager/"* "Data/Scripts/998_ModManager/" 2>/dev/null

echo "Copying Mods bootstrap..."
[ -f "$SOURCE/Mods/000_mod_manager_loader.rb" ] && cp "$SOURCE/Mods/000_mod_manager_loader.rb" "Mods/"
[ -f "$SOURCE/Mods/.mod_browser_enabled" ] && cp "$SOURCE/Mods/.mod_browser_enabled" "Mods/"

echo "Copying ModDev tools..."
[ -f "$SOURCE/ModDev/publish_mod.bat" ] && cp "$SOURCE/ModDev/publish_mod.bat" "ModDev/"
[ -f "$SOURCE/ModDev/publish_mod.sh" ] && cp "$SOURCE/ModDev/publish_mod.sh" "ModDev/" && chmod +x "ModDev/publish_mod.sh"
[ -f "$SOURCE/ModDev/install_multiplayer.bat" ] && cp "$SOURCE/ModDev/install_multiplayer.bat" "ModDev/"
[ -f "$SOURCE/ModDev/install_multiplayer.sh" ] && cp "$SOURCE/ModDev/install_multiplayer.sh" "ModDev/" && chmod +x "ModDev/install_multiplayer.sh"
[ -f "$SOURCE/ModDev/delete_mod.bat" ] && cp "$SOURCE/ModDev/delete_mod.bat" "ModDev/"
[ -f "$SOURCE/ModDev/delete_mod.sh" ] && cp "$SOURCE/ModDev/delete_mod.sh" "ModDev/" && chmod +x "ModDev/delete_mod.sh"
[ -f "$SOURCE/ModDev/install_npt.bat" ] && cp "$SOURCE/ModDev/install_npt.bat" "ModDev/"
[ -f "$SOURCE/ModDev/install_npt.sh" ] && cp "$SOURCE/ModDev/install_npt.sh" "ModDev/" && chmod +x "ModDev/install_npt.sh"

# Cleanup
echo "Cleaning up..."
rm -rf "$TEMP_DIR"

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN} SUCCESS! Mod Manager installed!${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo "What was installed:"
echo "  - Data/Scripts/998_ModManager/  (core scripts)"
echo "  - Mods/000_mod_manager_loader.rb  (bootstrap)"
echo "  - Mods/.mod_browser_enabled  (enables Mod Browser)"
echo "  - ModDev/publish_mod.bat  (mod publisher)"
echo "  - ModDev/publish_mod.sh  (mod publisher for Mac/Linux)"
echo "  - ModDev/install_multiplayer.bat  (MP installer)"
echo "  - ModDev/install_multiplayer.sh  (MP installer for Mac/Linux)"
echo "  - ModDev/delete_mod.bat  (repo mod deleter)"
echo "  - ModDev/delete_mod.sh  (repo mod deleter for Mac/Linux)"
echo ""
echo "Launch the game and look for \"Mod Manager\""
echo "on the title screen!"
echo ""
read -p "Press Enter to exit..."
exit 0