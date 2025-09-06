#!/bin/bash

# App Icon Generator Script for Sports Tracker
# Usage: ./generate_app_icons.sh path/to/your-icon.svg

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <path-to-svg-file>"
    echo "Example: $0 ~/Downloads/sportscourt.fill.svg"
    exit 1
fi

SVG_FILE="$1"
OUTPUT_DIR="/Users/michaelv/dev/projects/sports-tracker/SportsTracker/Assets.xcassets/AppIcon.appiconset"

if [ ! -f "$SVG_FILE" ]; then
    echo "Error: SVG file not found at $SVG_FILE"
    exit 1
fi

echo "🎨 Generating app icons from $SVG_FILE..."

# Create temporary directory
TEMP_DIR=$(mktemp -d)
echo "Using temp directory: $TEMP_DIR"

# Function to convert SVG to PNG at specific size
convert_svg_to_png() {
    local size=$1
    local filename=$2
    
    echo "  Generating ${filename} (${size}x${size})"
    
    # Convert SVG to PNG using qlmanage and sips
    qlmanage -t -s $size -o "$TEMP_DIR" "$SVG_FILE" > /dev/null 2>&1
    
    # Find the generated file (qlmanage creates files with .png.png extension)
    GENERATED_FILE=$(find "$TEMP_DIR" -name "*.svg.png" | head -1)
    
    if [ -f "$GENERATED_FILE" ]; then
        # Resize to exact dimensions and copy to output
        sips -z $size $size "$GENERATED_FILE" --out "$OUTPUT_DIR/$filename" > /dev/null 2>&1
        if [ $? -eq 0 ]; then
            echo "  ✅ Created $filename"
        else
            echo "  ❌ Failed to create $filename"
        fi
    else
        echo "  ❌ Failed to generate $filename"
    fi
    
    # Clean up temp files
    rm -f "$TEMP_DIR"/*.png > /dev/null 2>&1
}

# Generate all required icon sizes based on Contents.json
echo "📱 iPhone Icons:"
convert_svg_to_png 40 "40 2.png"       # 20x20@2x
convert_svg_to_png 60 "60.png"         # 20x20@3x  
convert_svg_to_png 58 "58 1.png"       # 29x29@2x
convert_svg_to_png 87 "87.png"         # 29x29@3x
convert_svg_to_png 80 "80 1.png"       # 40x40@2x
convert_svg_to_png 120 "120 1.png"     # 40x40@3x
convert_svg_to_png 120 "120.png"       # 60x60@2x
convert_svg_to_png 180 "180.png"       # 60x60@3x

echo "📱 iPad Icons:"
convert_svg_to_png 20 "20.png"         # 20x20@1x
convert_svg_to_png 40 "40 1.png"       # 20x20@2x
convert_svg_to_png 29 "29.png"         # 29x29@1x
convert_svg_to_png 58 "58.png"         # 29x29@2x
convert_svg_to_png 40 "40.png"         # 40x40@1x
convert_svg_to_png 80 "80.png"         # 40x40@2x
convert_svg_to_png 76 "76.png"         # 76x76@1x
convert_svg_to_png 152 "152.png"       # 76x76@2x
convert_svg_to_png 167 "167.png"       # 83.5x83.5@2x

echo "🏪 App Store Icon:"
convert_svg_to_png 1024 "1024.png"     # 1024x1024@1x

# Clean up
rm -rf "$TEMP_DIR"

echo ""
echo "🎉 App icon generation complete!"
echo "📁 Icons saved to: $OUTPUT_DIR"
echo ""
echo "Next steps:"
echo "1. Build your project: xcodebuild -scheme SportsTracker clean build"
echo "2. Install on your device"
echo "3. Your app should now have an icon! 📱✨"