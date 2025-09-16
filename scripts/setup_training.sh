#!/bin/bash
# setup_training.sh

# Create directory structure
mkdir -p tesseract_training
cd tesseract_training
mkdir -p {ground_truth,train,output,scripts,test_images}

echo "Directory structure created:"
echo "tesseract_training/"
echo "├── ground_truth/     # Put your corrected text here"
echo "├── train/           # Training files will be generated here"
echo "├── output/          # Final trained model will be here"
echo "├── scripts/         # Put your training scripts here"
echo "└── test_images/     # Put your document images here"

# Create sample training text file
cat > ground_truth/training_text.txt << 'EOF'
الجمهورية الجزائرية الديمقراطية الشعبية
وزارة السكن والعمران والمدينة
ANEP 2516028089
LE MEDIATEUR MAGHREBIN
ETB/TCE/GTPH
... (your full corrected text here)
EOF

echo "Sample training text created at: ground_truth/training_text.txt"
echo "Please replace with your actual corrected text!"