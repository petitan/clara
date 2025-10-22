# CLARA - Clean Language for Reliable Applications

A JSON-based programming language with Design by Contract support, compiled to WebAssembly.

## ✨ Features

- 🎯 **Design by Contract** - Runtime precondition & postcondition validation
- 🛡️ **Comprehensive Security** - Integer overflow, float safety, string bounds, UTF-8 validation
- 🚀 **WebAssembly Target** - Near-native performance, runs everywhere
- 📝 **JSON Syntax** - Human-readable, machine-friendly
- 🔒 **Type Safe** - Static type checking at compile time
- 🖥️ **WASI I/O** - Terminal and browser output support
- ⚡ **Fast Compilation** - ~400μs for typical programs

## 🏗️ Quick Start

### Installation

```bash
# Clone the repository
cd clara-rust

# Build the compiler
cargo build --release

# Compiler binary
./target/release/clara
```

### Hello World

Create `hello.clara`:
```json
{
  "module": "hello",
  "functions": [
    {
      "visibility": "public",
      "name": "_start",
      "params": [],
      "returns": "void",
      "requires": [{"condition": true}],
      "body": [
        {
          "statement": "print",
          "value": "Hello, CLARA! 👋\n"
        }
      ]
    }
  ]
}
```

Compile and run:
```bash
# Compile to WASM
./target/release/clara hello.clara -o hello

# Run with wasmtime
~/.wasmtime/bin/wasmtime hello.wasm
```

## 📚 Language Features

### Variables & Types
```json
{"statement": "declare", "name": "x", "type": "number"}
{"statement": "assign", "name": "x", "value": 42}
```

**Supported types:** `number` (f64), `bool`, `string`, `void`

### Control Flow
```json
{
  "statement": "if",
  "condition": {"operation": "greater", "operands": ["x", 0]},
  "then": [
    {"statement": "print", "value": "Positive\n"}
  ],
  "else": [
    {"statement": "print", "value": "Non-positive\n"}
  ]
}
```

**Loops:** `while`, `for`, with `break`/`continue` support

### Functions
```json
{
  "visibility": "public",
  "name": "add",
  "params": [
    {"name": "a", "type": "number"},
    {"name": "b", "type": "number"}
  ],
  "returns": "number",
  "body": [
    {
      "statement": "return",
      "value": {"operation": "add", "operands": ["a", "b"]}
    }
  ]
}
```

### Design by Contract ⭐

**Preconditions (requires):**
```json
{
  "name": "safe_divide",
  "requires": [
    {
      "condition": {"operation": "not_equal", "operands": ["b", 0]},
      "message": "Division by zero!"
    }
  ]
}
```

**Postconditions (ensures):**
```json
{
  "name": "safe_divide",
  "ensures": [
    {
      "condition": {
        "operation": "equal",
        "operands": [
          {"operation": "multiply", "operands": ["result", "b"]},
          "a"
        ]
      },
      "message": "Postcondition failed: result * b != a"
    }
  ]
}
```

**Contract Modes:**
- `--contracts all` - Check all contracts (default)
- `--contracts entry` - Check only public function contracts
- `--contracts off` - Disable all contract checking

## 🛡️ Security Features

CLARA includes **comprehensive runtime safety protections**:

| Category | Protection | Status |
|----------|-----------|--------|
| **Integer** | Overflow/Underflow detection | ✅ |
| **Integer** | Compile-time range analysis | ✅ |
| **String** | Bounds checking (charAt, substring) | ✅ |
| **String** | UTF-8 validation | ✅ |
| **String** | Concatenation overflow protection | ✅ |
| **Float** | NaN/Infinity detection | ✅ |
| **Float** | Division by zero | ✅ |
| **Array** | Bounds checking | ✅ |

**All security features are automatically enabled** in every compiled module.

**Example - Integer Overflow Protection:**
```clara
{
  "statement": "declare",
  "name": "result",
  "type": "int32",
  "value": {
    "operation": "add",
    "operands": [2147483647, 1]  // i32::MAX + 1 → TRAP!
  }
}
```

**Example - String Bounds Checking:**
```clara
{
  "statement": "call",
  "function": "__string_charAt",
  "args": ["hello", 10]  // Length is 5 → TRAP!
}
```

📖 **See [SECURITY_FEATURES.md](SECURITY_FEATURES.md) for complete documentation**

## 📊 Examples

### Prime Number Checker with Contracts
See `examples/contract_complex.clara` for a complete example with:
- `is_prime(n)` - Precondition: n >= 2
- `average(a, b)` - Postcondition: result * 2 == a + b
- `sum_primes(limit)` - Demonstrates contract violation handling

