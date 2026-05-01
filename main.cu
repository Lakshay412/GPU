#include <iostream>
#include <vector>
#include <string>
#include <filesystem>
#include <chrono>

#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

#include <cuda_runtime.h>

namespace fs = std::filesystem;

// CUDA kernel to convert image to grayscale
__global__ void GrayscaleKernel(const unsigned char* input, unsigned char* output, int width, int height, int channels) {
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;

    if (x < width && y < height) {
        int idx = (y * width + x) * channels;
        // Simple luminance formula
        unsigned char r = input[idx];
        unsigned char g = input[idx + 1];
        unsigned char b = input[idx + 2];
        unsigned char gray = static_cast<unsigned char>(0.299f * r + 0.587f * g + 0.114f * b);
        
        // Output is 1 channel
        output[y * width + x] = gray;
    }
}

// Check CUDA error
#define CHECK_CUDA(call) \
    do { \
        cudaError_t err = call; \
        if (err != cudaSuccess) { \
            std::cerr << "CUDA Error: " << cudaGetErrorString(err) \
                      << " at " << __FILE__ << ":" << __LINE__ << std::endl; \
            exit(EXIT_FAILURE); \
        } \
    } while (0)

void ProcessImagePair(const std::string& input_path, const std::string& output_path) {
    int width, height, channels;
    unsigned char* host_input = stbi_load(input_path.c_str(), &width, &height, &channels, 3);
    
    if (!host_input) {
        std::cerr << "Failed to load image: " << input_path << std::endl;
        return;
    }

    // Force 3 channels for simplicity
    channels = 3;

    size_t input_size = width * height * channels * sizeof(unsigned char);
    size_t output_size = width * height * 1 * sizeof(unsigned char);

    unsigned char *device_input, *device_output;
    CHECK_CUDA(cudaMalloc(&device_input, input_size));
    CHECK_CUDA(cudaMalloc(&device_output, output_size));

    CHECK_CUDA(cudaMemcpy(device_input, host_input, input_size, cudaMemcpyHostToDevice));

    dim3 block(16, 16);
    dim3 grid((width + block.x - 1) / block.x, (height + block.y - 1) / block.y);

    GrayscaleKernel<<<grid, block>>>(device_input, device_output, width, height, channels);
    CHECK_CUDA(cudaDeviceSynchronize());

    unsigned char* host_output = new unsigned char[width * height];
    CHECK_CUDA(cudaMemcpy(host_output, device_output, output_size, cudaMemcpyDeviceToHost));

    stbi_write_png(output_path.c_str(), width, height, 1, host_output, width);

    stbi_image_free(host_input);
    delete[] host_output;
    CHECK_CUDA(cudaFree(device_input));
    CHECK_CUDA(cudaFree(device_output));
}

int main(int argc, char** argv) {
    if (argc != 3) {
        std::cerr << "Usage: " << argv[0] << " <input_directory> <output_directory>" << std::endl;
        return EXIT_FAILURE;
    }

    std::string input_dir = argv[1];
    std::string output_dir = argv[2];

    if (!fs::exists(output_dir)) {
        fs::create_directories(output_dir);
    }
    
    std::cout << "Starting batch processing from: " << input_dir << " to " << output_dir << std::endl;

    auto start_time = std::chrono::high_resolution_clock::now();
    int count = 0;

    for (const auto& entry : fs::directory_iterator(input_dir)) {
        if (entry.is_regular_file()) {
            std::string ext = entry.path().extension().string();
            // Allow various extensions
            if (ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".ppm") {
                std::string in_path = entry.path().string();
                // Output as PNG always
                std::string orig_name = entry.path().stem().string();
                std::string out_path = output_dir + "/" + orig_name + "_gray.png";
                
                std::cout << "Processing: " << entry.path().filename().string() << std::endl;
                ProcessImagePair(in_path, out_path);
                count++;
            }
        }
    }

    auto end_time = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double> diff = end_time - start_time;

    std::cout << "Processed " << count << " images in " << diff.count() << " seconds." << std::endl;

    return EXIT_SUCCESS;
}
