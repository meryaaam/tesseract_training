#!/bin/bash
set -e

# === Paths ===
BASE_LANG=ara
SECOND_LANG=fra
COMBINED_LANG="ara_fra"

INPUT_DIR="input"
TESSDATA_DIR="tessdata"
OUTPUT_DIR="output"

mkdir -p "$OUTPUT_DIR" "$TESSDATA_DIR"

# === 1. Download base models if missing ===
for lang in $BASE_LANG $SECOND_LANG; do
  if [ ! -f "$TESSDATA_DIR/$lang.traineddata" ]; then
    echo "Downloading $lang.traineddata..."
    wget -P "$TESSDATA_DIR" "https://github.com/tesseract-ocr/tessdata_best/raw/main/$lang.traineddata"
  fi
done

# === 2. Extract .lstm from Arabic base ===
echo "Extracting LSTM from $BASE_LANG..."
combine_tessdata -u "$TESSDATA_DIR/$BASE_LANG.traineddata" "$OUTPUT_DIR/$BASE_LANG"

# === 3. Generate .lstmf training files ===
echo "Generating .lstmf files..."
for img in "$INPUT_DIR"/*.tif; do
  [ -e "$img" ] || continue
  base="${img%.*}"
  echo "Processing $img..."
  tesseract "$img" "$base" --psm 6 lstm.train
done

# === 4. Create training list ===
echo "Creating training list..."
ls "$INPUT_DIR"/*.lstmf > "$OUTPUT_DIR/all-lstmf.txt"

# === 5. Fine-tune Arabic ===
echo "Starting fine-tuning Arabic..."
lstmtraining \
  --continue_from "$OUTPUT_DIR/$BASE_LANG.lstm" \
  --model_output "$OUTPUT_DIR/${BASE_LANG}_finetune" \
  --traineddata "$TESSDATA_DIR/$BASE_LANG.traineddata" \
  --train_listfile "$OUTPUT_DIR/all-lstmf.txt" \
  --max_iterations 5000

# === 6. Produce fine-tuned Arabic .traineddata ===
echo "Finalizing Arabic fine-tuned model..."
lstmtraining \
  --stop_training \
  --continue_from "$OUTPUT_DIR/${BASE_LANG}_finetune_checkpoint" \
  --traineddata "$TESSDATA_DIR/$BASE_LANG.traineddata" \
  --model_output "$OUTPUT_DIR/${BASE_LANG}_finetune.traineddata"

# === 7. Merge Arabic + French into bilingual model ===
echo "Merging Arabic + French into one bilingual model..."
combine_lang_model \
  --input_dir "$OUTPUT_DIR" \
  --lang "$BASE_LANG+$SECOND_LANG" \
  --output_dir "$OUTPUT_DIR/bilingual" \
  --traineddata_dir "$TESSDATA_DIR"

echo "✅ Done! Bilingual model saved in $OUTPUT_DIR/bilingual/${BASE_LANG}+${SECOND_LANG}.traineddata"
