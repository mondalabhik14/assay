# Assay Core Language Checklist

Goal: smallest complete language core (zero stdlib inside compiler).

## 1. Types & Memory

| Feature | Use Case | Syntax |
| :--- | :--- | :--- |
| Integer widths & signedness | Exact sizes, wrapping, signed/unsigned `/`, `%`, `<`, `>>` | `i8 i16 i32 i64 u8 u16 u32 u64 usize isize` |
| Floats | Hardware IEEE-754 math | `f32 f64` |
| Explicit casts & bitcast | Int/float/ptr conversions, `addr <-> *T` | `x as u8`, `bitcast(T, x)` |
| Typed pointers | Ref, deref, opaque ptr, `null` | `*T`, `*const T`, `*void`, `&x`, `*p`, `null` |
| Pointer arithmetic & index | Walk buffers, allocators, arrays | `p + n`, `p - q`, `p[i]` |
| Slices | Safe bounded view (replaces `str` helpers) | `[]T`, `s.ptr`, `s.len`, `s[a..b]` |
| `struct` | Aggregate data, nested, pass/return by value | `struct P { x: i64, y: i64 }`, `P { x: 1, y: 2 }`, `p.x` |
| `union` | Overlapping memory / variants | `union V { i: i64, p: *u8 }` |
| `enum` | Named typed integer constants | `enum Op: u8 { Add = 1, Sub }` |
| Type alias | Semantic names & signatures | `type Fd = i32;` |
| General arrays & `len` | Any element `T`, nested, bulk zero-init | `array[T, N]`, `len(a)` |
| Function pointers | Callbacks, vtables, allocators | `fn(i64): i64` |
| Layout intrinsics | Allocators, ABI, serialization | `sizeof(T)`, `alignof(T)`, `offsetof(S, f)` |
| Packing & alignment | Binary formats, ELF, MMIO structs | `packed struct`, `align(N)` |

## 2. Literals, Operators & Expressions

| Feature | Use Case | Syntax |
| :--- | :--- | :--- |
| Numeric/char literals | Bitmasks, flags, ASCII, `INT64_MIN` | `0xFF`, `0b1010`, `0o755`, `'a'`, `42u8` |
| Full string escapes | Control bytes & raw bytes | `\t \r \0 \n \\ \" \x0A` |
| C-string literal | NUL-terminated OS/ABI paths without copying | `c"/etc/hosts"` |
| Block comments | Multi-line comments | `/* ... */` |
| Compile-time `const` expr | Array sizes, masks, derived constants | `const N: i64 = 4 * 8;` |
| Value equality | Compare `str`/slices, enums, pointers | `a == b`, `a != b` |
| Conditional expr | Inline branch value | `c ? a : b` |
| Compound assign | Shorter updates (`for` step & loops) | `+= -= *= /= %= &= |= ^= <<= >>=` |
| `volatile` access | MMIO, signal flags, prevent elision | `volatile_load(p)`, `volatile_store(p, v)` |

## 3. Control Flow & Scoping

| Feature | Use Case | Syntax |
| :--- | :--- | :--- |
| True block scoping | Pop symbols on `}` (allow reusing `i` across loops) | `{ var i: i64 = 0; } { var i: i64 = 1; }` |
| `switch` / `match` | Multi-way dispatch (parsers, IR) | `switch (x) { 1 => { ... } _ => { ... } }` |
| `do ... while` | Post-test loop | `do { ... } while (cond);` |
| Labeled `break`/`continue` | Exit/skip nested loops | `outer: while (c) { break outer; }` |
| `defer` | Cleanup on every return path (close/unmap) | `defer munmap(p, n);` |
| Return-path check | Reject non-`void` missing return (`E111`) | compile error |
| Flexible `for` step | Arbitrary update or call in step | `for (var i: i64 = 0; i < n; step(&i))` |
| `trap` / `unreachable` | Hard invariant failure / abort | `trap();` |

## 4. Functions, Globals & Modules

| Feature | Use Case | Syntax |
| :--- | :--- | :--- |
| >6 params (stack ABI) | Full functions & 6-arg Linux syscalls | `function f(a1, ..., a8: i64): i64` |
| Aggregate ABI | Pass/return `struct`, `slice`, `array` | `function mk(): Point` |
| Scalar globals & `.data` | Non-zero global state without `main` init | `var g: i64 = 42;` |
| True `.rodata` globals | Read-only static tables | `const tbl: array[u8, 4] = [1,2,3,4];` |
| Forward references | Declare structs/enums/globals in any order | order-independent top level |
| `import` & namespaces | Split code & external stdlib (no bundling) | `import "io.asy" as io;`, `io.read(...)` |
| Visibility | Hide module internals | `pub function foo(): void` |
| Target constants | Cross-arch `x86_64`/`arm64` stdlib without `#ifdef` | `const ARCH: u8 = target_arch();` |

## 5. Low-Level, Concurrency & Interop

| Feature | Use Case | Syntax |
| :--- | :--- | :--- |
| 6-arg `syscall` | `mmap`, `futex`, `epoll_pwait`, `clone3` | `syscall(n, a1, a2, a3, a4, a5, a6)` |
| Process entry args | Raw OS startup without string loops | `argc`, `argv` (`**u8`) |
| Atomics & memory fence | Threads, spinlocks, lock-free queues | `atomic_load/store/cas/rmw`, `fence()` |
| Thread-local storage | Per-thread state / allocators | `tls var cur: *State = null;` |
| Inline assembly | `cpuid`, `rdtsc`, `pause`, bare-metal | `asm(...)` |
| Raw blob embed | Embed static bytes into `.rodata` | `embed("file.bin")` |
| `extern` / symbol export | Optional C ABI / linking `.o` | `extern function f(x: i64): i64;` |

## 6. Remove From Compiler (Move to Stdlib)

| Built-in / Runtime | Replacement |
| :--- | :--- |
| `file_open_*`, `file_read`, `file_write`, `file_close` | `.asy` lib over `syscall` |
| `rt_rbuf` / `rt_wbuf` / `rt_wflush` | `.asy` buffered I/O lib |
| `write`, `write_byte` | `.asy` formatting lib over `syscall` |
| `arg_len`, `arg_byte` | `.asy` helpers over `argc`/`argv` |
| `mmap`, `munmap` | `.asy` wrappers over 6-arg `syscall` |
| `str_len`, `str_byte` | `[]u8` slice fields (`s.len`, `s[i]`) |
| `load_u8`, `store_u8`, `load_i64`, `store_i64` | Typed pointers (`*p`, `*p = v`) |
