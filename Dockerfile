FROM ubuntu:24.04

# Install dependencies
RUN apt-get update && apt-get install -y \
    gdisk \
    dosfstools \
    mtools \
    dos2unix \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create working directory
WORKDIR /autounattendbuilder

# Create the autounattendable files directory
RUN mkdir -p /autounattendbuilder/input /autounattendbuilder/output

# Copy the build script into the container
COPY autounattendbuilder.sh /autounattendbuilder/

# Set the entrypoint to the build script
ENTRYPOINT ["/bin/bash", "/autounattendbuilder/autounattendbuilder.sh"]
