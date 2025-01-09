# Name of the Container image
IMAGE_NAME = autounattendbuilder

# Path to the Autounattend.xml file directory (local directory for files)
INPUT_DIR = ./input

# Directory to save the generated image
OUTPUT_DIR = ./output

# Path to the output img
OUTPUT_ISO = $(OUTPUT_DIR)/autounattend.img

# Build the Container image
build:
	podman build -t $(IMAGE_NAME) .

# Run the Container container to create the autounattend img
run:
	mkdir -p ${INPUT_DIR} $(OUTPUT_DIR)
	podman run --rm -v $(INPUT_DIR):/autounattendbuilder/input:Z -v $(OUTPUT_DIR):/autounattendbuilder/output:Z $(IMAGE_NAME)

runinter:
	mkdir -p ${INPUT_DIR} $(OUTPUT_DIR)
	podman run -it --rm -v $(INPUT_DIR):/autounattendbuilder/input:Z -v $(OUTPUT_DIR):/autounattendbuilder/output:Z --entrypoint /bin/bash $(IMAGE_NAME)

# Clean up any previous image (if it exists)
clean:
	@echo "Cleaning up previous ISO files..."
	rm -f $(OUTPUT_ISO)
	@echo "Cleanup complete."

