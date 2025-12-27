#!/bin/bash
# MuPDF wrapper script with custom configuration
# This script allows you to customize mupdf startup options

# Default configuration values
MUPDF_RESOLUTION="${MUPDF_RESOLUTION:-96}"      # DPI (72, 96, 120, 144, etc.)
MUPDF_ANTIALIAS="${MUPDF_ANTIALIAS:-8}"        # Anti-aliasing quality (0-8, 8=best)
MUPDF_TINT="${MUPDF_TINT:-FFFAF0}"             # Page tint color (hex RRGGBB)
MUPDF_INVERT="${MUPDF_INVERT:-0}"              # Invert colors (0=off, 1=on)

# Build command with options
CMD="/usr/lib/mupdf/mupdf-x11"

# Add resolution option
if [ -n "$MUPDF_RESOLUTION" ]; then
    CMD="$CMD -r $MUPDF_RESOLUTION"
fi

# Add anti-aliasing option
if [ -n "$MUPDF_ANTIALIAS" ]; then
    CMD="$CMD -A $MUPDF_ANTIALIAS"
fi

# Add tint color option
if [ -n "$MUPDF_TINT" ]; then
    CMD="$CMD -C $MUPDF_TINT"
fi

# Add invert colors option
if [ "$MUPDF_INVERT" = "1" ]; then
    CMD="$CMD -I"
fi

# Pass through all arguments (file paths, page numbers, etc.)
CMD="$CMD $@"

# Execute mupdf
exec $CMD




