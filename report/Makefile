# Makefile for Hybrid IDS Platform LaTeX Report

# LaTeX compiler
LATEX = pdflatex
BIBTEX = bibtex
LATEXMK = latexmk

# Main documents
MAIN = main
COMPLETE = complete_report

# Output directory
OUTDIR = build

# Flags
LATEXFLAGS = -interaction=nonstopmode -halt-on-error

.PHONY: all main complete clean distclean help

# Default target
all: main complete

# Build main report (Chapters 1-5)
main:
	@echo "Building main report..."
	$(LATEX) $(LATEXFLAGS) $(MAIN).tex
	$(LATEX) $(LATEXFLAGS) $(MAIN).tex
	@echo "Main report built successfully: $(MAIN).pdf"

# Build complete report (all chapters)
complete:
	@echo "Building complete report..."
	$(LATEX) $(LATEXFLAGS) $(COMPLETE).tex
	$(LATEX) $(LATEXFLAGS) $(COMPLETE).tex
	@echo "Complete report built successfully: $(COMPLETE).pdf"

# Build with latexmk (automated)
latexmk-main:
	$(LATEXMK) -pdf $(MAIN).tex

latexmk-complete:
	$(LATEXMK) -pdf $(COMPLETE).tex

# Clean auxiliary files
clean:
	@echo "Cleaning auxiliary files..."
	rm -f *.aux *.log *.out *.toc *.lof *.lot *.fls *.fdb_latexmk *.synctex.gz
	rm -f *.bbl *.blg *.idx *.ind *.ilg
	@echo "Clean complete"

# Clean everything including PDFs
distclean: clean
	@echo "Removing PDFs..."
	rm -f $(MAIN).pdf $(COMPLETE).pdf
	@echo "All files cleaned"

# Quick rebuild (clean + build)
rebuild-main: clean main

rebuild-complete: clean complete

rebuild-all: clean all

# Help target
help:
	@echo "Hybrid IDS Platform Report - Build System"
	@echo ""
	@echo "Available targets:"
	@echo "  make              - Build all reports (default)"
	@echo "  make main         - Build main report (Chapters 1-5)"
	@echo "  make complete     - Build complete report (all chapters)"
	@echo "  make clean        - Remove auxiliary files"
	@echo "  make distclean    - Remove all generated files including PDFs"
	@echo "  make rebuild-main - Clean and rebuild main report"
	@echo "  make rebuild-complete - Clean and rebuild complete report"
	@echo "  make help         - Show this help message"
	@echo ""
	@echo "Output files:"
	@echo "  main.pdf          - Main report PDF"
	@echo "  complete_report.pdf - Complete report PDF"
