# Native outputs are isolated by architecture; checked-in prebuilts are updated
# only by an explicit update script.

UNAME_S := $(shell uname -s)
BUILD_DIRECTORY ?= build/$(if $(ARCH),$(ARCH),native)
MACOSX_DEPLOYMENT_TARGET ?= 12.0
ifeq ($(UNAME_S),Darwin)
  EXTENSION := .dylib
  # Apple clang does not support -static-libgcc / -static-libstdc++ the same way GCC does;
  # using -fvisibility=hidden by default and exporting only the DLL_EXPORT-marked symbols.
  ARCH_FLAG := $(if $(ARCH),-arch $(ARCH),)
  CXXFLAGS := -O3 -fvisibility=hidden $(ARCH_FLAG) -mmacosx-version-min=$(MACOSX_DEPLOYMENT_TARGET)
  LDFLAGS := -dynamiclib $(ARCH_FLAG) -mmacosx-version-min=$(MACOSX_DEPLOYMENT_TARGET) -Wl,-install_name,@rpath/libQoirLib.dylib
else
  EXTENSION := .so
  CXXFLAGS := -O3 -fPIC -static-libgcc -fvisibility=hidden -static-libstdc++
  LDFLAGS := -shared
endif

OUTPUT := $(BUILD_DIRECTORY)/libQoirLib$(EXTENSION)

.PHONY: all library clean
all: library
library: $(OUTPUT)

$(OUTPUT): QoirLib.cpp QoirLib.h makefile
	@mkdir -p "$(@D)"
	$(CXX) $(CXXFLAGS) $(LDFLAGS) QoirLib.cpp -o "$@"

clean:
	rm -f "$(OUTPUT)"
