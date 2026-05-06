#!/bin/bash

# Quick build script for Hybrid IDS Platform Report
# This script compiles all LaTeX documents

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored messages
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if pdflatex is installed
check_latex() {
    if ! command -v pdflatex &> /dev/null; then
        print_error "pdflatex not found!"
        echo "Please install LaTeX:"
        echo "  Ubuntu/Debian: sudo apt-get install texlive-full"
        echo "  macOS: brew install --cask mactex"
        exit 1
    fi
    print_success "LaTeX installation found"
}

# Build a document
build_document() {
    local doc=$1
    local name=$2
    
    print_info "Building ${name}..."
    
    # First pass
    pdflatex -interaction=nonstopmode -halt-on-error "${doc}.tex" > /dev/null 2>&1
    
    # Second pass for references
    pdflatex -interaction=nonstopmode -halt-on-error "${doc}.tex" > /dev/null 2>&1
    
    if [ -f "${doc}.pdf" ]; then
        print_success "${name} built successfully: ${doc}.pdf"
        return 0
    else
        print_error "Failed to build ${name}"
        return 1
    fi
}

# Clean auxiliary files
clean_files() {
    print_info "Cleaning auxiliary files..."
    rm -f *.aux *.log *.out *.toc *.lof *.lot *.fls *.fdb_latexmk *.synctex.gz
    rm -f *.bbl *.blg *.idx *.ind *.ilg
    print_success "Clean complete"
}

# Main script
main() {
    echo ""
    echo "================================================"
    echo "  Hybrid IDS Platform - Report Builder"
    echo "================================================"
    echo ""
    
    # Check prerequisites
    check_latex
    
    # Get into report directory
    cd "$(dirname "$0")"
    
    echo ""
    print_info "Select build option:"
    echo "  1) Build main report (Chapters 1-5)"
    echo "  2) Build complete report (all chapters)"
    echo "  3) Build architecture diagrams only"
    echo "  4) Build all documents"
    echo "  5) Clean auxiliary files"
    echo "  6) Clean all (including PDFs)"
    echo ""
    read -p "Enter choice [1-6]: " choice
    
    case $choice in
        1)
            build_document "main" "Main Report"
            ;;
        2)
            build_document "complete_report" "Complete Report"
            ;;
        3)
            build_document "architecture_diagrams" "Architecture Diagrams"
            ;;
        4)
            echo ""
            build_document "main" "Main Report"
            echo ""
            build_document "complete_report" "Complete Report"
            echo ""
            build_document "architecture_diagrams" "Architecture Diagrams"
            ;;
        5)
            clean_files
            ;;
        6)
            clean_files
            print_info "Removing PDFs..."
            rm -f *.pdf
            print_success "All files removed"
            ;;
        *)
            print_error "Invalid choice"
            exit 1
            ;;
    esac
    
    echo ""
    print_success "Build process completed!"
    
    # Show generated PDFs
    if ls *.pdf 1> /dev/null 2>&1; then
        echo ""
        print_info "Generated PDF files:"
        ls -lh *.pdf | awk '{print "  - " $9 " (" $5 ")"}'
    fi
    
    echo ""
}

# Run main function
main "$@"
