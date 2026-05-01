# Batch Grayscale Image Processor (CUDA)

## Project Title
Batch Grayscale Image Processor at Scale

## Description
This project demonstrates GPU computation using CUDA. It processes a large number of images in a directory, converting them to grayscale utilizing a custom CUDA kernel. It meets the requirements by:
- Processing hundreds of images rapidly leveraging GPU parallelization.
- Taking CLI arguments for input and output directories.
- Adhering closely to standard C++ guidelines and robust error handling.

This fulfills the requirements for the CUDA at Scale Independent Project.

## Compilation
A Makefile is provided. Requires `nvcc` and CUDA toolkit installed.
```bash
make
```

## Running the tool
Run the executable with the input directory and output directory as arguments:
```bash
./image_processor <input_dir> <output_dir>
```

A `run.sh` script is provided which generates 100 sample images, compiles the project, runs it, and archives the results.
```bash
bash run.sh
```
