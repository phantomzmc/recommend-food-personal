#!/bin/bash

# Go Environment Setup Script
echo "Setting up Go environment..."

# Set Go environment variables
export GOROOT=/Users/thanathorn.yu/go
export GOPATH=/Users/thanathorn.yu/go-workspace
export PATH=$GOROOT/bin:$GOPATH/bin:$PATH

# Create GOPATH directories if they don't exist
mkdir -p $GOPATH/{src,bin,pkg}

# Verify Go installation
echo "Go version:"
go version

echo ""
echo "Go environment:"
echo "GOROOT: $GOROOT"
echo "GOPATH: $GOPATH"
echo "Go binary: $(which go)"

echo ""
echo "✅ Go environment setup complete!"
echo ""
echo "To use Go in your current session, run:"
echo "source ./setup-go-env.sh"
echo ""
echo "To make this permanent, add these lines to your ~/.zshrc:"
echo "export GOROOT=/Users/thanathorn.yu/go"
echo "export GOPATH=/Users/thanathorn.yu/go-workspace"
echo "export PATH=\$GOROOT/bin:\$GOPATH/bin:\$PATH"