### Fibonacci (Recursive)
See `examples/functions_simple.clara` for fibonacci, factorial, and other function call examples.

## 🧪 Testing

```bash
# Run all tests
cargo test

# Run specific test suite
cargo test --test control_flow_tests

# Test with contracts
./target/release/clara tests/contracts_test.clara -o test --contracts all
~/.wasmtime/bin/wasmtime test.wasm
```

**Test Coverage:** 29/29 tests passing ✅

## 🌐 Browser Support

CLARA programs can run in the browser using WASI polyfills. See `webui/functions.html` for a complete example.

## 📈 Performance

Compilation benchmarks (contract_complex.clara):
- **Parsing:** ~192μs
- **Type Checking:** ~52μs
- **Code Generation:** ~181μs
- **Total:** ~426μs (~690K lines/sec throughput)

Execution (wasmtime):
- **Typical programs:** 5-6ms
- **10-20× faster than Python**
- **4-7× faster than Node.js**

## 🏛️ Architecture

```
CLARA JSON → Parser → Type Checker → Code Generator → WAT → WASM
```

**Compiler Pipeline:**
1. **Parser** (`src/parser/`) - JSON validation, AST construction
2. **Type Checker** (`src/typechecker/`) - Type inference, validation
3. **Code Generator** (`src/codegen/`) - WAT emission, optimization

**Runtime Support:**
- WASI fd_write for I/O
- String interning (deduplication)
- Array runtime (dynamic allocation)
- Contract validation (unreachable traps)
- **Security runtime (overflow, bounds, UTF-8, float safety)**

## 🔧 CLI Usage

```bash
# Basic compilation
clara input.clara -o output

# Enable all contract checking
clara input.clara -o output --contracts all

# Entry-point contracts only
clara input.clara -o output --contracts entry

# Disable contracts
clara input.clara -o output --contracts off

# Verbose output
clara input.clara -o output --verbose

# Help
clara --help
```

## 📁 Project Structure

```
clara-rust/
├── src/
│   ├── ast/types.rs         # AST definitions
│   ├── parser/mod.rs        # JSON parser
│   ├── typechecker/mod.rs   # Type checker
│   ├── codegen/mod.rs       # Code generator
│   └── main.rs              # CLI entry point
├── examples/                # Example programs
│   ├── hello_world.clara
│   ├── functions_simple.clara
│   ├── contract_demo.clara
│   └── contract_complex.clara
├── tests/                   # Test suite
│   ├── control_flow_tests.rs
│   └── *.clara
├── webui/                   # Browser demos
│   ├── functions.html
│   └── *.wasm
└── target/release/clara     # Compiled binary
```

## 🛣️ Roadmap

### Short Term
- [x] WASI I/O support
- [x] WASI import mechanism (11 functions)
- [x] Design by Contract runtime validation
- [x] Browser compatibility
- [x] Struct support (literals, field access, offsets)
- [x] External function support (FFI)
- [ ] String comparison in contracts

### Medium Term
- [ ] Standard library (io, fs, math modules)
- [ ] Module system (import/export, linking)
- [ ] Optimizer pass (dead code, constant folding)
- [ ] Better error messages (line/column info)
- [ ] Expression-based match

### Long Term
- [ ] IDE integration (LSP server)
- [ ] Debugger support (DWARF)
- [ ] Package manager
- [ ] WASM SIMD support
- [ ] Multi-threading (WASM threads)

## 📖 Documentation

- **[I/O Guide](IO_GUIDE.md)** - Input/Output operations and WASI usage
- **[Security Features](SECURITY_FEATURES.md)** - Comprehensive security documentation
- [Development Log](FEJLESZTESI_NAPLO.md) (Hungarian - detailed)
- [Examples Directory](examples/)
- [Test Suite](tests/)

## 🎯 Design Philosophy

**CLARA** follows these principles:

1. **Safety First** - Design by Contract catches bugs at runtime
2. **Simplicity** - JSON syntax, minimal keywords
3. **Performance** - WebAssembly provides near-native speed
4. **Portability** - Runs on any platform with WASM support
5. **Transparency** - Human-readable WAT output for debugging

## 📝 License

MIT License

## 🤝 Contributing

Contributions welcome! Please open an issue or PR.

---

**Made with ❤️ using Rust + WebAssembly**

**Status:** Production ready for basic programs ✅
**Version:** 0.1.0
**Last Updated:** 2025-10-21
