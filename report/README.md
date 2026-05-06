# Hybrid IDS Platform - LaTeX Report

This directory contains the complete LaTeX documentation for the Hybrid Intrusion Detection System Platform.

## Files Structure

```
report/
├── README.md                      # This file
├── main.tex                       # Main report (Chapters 1-5)
├── chapters_6-9.tex              # Testing, Operations, Security chapters
├── conclusion_appendices.tex     # Conclusion and appendices
├── complete_report.tex           # Complete standalone document
└── Makefile                      # Build automation
```

## Report Contents

### Main Report (main.tex)
- **Chapter 1: Introduction** - Overview, objectives, and scope
- **Chapter 2: System Architecture** - Detailed architecture with diagrams
- **Chapter 3: Technology Stack** - Technologies and tools used
- **Chapter 4: Implementation** - Deployment procedures
- **Chapter 5: Detection Rules** - Custom rules and signatures

### Additional Chapters (chapters_6-9.tex)
- **Chapter 6: Testing and Validation** - Comprehensive test results
- **Chapter 7: Operations and Maintenance** - Operational procedures
- **Chapter 8: Security Considerations** - Security analysis and compliance
- **Chapter 9: Conclusion** - Summary and future work

### Appendices (conclusion_appendices.tex)
- Configuration files
- Testing scripts
- Command reference
- Troubleshooting guide
- Glossary
- References

## Prerequisites

### Linux (Ubuntu/Debian)
```bash
sudo apt-get update
sudo apt-get install texlive-full texlive-latex-extra texlive-science
```

### macOS
```bash
brew install --cask mactex
```

### Windows
Download and install [MiKTeX](https://miktex.org/download) or [TeX Live](https://www.tug.org/texlive/)

## Building the Report

### Option 1: Using pdflatex (Recommended)

```bash
# Compile the main report (Chapters 1-5)
cd report/
pdflatex main.tex
pdflatex main.tex  # Run twice for proper references

# For complete report with all chapters
pdflatex complete_report.tex
pdflatex complete_report.tex
```

### Option 2: Using latexmk (Automated)

```bash
# Main report
latexmk -pdf main.tex

# Complete report
latexmk -pdf complete_report.tex

# Clean auxiliary files
latexmk -c
```

### Option 3: Using the Makefile

```bash
# Build main report
make main

# Build complete report
make complete

# Build all
make all

# Clean auxiliary files
make clean

# Clean everything including PDFs
make distclean
```

## Output Files

After successful compilation:
- `main.pdf` - Main report (Chapters 1-5) with architecture
- `complete_report.pdf` - Complete report with all chapters and appendices

## Report Statistics

- **Total Pages:** ~100-120 pages
- **Chapters:** 9 main chapters
- **Appendices:** 4 appendices
- **Figures:** 15+ architecture diagrams
- **Tables:** 20+ data tables
- **Code Listings:** 30+ configuration and script examples

## Features

### Architecture Diagrams
- High-level system architecture
- Network topology
- Data flow diagrams
- Component interaction diagrams
- Three-layer simplified architecture
- Security event pipeline
- Incident response workflow

### Comprehensive Documentation
- Step-by-step deployment guide
- Complete configuration examples
- Testing procedures and results
- Operational procedures
- Troubleshooting guide
- Command reference

### Professional Formatting
- Color-coded chapters and sections
- Syntax-highlighted code listings
- Professional tables and figures
- Hyperlinked table of contents
- Cross-references
- Bibliography

## Customization

### Colors
Edit the color definitions in the preamble:
```latex
\definecolor{primaryblue}{RGB}{0,102,204}
\definecolor{secondarygreen}{RGB}{0,153,76}
\definecolor{accentorange}{RGB}{255,102,0}
```

### Page Layout
Adjust geometry settings:
```latex
\geometry{
    a4paper,
    left=2.5cm,
    right=2.5cm,
    top=3cm,
    bottom=3cm
}
```

### Fonts
Change document font:
```latex
\usepackage{times}      % Times New Roman
\usepackage{palatino}   % Palatino
\usepackage{helvet}     # Helvetica
```

## Troubleshooting

### Missing Packages Error
```bash
# Ubuntu/Debian
sudo apt-get install texlive-latex-extra texlive-science

# Or install missing package individually
sudo apt-get install texlive-<package-name>
```

### TikZ Diagram Errors
Ensure TikZ libraries are installed:
```bash
sudo apt-get install texlive-pictures
```

### Bibliography Not Working
Run bibtex manually:
```bash
pdflatex main.tex
bibtex main
pdflatex main.tex
pdflatex main.tex
```

### Out of Memory
Increase TeX memory limits:
```bash
# Edit texmf.cnf or add to document:
\pdfminorversion=4
\pdfobjcompresslevel=0
```

## Online Compilation

If you don't want to install LaTeX locally, use:

### Overleaf
1. Go to [Overleaf.com](https://www.overleaf.com)
2. Create new project
3. Upload all `.tex` files
4. Set `main.tex` or `complete_report.tex` as main document
5. Click "Recompile"

### Other Online Options
- [ShareLaTeX](https://www.sharelatex.com)
- [Papeeria](https://papeeria.com)
- [CoCalc](https://cocalc.com)

## Export Options

### HTML Version
```bash
# Using tex4ht
htlatex main.tex

# Using pandoc
pandoc main.tex -o main.html
```

### Word Document
```bash
# Using pandoc
pandoc main.tex -o main.docx
```

### Presentation Slides
Extract key points for Beamer presentation:
```bash
# Create presentation.tex with Beamer class
\documentclass{beamer}
```

## Version Information

- **LaTeX Engine:** pdfLaTeX or XeLaTeX
- **Document Class:** report
- **Main Packages:** tikz, hyperref, listings, booktabs
- **Minimum TeX Version:** TeX Live 2020 or later

## Contributing

To add content:
1. Edit appropriate `.tex` file
2. Follow existing formatting conventions
3. Rebuild and verify output
4. Update this README if structure changes

## Support

For issues with:
- **Report Content:** Review project documentation
- **LaTeX Compilation:** Check TeX distribution installation
- **Diagrams:** Verify TikZ library installation
- **Formatting:** Refer to LaTeX documentation

## License

This documentation is part of the Hybrid IDS Platform project.

## Acknowledgments

LaTeX template inspired by professional academic and technical report formats.

---

**Last Updated:** January 2026
**Version:** 1.0
