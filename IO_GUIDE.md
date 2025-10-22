# CLARA I/O Guide

## Current I/O Support (v0.1.0)

### ✅ Available Now

#### 1. Print Statement (Debug/Testing)
```json
{
  "statement": "print",
  "value": "Hello, World!\n"
}
```
- **Purpose**: Debugging and testing output
- **Implementation**: Hardcoded WASI fd_write wrapper
- **Limitation**: Output only, debug tool

#### 2. WASI Imports (Advanced)
```json
{
  "module": "my_app",
  "imports": [
    "wasi_snapshot_preview1::fd_read",
    "wasi_snapshot_preview1::fd_write"
  ]
}
```
- **Supported WASI Functions**:
  - `fd_write`, `fd_read`, `fd_close`, `fd_seek`
  - `path_open`, `path_create_directory`, `path_remove_directory`
  - `environ_get`, `environ_sizes_get`
  - `clock_time_get`, `random_get`

- **Usage**: Direct WASI function imports
- **Limitation**: Low-level, requires manual memory management

#### 3. External Function Calls (New in v0.1.0)
```json
{
  "statement": "assign",
  "name": "result",
  "value": {
    "external_module": "wasi_snapshot_preview1",
    "external_function": "fd_write",
    "args": ["fd", "buf_ptr", "buf_len", "bytes_written_ptr"]
  }
}
```
- **Purpose**: Call imported WASI functions from CLARA code
- **Type Safety**: Validates function signatures and argument types
- **Return Values**: External calls return values (e.g., i32 status codes)
- **Supported Modules**: Currently only `wasi_snapshot_preview1`
- **Supported Functions**: `fd_read`, `fd_write`, `fd_close`, `fd_seek`, `random_get`, `clock_time_get`

### ❌ Not Yet Available

- **Standard Library**: No `stdlib/io.clara` wrapper functions yet
- **High-level I/O**: No `File`, `Stream`, `Reader`/`Writer` abstractions
- **String I/O**: No built-in string read/write helpers
- **Error Handling**: WASI errors return as i32, not Result<T,E>

---

## Usage Patterns

### Example 1: Simple Output
```json
{
  "statement": "print",
  "value": "Status: OK\n"
}
```

### Example 2: WASI Import
```json
{
  "module": "app",
  "imports": ["wasi_snapshot_preview1::fd_read"],
  "functions": [...]
}
```

Generates WAT:
```wat
(import "wasi_snapshot_preview1" "fd_read"
  (func $fd_read (param i32 i32 i32 i32) (result i32)))
```

### Example 3: External Function Call
```json
{
  "module": "my_app",
  "imports": [
    "wasi_snapshot_preview1::fd_write"
  ],
  "functions": [{
    "name": "write_output",
    "params": [
      {"name": "fd", "type": "int32"},
      {"name": "ptr", "type": "int32"},
      {"name": "len", "type": "int32"}
    ],
    "returns": "int32",
    "body": [
      {
        "statement": "declare",
        "name": "bytes_written_ptr",
        "type": "int32",
        "value": 1000
      },
      {
        "statement": "return",
        "value": {
          "external_module": "wasi_snapshot_preview1",
          "external_function": "fd_write",
          "args": ["fd", "ptr", "len", "bytes_written_ptr"]
        }
      }
    ]
  }]
}
```

Generates WAT:
```wat
;; External call: wasi_snapshot_preview1::fd_write
local.get $fd
local.get $ptr
local.get $len
local.get $bytes_written_ptr
call $fd_write
```

---

## Roadmap

### Phase 1: Current State ✅
- [x] Print statement
- [x] WASI import mechanism
- [x] 11 WASI function signatures

### Phase 2: External Function Support ✅
- [x] `ExternalCall` AST node
- [x] External function call expressions
- [x] Type-safe FFI with WASI signature validation

### Phase 3: Standard Library (Future)
- [ ] `stdlib/io.clara` - I/O wrapper functions
- [ ] `stdlib/fs.clara` - File system operations
- [ ] Module merging/linking

### Phase 4: High-level Abstractions (Future)
- [ ] `File`, `Stream` types
- [ ] `Reader`/`Writer` traits
- [ ] Error handling with Result<T,E>

---

## Recommendations

**For Now**:
1. Use `print` for simple debugging output
2. Use WASI imports for advanced I/O needs
3. Manage memory manually when using WASI

**Later** (when stdlib is ready):
1. Use `io::write()`, `io::read()` wrapper functions
2. Use `File::open()` abstractions
3. Error handling with `Result<T,E>`

---

## Examples

See `examples/`:
- `external_call_demo.clara` - External function call demonstration (fd_read, fd_write)
- `tty_echo.clara` - TTY echo demo using external WASI calls
- `array_demo.clara` - Array operations with I/O

---

**Status**: I/O support is functional but low-level. Standard library coming in future releases.
