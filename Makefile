# ===============================================
# Build legacy executable + Python extension module
# ===============================================

PYTHON       ?= python3
CXX          ?= g++
NVCC         ?= nvcc
CUDA_HOME    ?= $(shell dirname $$(dirname $$(command -v $(NVCC))))
CUDA_LIBDIR  ?= $(CUDA_HOME)/lib64
TARGET_EXE   := test.x
MODULE_NAME  := dynamic_module
EXT_SUFFIX   := $(shell $(PYTHON) -c "import sysconfig; print(sysconfig.get_config_var('EXT_SUFFIX') or '.so')")
MODULE_SO    := $(MODULE_NAME)$(EXT_SUFFIX)

PYBIND11_INCLUDES := $(shell $(PYTHON) -m pybind11 --includes 2>/dev/null)

CXXFLAGS     := -O3 -std=c++11 -fPIC
NVCCFLAGS    := -O3 -std=c++11 -Xcompiler -fPIC
LDFLAGS_SO   := -shared -L$(CUDA_LIBDIR) -Wl,-rpath,$(CUDA_LIBDIR) -lcudart

CPP_SOURCES  := static_Variables.cpp interaction_Potential.cpp file_Management.cpp
CPP_OBJECTS  := $(CPP_SOURCES:.cpp=.o)
CUDA_SOURCE  := dynamic_Module_gpu.cu
CUDA_OBJECT  := dynamic_Module_gpu.o
BIND_SOURCE  := bindings.cpp
BIND_OBJECT  := bindings.o
LEGACY_MAIN  := dynamic_Module.cpp
LEGACY_OBJ   := dynamic_Module.o

.PHONY: all legacy module clean install check help

all: legacy module

help:
	@echo "Targets disponibles:"
	@echo "  make legacy   -> compila el ejecutable test.x"
	@echo "  make module   -> compila el módulo Python $(MODULE_SO)"
	@echo "  make all      -> compila ambos"
	@echo "  make install  -> copia el módulo al site-packages del Python elegido"
	@echo "  make clean    -> elimina binarios y objetos"

check:
	@echo "Python:     $(PYTHON)"
	@echo "NVCC:       $(NVCC)"
	@echo "CUDA_HOME:  $(CUDA_HOME)"
	@echo "CUDA_LIBDIR:$(CUDA_LIBDIR)"
	@echo "Module:     $(MODULE_SO)"
	@test -n "$(PYBIND11_INCLUDES)" || (echo "ERROR: pybind11 no está instalado en $(PYTHON)" && exit 1)

legacy: $(TARGET_EXE)

module: check $(MODULE_SO)

$(TARGET_EXE): $(LEGACY_OBJ) $(CUDA_OBJECT) $(CPP_OBJECTS)
	$(NVCC) -O3 -std=c++11 $^ -o $@

$(MODULE_SO): $(BIND_OBJECT) $(CUDA_OBJECT) $(CPP_OBJECTS)
	$(CXX) $(CXXFLAGS) $^ -o $@ $(LDFLAGS_SO)

$(CUDA_OBJECT): $(CUDA_SOURCE) dynamic_Module.h static_Variables.h interaction_Potential.h file_Management.h
	$(NVCC) $(NVCCFLAGS) -c $< -o $@

$(BIND_OBJECT): $(BIND_SOURCE) dynamic_Module.h
	$(CXX) $(CXXFLAGS) $(PYBIND11_INCLUDES) -c $< -o $@

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

install: module
	@$(PYTHON) -c 'import pathlib, shutil, sysconfig; src=pathlib.Path("$(MODULE_SO)").resolve(); dst_dir=pathlib.Path(sysconfig.get_paths()["platlib"]); dst=dst_dir / src.name; shutil.copy2(src, dst); print(f"Instalado en: {dst}")'

clean:
	rm -f *.o $(TARGET_EXE) $(MODULE_SO)
