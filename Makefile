# Makefile portabile per Hyland Point 3D (Raylib / C++17)
# Utilizzo:
#   make TARGET=windows   (MinGW-w64 su Windows)
#   make TARGET=linux     (Desktop Linux OpenGL 3.3)
#   make TARGET=rpi5      (Raspberry Pi 5 / Batocera ARM64 OpenGL ES 3.1 - DRM)

TARGET ?= linux
CXX ?= g++
CXXFLAGS := -std=c++17 -O2 -Wall -Wextra -Wno-missing-field-initializers -Iinclude
SRCS := src/main.cpp src/world.cpp src/player.cpp src/crafting.cpp src/phone_ui.cpp src/npc_ai.cpp src/save.cpp
OBJS := $(SRCS:.cpp=.o)

ifeq ($(TARGET),windows)
    BIN := hyland_point.exe
    LDFLAGS := -lraylib -lopengl32 -lgdi32 -lwinmm -static-libgcc -static-libstdc++ -Wl,-Bstatic -lwinpthread -Wl,-Bdynamic
else ifeq ($(TARGET),rpi5)
    BIN := hyland_point
    CXXFLAGS += -DGRAPHICS_API_OPENGL_ES3 -DPLATFORM_DRM -march=armv8.2-a+crypto -mtune=cortex-a76
    LDFLAGS := -lraylib -lGLESv2 -lEGL -ldrm -lgbm -lpthread -ldl -lrt -lm
else
    BIN := hyland_point
    LDFLAGS := -lraylib -lGL -lm -lpthread -ldl -lrt -lX11
endif

.PHONY: all clean

all: $(BIN)

$(BIN): $(OBJS)
	$(CXX) $(OBJS) -o $@ $(LDFLAGS)

src/%.o: src/%.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	rm -f $(OBJS) hyland_point hyland_point.exe
