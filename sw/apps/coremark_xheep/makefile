
TARGET       = coremark
ARCH         = riscv
PLATFORM     = machine-fpga

# coremark specific options, important
EXTRA_LIBS = -lgcc

# move to makefile.riscv
#EXTRA_CFLAGS += -nostdlib -nostartfiles -ffreestanding


#EXTRA_CFLAGS += -DVALIDATION_RUN=1 -DITERATIONS=10 -DCORE_DEBUG=1 -DMEM_METHOD=2
#EXTRA_CFLAGS += -DPERFORMANCE_RUN=1 -DITERATIONS=10 -DCORE_DEBUG=1
#EXTRA_CFLAGS += -DVALIDATION_RUN=1 -DITERATIONS=3 -DMEM_METHOD=2
EXTRA_CFLAGS += -DPERFORMANCE_RUN=1 -DITERATIONS=1000

#EXTRA_CFLAGS += -DTIMES -DHZ=1 -DNOENUM -Wno-implicit -DDHRY_ITERS=500000
EXTRA_CFLAGS += -fno-builtin-printf -fno-common -falign-functions=4 -fno-inline


EXTRA_CFLAGS+= -DCPU_KHZ=50000

# UART driver
EXTRA_CFLAGS += -DCONFIG_UARTLITE
EXTRA_CFLAGS += -DCONFIG_UARTLITE_BASE=0x92000000

# SPI driver
EXTRA_CFLAGS += -DCONFIG_SPILITE
EXTRA_CFLAGS += -DCONFIG_SPILITE_BASE=0x93000000

SRC_DIR      = ./ 
SRC_DIR     += ../../include
SRC_DIR     += ../../../deps/peripherals/src_c


BASE_ADDRESS  = 0x0
#MEM_SIZE      = 65536

OPT           = 2

#TARGET_PORT ?= COM10
#RUN_PREFIX  := ../run.py -d $(TARGET_PORT) -b 115200 -f 

ENABLE_BIN=yes
ENABLE_LST=yes

MAKE_DIR=../../make
include $(MAKE_DIR)/makefile.exe

