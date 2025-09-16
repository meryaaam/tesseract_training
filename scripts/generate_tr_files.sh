#!/bin/bash

mkdir -p tr

# Loop through all images
for img in input/*.tif; do
    base=$(basename "$img" .tif)

    # Check if corresponding box file exists
    if [[ -f "boxes/$base.box" ]]; then
        echo "Processing $img with boxes/$base.box"

        # Run tesseract box.train
        tesseract "$img" "tr/$base" batch.nochop box.train

        if [[ $? -ne 0 ]]; then
            echo "Error processing $img"
        fi
    else
        echo "Box file boxes/$base.box not found, skipping..."
    fi
done

echo "Done generating .tr files!"
