#!/bin/bash

# Multi-Language Dev Container Setup Verification Script
# This script verifies all tools are installed correctly

set -e

echo "=========================================="
echo "Multi-Language Dev Container Verification"
echo "=========================================="
echo ""

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

check_command() {
    if command -v $1 &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1 is installed"
        return 0
    else
        echo -e "${RED}✗${NC} $1 is NOT installed"
        return 1
    fi
}

check_version() {
    echo ""
    echo "--- $1 ---"
    eval $2
    echo ""
}

echo "Checking installed tools..."
echo ""

# C/C++
check_command gcc
check_command g++
check_command clang
check_command cmake
check_command make
check_command gdb

# Rust
check_command rustc
check_command cargo
check_command rustfmt
check_command clippy

# Go
check_command go

# Ruby
check_command ruby
check_command gem
check_command bundle
check_command rails

# .NET
check_command dotnet

# Node.js
check_command node
check_command npm
check_command yarn
check_command pnpm

# Java
check_command java
check_command javac
check_command mvn
check_command gradle

# Python
check_command python
check_command python3
check_command pip3

# Git and other tools
check_command git
check_command docker
check_command curl
check_command wget

echo ""
echo "=========================================="
echo "Version Information"
echo "=========================================="

check_version "GCC" "gcc --version | head -n1"
check_version "G++" "g++ --version | head -n1"
check_version "Clang" "clang --version | head -n1"
check_version "CMake" "cmake --version | head -n1"
check_version "Rust" "rustc --version"
check_version "Cargo" "cargo --version"
check_version "Go" "go version"
check_version "Ruby" "ruby --version"
check_version ".NET" "dotnet --version"
check_version "Node.js" "node --version"
check_version "NPM" "npm --version"
check_version "Java" "java -version 2>&1 | head -n1"
check_version "Python" "python --version"
check_version "Git" "git --version"

echo ""
echo "=========================================="
echo "Environment Variables"
echo "=========================================="
echo "GOROOT: $GOROOT"
echo "GOPATH: $GOPATH"
echo "CARGO_HOME: $CARGO_HOME"
echo "RBENV_ROOT: $RBENV_ROOT"
echo "DOTNET_ROOT: $DOTNET_ROOT"
echo "JAVA_HOME: $JAVA_HOME"
echo ""

echo "=========================================="
echo "Verification Complete!"
echo "=========================================="
echo ""
echo "All tools are installed and ready to use."
echo "You can now start developing with any of the supported languages."
echo ""
echo "Quick Start Commands:"
echo "  Rust:   cargo new myapp && cd myapp && cargo run"
echo "  Go:     go mod init example.com/myapp && go run ."
echo "  Ruby:   rails new myapp && cd myapp && rails server"
echo "  .NET:   dotnet new console -o MyApp && cd MyApp && dotnet run"
echo "  Node:   npm init -y && npm install express"
echo "  Java:   mvn archetype:generate -DarchetypeArtifactId=maven-archetype-quickstart"
echo "  C++:    g++ main.cpp -o main && ./main"
echo ""
