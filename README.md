# Cross-Arch Assembly Lab

A unified cross-architecture assembly development, emulation, and debugging lab (GCC, GDB, QEMU, NASM) forked from [`ahmz1833/Cross-Arch`](https://github.com/ahmz1833/Cross-Arch) with additional x86-64 homework exercises and an AVX/SIMD image-processing final project.

![License](https://img.shields.io/badge/License-GPL--3.0--or--later-blue.svg)
![Assembly](https://img.shields.io/badge/Assembly-Multi--Arch-654FF0)
![C](https://img.shields.io/badge/Language-C%20%2F%20C%2B%2B-00599C?logo=c&logoColor=white)
![Shell](https://img.shields.io/badge/Scripts-Shell-4EAA25?logo=gnu-bash&logoColor=white)
![Docker](https://img.shields.io/badge/Container-Docker-2496ED?logo=docker&logoColor=white)

---

## Overview

**Cross-Arch** is a comprehensive, unified environment designed for **Computer Structure and Assembly Language** courses. It provides a seamless toolchain (**GCC**, **GDB**, **QEMU**, and **NASM** for x86/amd64) to compile, run, and debug assembly code across multiple architectures without leaving the terminal, alongside architecture-specific references and examples.

> **Fork Notice & Upstream Credit:** This repository is a fork of **[`ahmz1833/Cross-Arch`](https://github.com/ahmz1833/Cross-Arch)** (GPL-3.0-or-later) originally created by **AHMZ**. It adds active coursework commits by `@sadranosaurusrex` inside `archs/x86/` (see [Fork Additions](#fork-additions) below).

## Supported Architectures

The lab supports 7 architecture targets organized across 6 directories:

| Architecture | Target Flag | Directory | Focus |
| --- | --- | --- | --- |
| **MIPS32 (Little Endian)** | `mips` | [`archs/mipsel/`](archs/mipsel/) | Core syllabus of RISC systems (includes MARS examples) |
| **Intel x86_64 & i386** | `amd64`, `i386` | [`archs/x86/`](archs/x86/) | Core syllabus of CISC systems |
| **IBM s390x (Z13)** | `s390x` | [`archs/s390x/`](archs/s390x/) | Core syllabus (Mainframe, includes Persian notes) |
| **RISC-V (64-bit)** | `riscv64` | [`archs/riscv64/`](archs/riscv64/) | Open-source, flexible ISA (lecture PDFs & ABI docs) |
| **ARMv7 (32-bit)** | `armv7` | [`archs/armv7/`](archs/armv7/) | Addressing modes reference |
| **AArch64 (ARM 64-bit)** | `aarch64` | [`archs/aarch64/`](archs/aarch64/) | Modern 64-bit RISC systems |

## Fork Additions

Commits by `@sadranosaurusrex` extend `archs/x86/` with:

- **`archs/x86/FinalProject/`:** x86-64 image-processing final project containing `fast_copy.asm`, `kernel.asm`, `phase1.asm`, `test.c`, `stb_image.h`, `stb_image_write.h`, sample images (`download.jpeg`, `output.jpeg`), compiled binary (`my_program`), and the project specification PDF.
- **`archs/x86/examples/`:** Additional assembly homework exercises (`HW11_0.asm`–`HW14_1.asm`, `HW12_clean.asm`, `HW21_0.asm`) alongside existing core examples and ELF artifacts.

## Project Structure

```text
Cross-Arch/
├── Dockerfile                # Multi-arch Debian bookworm-slim image (QEMU static + gdb-multiarch)
├── LICENSE                   # GNU GPL v3.0
├── README.md
└── archs/
    ├── aarch64/              # AArch64 README, docs, examples, projects
    ├── armv7/                # ARMv7 README, docs, examples, projects
    ├── mipsel/               # MIPS32 PDFs, GNU gas examples, MARS examples, .inc helpers
    ├── riscv64/              # RISC-V lecture PDFs (1–5) & ABI reference
    ├── s390x/                # IBM s390x docs, Persian_Notes.md, examples, sort.s, .inc helpers
    └── x86/                  # Intel docs, core examples, HW exercises & FinalProject/
```

## Installation Guide

Choose the method that best fits your operating system:

- **Linux:** Use **Method A (Direct / Native)** for the best performance and integration, or **Method B (Docker)** to keep the host system clean.
- **Windows:** **Do not use PowerShell/CMD directly.** Install **WSL2** with Ubuntu, open your WSL terminal, and follow **Method A (Direct / Native)**.
- **macOS:**
  1. **Docker (Recommended):** Containerized Linux environment; works on Apple Silicon (M1/M2/M3) and Intel.
  2. **UTM + Ubuntu (Advanced):** Install Ubuntu Server via [UTM](https://mac.getutm.app/) (see [setup video](https://raw.githubusercontent.com/MahdiGMK/AMD64-Assembly-Project-Template/refs/heads/master/mac_utm.mp4)), then follow **Method A**.

### Method A: Direct Installation (Native)

*Best for: Linux, Windows (WSL2), macOS (via UTM).*

Installs management scripts to `/usr/local/bin` and clones the lab to `/opt/cross-arch`. Pre-built toolchains from [Bootlin](https://toolchains.bootlin.com/) are downloaded on demand.

```bash
# 1. Run the upstream installer (also used to update toolchain scripts)
curl -fsSL https://raw.githubusercontent.com/ahmz1833/Cross-Arch/main/install-direct.sh | sudo bash

# 2. Install a toolchain (mips | amd64 | s390x | armv7 | aarch64 | riscv64 | i386)
sudo lab-setup -T mips

# 3. Activate the environment
source lab-activate mips
```

### Method B: Docker Installation

*Best for: macOS (standard), or Linux.*

Installs wrapper scripts that forward commands to pre-built Docker containers (`debian:bookworm-slim` with `gdb-multiarch`, `qemu-user-static`, and `gcc`/`libc6-dev`/`nasm` on `amd64`).

**Prerequisite:** [Docker Desktop](https://www.docker.com/products/docker-desktop/) running, with your user able to run `docker` without `sudo`.

```bash
# 1. Run the upstream installer
curl -fsSL https://raw.githubusercontent.com/ahmz1833/Cross-Arch/main/install-docker.sh | sudo bash

# 2. Activate the environment (pulls the image automatically, ~200 MB per arch)
source lab-activate mips
```

To update a Docker toolchain image manually:

```bash
docker pull ghcr.io/ahmz1833/cross-arch:mips
```

## Usage

Once installed, the workflow is identical across operating systems and installation methods.

### Activate an Architecture

```bash
source lab-activate mips
# Prompt changes to: (mips-lab) user@host $
```

### Compile & Run

```bash
# Compile a C file
lab-build main.c -o main

# Assemble an assembly file (with libc)
lab-build main.S -o main

# Assemble an assembly file (without libc)
lab-build -m asm main.S -o main

# Assemble an x86 / amd64 NASM file (without libc)
lab-build -m nasm main.asm -o main

# Assemble an x86 / amd64 NASM file (with libc)
lab-build -m nasm-gcc main.asm -o main

# Run the binary with the appropriate QEMU emulator
lab-run ./main

# Run an amd64 binary natively (not on macOS!)
./main
```

### Debug

Uses a pre-configured **GDB + QEMU** setup with automatic port forwarding:

```bash
lab-debug ./main
```

### Switch or Reset

```bash
# Switch to amd64
source lab-activate amd64

# Reset to native shell
source lab-activate native
```

## Uninstallation

```bash
# Remove helper scripts and core repository
sudo rm -f /usr/local/bin/lab-* /usr/local/bin/__lab_*
sudo rm -rf /opt/cross-arch

# Remove native toolchains (all or specific)
sudo rm -rf /opt/*-lab
# Or only MIPS:
sudo rm -rf /opt/mips-lab

# Remove Docker images (specific or all)
docker rmi ghcr.io/ahmz1833/cross-arch:mips
docker images | grep cross-arch | awk '{print $3}' | xargs docker rmi
```

## Learning Guide

1. **From MARS to GCC (MIPS):**
   - **MARS** executes code directly, while **Cross-Arch** assembles, links, and runs via Linux emulation.
   - Start with `archs/mipsel/examples_mars/` and compare with the GNU Assembler (`gas`) adaptations in `archs/mipsel/examples/`.
2. **Baremetal vs. Libc (AMD64):**
   - **libc:** Uses standard C library functions (`printf`, `exit`); easier to write, requires libc/OS runtime.
   - **baremetal:** Pure assembly using Linux `syscall` instructions with no external libraries.
3. **Judge System:**
   - The upstream `judge/` directory provides static analysis tools (`analyze.py` parsing `objdump` output to extract call graphs, syscalls, and instruction usage). See `judge/README.md` in upstream for details.

## Sources & Resources

- [Compiler Explorer (Godbolt)](https://godbolt.org/) — Live C/C++ to assembly inspector
- [Calling Conventions (Wikipedia)](https://en.wikipedia.org/wiki/Calling_convention) — Parameter passing and ABI rules
- [GNU Assembler (GAS) Documentation](https://sourceware.org/binutils/docs/as/) — Official `as` manual
- [Linux Syscall Table](https://gpages.juszkiewicz.com.pl/syscalls-table/syscalls.html) — Multi-arch syscall numbers
- [Linux Syscall Man Page](https://man7.org/linux/man-pages/man2/syscall.2.html) — Syscall invocation reference
- [Linux Assembly HOWTO](https://tldp.org/HOWTO/Assembly-HOWTO/) — Classic Linux assembly guide
- [CTF Recipes: Architectures](https://www.ctfrecipes.com/pwn/architectures/) — Architecture cheat sheets

## License & Credits

- **License:** `GPL-3.0-or-later` — see the [`LICENSE`](LICENSE) file for the full GNU General Public License v3.0 text. Provided "AS IS" without warranty.
- **Upstream Author:** [AHMZ (`ahmz1833/Cross-Arch`)](https://github.com/ahmz1833/Cross-Arch).
- **Fork Maintainer:** [`@sadranosaurusrex`](https://github.com/sadranosaurusrex).

---

<p align="center">Fork maintained by <a href="https://github.com/sadranosaurusrex">@sadranosaurusrex</a> · Upstream by <a href="https://github.com/ahmz1833/Cross-Arch">ahmz1833</a></p>
