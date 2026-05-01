#!/bin/bash
set -e

echo "Setting up project..."

# 1. Compile the tool
echo "Compiling..."
make clean
make

# 2. Generate sample images
echo "Generating images..."
python3 generate_images.py

# 3. Create output directory
mkdir -p output_images

# 4. Run the code
echo "Running GPU processing..."
./image_processor input_images output_images > run_log.txt
cat run_log.txt

# 5. Package evidence
echo "Archiving results..."
zip -r evidence.zip output_images input_images/img_000.ppm run_log.txt README.md Makefile main.cu run.sh > /dev/null

echo "Evidence zipped in evidence.zip!"
echo "You can extract the zip file to see processed images and logs."
