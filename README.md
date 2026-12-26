# Assay (`.asy`)

**Assay** is a Linux-only (`x86_64` and `aarch64`/ARM64) verification-first research programming language built with **zero dependency on C, C++, Python, Rust, Go, LLVM, or `libc`**.

Assay is **self-hosted** with dynamic `mmap`-backed compiler arenas/tables, buffered file I/O, immutable `(ptr, len)` `str` literals (`str_len`/`str_byte`, `file_open_*_str`), raw memory built-ins (`load_u8`/`store_u8`/`load_i64`/`store_i64`), `mmap`/`munmap`, `syscall(num, a1..a5)`, and `for` loops with step-aware `continue`. Its compiler (`compiler/`) is written in Assay `.asy`, compiles itself via `--elf64` to a byte-for-byte fixed point (`assay2 == assay3`), talks directly to Linux via `syscall`, reports rounded Unicode error box cards (messages, hints, source snippet, and `^^^` carets), and refuses to emit code until every stage passes a fail-closed pipeline:

```text
CODE (.asy)
  → 1. CODE CHECKER         (lex, parse, scopes, for/while)              → AST + ID₁
  → 2. TYPE CHECKER         (i64, u8, bool, void, str, array, bitwise)   → Type Table + ID₂
  → 3. IR LOWERING          (flat 32-byte instructions)                  → IR
  → 4. MEMORY CHECKER       (alloc vs used, unused, recursion)           → Memory Report + ID₃
  → 5. FINAL VERDICT        (verify ID₁→ID₂→ID₃ + IR audit)              → APPROVED / REJECTED
  → 6. CODEGEN              (x86_64 / ARM64 `.s` or direct ELF64)        → Binary
```

The self-hosted bootstrap seed is tracked at `bootstrap/assay-seed` (zero assembly needed to bootstrap). `archive/` is gitignored.

## Example

```text
function add(a: i64, b: i64): i64 {
    return a + b;
}

function main(): i64 {
    const start: i64 = 10;
    var total: i64 = add(start, 5);

    if (total > 10) {
        total = total + 1;
    }

    write(total);
    return 0;
}
```

## Prerequisites
- Linux `x86_64` (native or WSL Ubuntu)
- GNU binutils: `as`, `ld`, `readelf` (`as`/`ld` are only needed for the `.s` backends; bootstrapping and `--elf64` emit static binaries directly)
- Optional (ARM64 testing): `binutils-aarch64-linux-gnu` (for `.s` backend) and `qemu-user` (for `qemu-aarch64`)

## Commands

```bash
chmod +x build.sh
./build.sh check-layout                  # verify max 5 files per folder
./build.sh build                         # build self-hosted build/assay
./build.sh bootstrap                     # prove 3-stage self-hosting (assay2 == assay3 byte-for-byte)
./build.sh save-seed                     # copy verified build/assay to bootstrap/assay-seed
./build.sh run <file.asy> [--target=arm64]  # compile with --elf64 and run
./build.sh test                          # run full 35-test suite (16 pass + 19 rejection tests)
./build.sh test-elf64                    # run 16 pass tests via direct x86_64 ELF64 emitter
./build.sh test-arm64                    # run 16 pass tests via ARM64 .s backend (QEMU)
./build.sh test-elf64-arm64              # run 16 pass tests via direct ARM64 ELF64 emitter (QEMU)
./build.sh clean                         # remove build/
```

Tests are organized under `tests/pass/{core,sys,runtime,control}/` and `tests/fail/{code,type,type_ext,memory,verdict}/`, with `build.sh` auto-discovering all `*.asy` files under `tests/pass/`.

## Running an Assay Program

**Quick run (direct ELF64, no `as`/`ld`):**
```bash
./build.sh run program.asy
./build.sh run program.asy --target=arm64
```

**Direct compiler CLI:**
```bash
# Direct standalone static ELF64 (x86_64 or ARM64)
./build/assay program.asy /tmp/program --elf64 && chmod +x /tmp/program && /tmp/program
./build/assay program.asy /tmp/program --target=arm64 --elf64 && chmod +x /tmp/program && qemu-aarch64 /tmp/program

# Assembly output (.s)
./build/assay program.asy /tmp/program.s [--target=arm64] [--dump-ir] [--test-tamper-ir] [--no-color]
as --64 -o /tmp/program.o /tmp/program.s && ld -o /tmp/program /tmp/program.o && /tmp/program
```

## Exit Codes

| Code | Meaning |
| ---: | :--- |
| `0` | `APPROVED` — `.s` or ELF64 output written |
| `1` | Usage / I/O / buffer error |
| `2` | Rejected by `CODE CHECKER` (`E1xx`) |
| `3` | Rejected by `TYPE CHECKER` (`E2xx`) |
| `4` | Rejected by `MEMORY CHECKER` (`E3xx`) |
| `5` | Rejected by `FINAL VERDICT CHECKER` (`E4xx`) |

## Documentation
- [docs/SPEC.md](docs/SPEC.md) — Assay language rules, grammar, error catalog, Verdict UI
