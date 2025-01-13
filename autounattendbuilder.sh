#!/bin/bash

set -e

BASE_DIR="/autounattendbuilder"
INPUT_DIR="$BASE_DIR/input"
AUTOUNATTEND_XML="$INPUT_DIR/Autounattend.xml"
DISKCONFIG_VBS="$INPUT_DIR/diskconfig.vbs"
OUTPUT_DIR="$BASE_DIR/output"
OUTPUT_FILE="$OUTPUT_DIR/autounattend.img"

if [[ ! -f "$AUTOUNATTEND_XML" ]]; then
    echo "Error: autounattend file not found at $AUTOUNATTEND_XML."
    exit 1
fi

# Create an empty disk image file
echo "Creating a 64M image file: $OUTPUT_FILE..."
truncate -s 64M "$OUTPUT_FILE"

# Create a GPT partition table and a single FAT32 partition
echo "Creating GPT partition table and FAT32 partition..."
sgdisk --new=1:2048:0 --typecode=1:0700 --change-name=1:"WINAUTO" "$OUTPUT_FILE"
START_SECTOR=$(sgdisk -i=1 "$OUTPUT_FILE" | grep 'First sector' | awk '{print $3}')
echo "START_SECTOR=$START_SECTOR"
OFFSET=$((START_SECTOR * 512))
echo "OFFSET=$OFFSET"

if [[ -z "$OFFSET" ]]; then
    echo "Error: Failed to calculate partition offset."
    exit 1
fi

# Format the partition as FAT32
echo "Formatting the partition as FAT32..."
mkfs.vfat --offset=$((OFFSET / 512)) -F 32 -n WINAUTO "$OUTPUT_FILE"

unix2dos "$AUTOUNATTEND_XML"
unix2dos "$DISKCONFIG_VBS"

# Copy autounattend file to the FAT32 partition
echo "Copying autounattend file to the image file..."
mcopy -v -i "$OUTPUT_FILE"@@$OFFSET -s $INPUT_DIR/* ::/

echo "Autounattend image created successfully at $OUTPUT_FILE."

