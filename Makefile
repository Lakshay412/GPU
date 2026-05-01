CXX = /opt/cuda/bin/nvcc
CXXFLAGS = -O3 -std=c++17

TARGET = image_processor
SRC = main.cu

all: $(TARGET)

$(TARGET): $(SRC)
	$(CXX) $(CXXFLAGS) -o $(TARGET) $(SRC)

clean:
	rm -f $(TARGET)
