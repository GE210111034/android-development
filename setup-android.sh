#!/bin/bash

# Updated Android Development Setup Script for Local Linux Environment
# Based on old GitPod Dockerfile, updated for latest tools and local installation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting Android Development Environment Setup${NC}"

# Update package list
echo -e "${YELLOW}Updating package list...${NC}"
sudo apt-get update

# Install SDKMAN for Java version management
echo -e "${YELLOW}Installing SDKMAN...${NC}"
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"

# Install OpenJDK 17 via SDKMAN
# For latest Java versions, visit: https://sdkman.io/jdks
echo -e "${YELLOW}Installing OpenJDK 17 via SDKMAN...${NC}"
sdk install java 17.0.17-tem 

# Set JAVA_HOME
export JAVA_HOME=$(sdk home java 17.0.17-tem)
echo "export JAVA_HOME=$JAVA_HOME" >> ~/.bashrc
echo 'export PATH=$JAVA_HOME/bin:$PATH' >> ~/.bashrc

# Add SDKMAN to bashrc
echo 'source "$HOME/.sdkman/bin/sdkman-init.sh"' >> ~/.bashrc

# Set ANDROID_HOME
export ANDROID_HOME=$HOME/Android/Sdk
echo "export ANDROID_HOME=$ANDROID_HOME" >> ~/.bashrc
echo 'export PATH=$ANDROID_HOME/tools:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH' >> ~/.bashrc

# Create Android SDK directory
mkdir -p $ANDROID_HOME/cmdline-tools
rm -rf $ANDROID_HOME/cmdline-tools/latest

# Download and install latest Android Command Line Tools
# For latest command line tools, visit: https://developer.android.com/studio#command-line-tools-only
echo -e "${YELLOW}Downloading Android Command Line Tools...${NC}"
wget -q https://dl.google.com/android/repository/commandlinetools-linux-14742923_latest.zip -O commandlinetools.zip

echo -e "${YELLOW}Extracting Android Command Line Tools...${NC}"
unzip -q -o commandlinetools.zip -d $ANDROID_HOME/cmdline-tools/
mkdir -p $ANDROID_HOME/cmdline-tools/latest
mv $ANDROID_HOME/cmdline-tools/cmdline-tools/bin $ANDROID_HOME/cmdline-tools/latest/
mv $ANDROID_HOME/cmdline-tools/cmdline-tools/lib $ANDROID_HOME/cmdline-tools/latest/
rm -rf $ANDROID_HOME/cmdline-tools/cmdline-tools
rm -f commandlinetools.zip

# Accept licenses and install Android SDK components
# For latest platform and build-tools versions, visit: https://developer.android.com/studio/releases/platforms
echo -e "${YELLOW}Installing Android SDK components...${NC}"
yes | $ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager --licenses
yes | $ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager "platform-tools" "platforms;android-35" "build-tools;35.0.0"

# Install additional dependencies for Android development (optional)
# if error occur try install these
# echo -e "${YELLOW}Installing additional dependencies...${NC}"
# sudo apt-get install -y \
#     libc6:i386 \
#     libncurses5:i386 \
#     libstdc++6:i386 \
#     lib32z1 \
#     libbz2-1.0:i386

# Reload bashrc
source ~/.bashrc

echo -e "${GREEN}Android Development Environment Setup Complete!${NC}"
echo -e "${YELLOW}Please restart your terminal or run 'source ~/.bashrc' to apply environment changes.${NC}"
echo -e "${YELLOW}You can now compile Expo Android apps using the installed tools.${NC}"