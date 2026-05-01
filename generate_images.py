import os
import random

def main():
    os.makedirs('input_images', exist_ok=True)
    width = 128
    height = 128
    print("Generating 100 sample images...")
    for i in range(100):
        with open(f'input_images/img_{i:03d}.ppm', 'wb') as f:
            f.write(f"P6\n{width} {height}\n255\n".encode('ascii'))
            f.write(os.urandom(width * height * 3))
    print("Generation complete.")

if __name__ == "__main__":
    main()
