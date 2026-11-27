#
#
# Author: Teunis van Beelen, Xael South
#
# Copyright (C) 2005 - 2023 Teunis van Beelen
# Copyright (C) 2024 - 2024 Xael South
#
# Email: teuniz@protonmail.com
#        xael.south@yandex.com
#

BUILD_TYPE ?= Release

# Cross-compile for Windows from Linux or WSL with mingw-w64, e.g.:
#   make CROSS_COMPILE=x86_64-w64-mingw32-
#   make CROSS_COMPILE=i686-w64-mingw32-
# Run "make clean" when switching between native and cross builds, the
# object files are not compatible.
CROSS_COMPILE ?=
CC = $(CROSS_COMPILE)gcc
CFLAGS ?= -Wall -Wextra -Wshadow -Wformat-nonliteral -Wformat-security -Wtype-limits
CPPFLAGS ?=
LDFLAGS ?= -L./

ifeq ($(BUILD_TYPE),Debug)
CFLAGS += -O0 -ggdb3
CPPFLAGS += -DDEBUG
else ifeq ($(BUILD_TYPE),Release)
CFLAGS += -O2
CPPFLAGS += -DNDEBUG
LDFLAGS += -s
else
$(error Unknown BUILD_TYPE, must be either "Debug" or "Release")
endif

# Treat any mingw-targeting compiler as a Windows build, even when
# cross-compiling from Linux where $(OS) is not Windows_NT.
ifeq ($(findstring mingw,$(shell $(CC) -dumpmachine 2>/dev/null)),mingw)
WINDOWS_TARGET := 1
else ifeq ($(OS),Windows_NT)
WINDOWS_TARGET := 1
else
WINDOWS_TARGET := 0
endif

ifeq ($(WINDOWS_TARGET),1)
SO = .dll
EXE = .exe
# keep the DLL self-contained on 32-bit (no libgcc_s_dw2-1.dll dependency)
LDFLAGS += -static-libgcc
else
SO = .so
EXE =
LDFLAGS += -Wl,-rpath=./
endif


all: test_rx$(EXE) test_tx$(EXE) test_rs232$(EXE)

clean :
	$(RM) *.o *$(SO) test_rx$(EXE) test_tx$(EXE) test_rs232$(EXE)

cleanall: clean all

rebuild: clean all

lib: librs232$(SO)

test_rx$(EXE) : demo_rx.o librs232$(SO)
	$(CC) $(CFLAGS) $(CPPFLAGS) -o test_rx$(EXE) $(LDFLAGS) demo_rx.o -l:librs232$(SO)

test_tx$(EXE) : demo_tx.o librs232$(SO)
	$(CC) $(CFLAGS) $(CPPFLAGS) -o test_tx$(EXE) $(LDFLAGS) demo_tx.o -l:librs232$(SO)

test_rs232$(EXE) : test_rs232.o librs232$(SO)
	$(CC) $(CFLAGS) $(CPPFLAGS) -o test_rs232$(EXE) $(LDFLAGS) test_rs232.o -l:librs232$(SO)

demo_rx.o : demo_rx.c rs232.h rs232_platform.h
	$(CC) $(CFLAGS) $(CPPFLAGS) -c demo_rx.c -o $@

demo_tx.o : demo_tx.c rs232.h rs232_platform.h
	$(CC) $(CFLAGS) $(CPPFLAGS) -c demo_tx.c -o $@

test_rs232.o : test_rs232.c rs232.h rs232_platform.h
	$(CC) $(CFLAGS) $(CPPFLAGS) -c test_rs232.c -o $@

rs232.o : rs232.h rs232_platform.h rs232.c
	$(CC) $(CFLAGS) $(CPPFLAGS) -DRS232_ADD_EXPORTS -fPIC -c rs232.c -o $@

librs232$(SO): rs232.o
	$(CC) -shared -o librs232$(SO) $(LDFLAGS) rs232.o
