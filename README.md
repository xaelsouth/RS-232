# RS-232 for Linux, FreeBSD and Windows

RS-232 library created to abstract serial interfaces and make it easier to work with them on
different platforms.

This project is heavilly based on work of Teunis van Beelen, see https://www.teuniz.net/RS-232

Current project website is: https://github.com/xaelsouth/RS-232

What is different to the original version:
  * Serial interfaces can be opened by file name like /dev/ttyUSB0 or COM1.
  * Read and write have been reworked to support timeouts.
  * Implemented support for flags for following commands: RS232_Open, RS232_Read, RS232_Write.
  * RS232 can be build as shared object.

To include this library into your project:
  * Put the three files rs232_platform.h, rs232.h and rs232.c in your project source directory.
  * Write #include "rs232.h" in your sourcefiles that needs access to the library.
  * Add the file rs232.c to your project settings in order to get it compiled and linked with
    your program. On Windows define RS232_ADD_EXPORTS when compiling rs232.c itself, otherwise
    the functions are declared dllimport and MSVC rejects their definitions (error C2491).

Or just link your project with the shared library: librs232.so on Linux, or
librs232.dll (link with the import library librs232.lib) on Windows.

## How to compile
Compiling the demo can be done as follows:
  * gcc demo_rx.c rs232.c -Wall -Wextra -o test_rx
  * gcc demo_tx.c rs232.c -Wall -Wextra -o test_tx
  * gcc test_rs232.c rs232.c -Wall -Wextra -o test_rs232

Or use the Makefile by entering "make". When on Windows with mingw you may need to download an
appropriate toolchain from https://github.com/skeeto/w64devkit/releases or
https://winlibs.com.

To build with MSVC, open a Developer Command Prompt and run:
  * cl /nologo /W4 /MD /LD /DRS232_ADD_EXPORTS /Fe:librs232.dll rs232.c /link /IMPLIB:librs232.lib
  * cl /nologo /W4 /MD demo_rx.c librs232.lib /Fe:test_rx.exe
  * cl /nologo /W4 /MD demo_tx.c librs232.lib /Fe:test_tx.exe
  * cl /nologo /W4 /MD test_rs232.c librs232.lib /Fe:test_rs232.exe
For a static build instead use: cl /nologo /W4 /MD /c /DRS232_ADD_EXPORTS rs232.c,
lib /nologo rs232.obj /OUT:rs232.lib, then link the demos against rs232.lib.
Keep librs232.dll next to the .exe files at runtime.

To cross-compile for Windows from Linux or WSL with mingw-w64, producing
librs232.dll and test_rx.exe, test_tx.exe, test_rs232.exe:
  * make CROSS_COMPILE=x86_64-w64-mingw32-
  * make CROSS_COMPILE=i686-w64-mingw32-
Run "make clean" when switching between native and cross builds, the object
files are not compatible.

Run the demo by typing:
  * ./test_rx        (test_rx.exe on Windows)
  * ./test_tx        (test_tx.exe on Windows)
  * ./test_rs232     (test_rs232.exe on Windows)

test_rs232 implements multiple unit tests. Use null-modem cable to be able to run them.
