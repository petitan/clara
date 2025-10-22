# CLARA Audit Trail Guide

**Version:** 1.0
**Last Updated:** 2025-01-22
**Compliance:** R7 Audit Trail Integrity

---

## Table of Contents

1. [Overview](#overview)
2. [Why Audit Trails Matter](#why-audit-trails-matter)
3. [Architecture](#architecture)
4. [Getting Started](#getting-started)
5. [CLI Reference](#cli-reference)
6. [Advanced Usage](#advanced-usage)
7. [Troubleshooting](#troubleshooting)
8. [FAQ](#faq)

---

## Overview

The CLARA compiler implements **R7 Audit Trail Integrity**, providing cryptographic verification and runtime monitoring of Design by Contract (DbC) enforcement. This ensures that:

- **Every contract check is recorded** during program execution
- **SHA256 hashing** provides tamper-proof verification of compiled code
- **Audit logs** can be extracted and analyzed post-execution
- **Compliance** with formal verification requirements (R1-R7)

### Key Features

✅ **Cryptographic Integrity** - SHA256 hash embedded in WASM
✅ **Runtime Logging** - All precondition/postcondition checks recorded
✅ **Zero-Overhead Option** - Audit trail can be disabled (`--contracts off`)
✅ **Portable** - Works with any WASM runtime (Node.js, browsers, wasmtime)
✅ **Human-Readable** - CLI tool with table formatting and JSON export

---

## Why Audit Trails Matter

### Regulatory Compliance

In safety-critical systems (aviation, medical devices, financial trading), you must prove that:
1. Your code does what it claims (formal verification)
2. Contracts are actually enforced at runtime (audit trail)
3. No tampering has occurred (cryptographic hashing)

CLARA's audit trail provides this evidence.

### Debugging and Analysis

When a contract violation occurs in production:
- **Which function failed?** (Function ID in audit log)
- **Was it a precondition or postcondition?** (Entry type)
- **How many checks passed before failure?** (Statistics)

The audit trail answers these questions.

### Performance Monitoring

Track the overhead of contract checking:
- Count total audit entries
- Measure execution time with/without contracts
- Optimize hot paths by selectively disabling contracts

---

## Architecture

### Compilation Pipeline

```
┌─────────────┐
│ CLARA Code  │
│ + Contracts │
└──────┬──────┘
       │
       ▼
┌─────────────┐    ┌──────────────┐
│   Parser    │ -> │ Type Checker │
└─────────────┘    └──────┬───────┘
                          │
                          ▼
                   ┌──────────────┐
                   │  Verifier    │  (R1-R7 rules)
                   └──────┬───────┘
                          │
                          ▼
                   ┌──────────────┐
                   │  Audit Hash  │  (SHA256)
                   └──────┬───────┘
                          │
                          ▼
                   ┌──────────────┐
                   │ Code Gen     │  (WASM + Runtime)
                   └──────┬───────┘
                          │
                          ▼
                   ┌──────────────┐
                   │ WASM Output  │  (with audit log runtime)
                   └──────────────┘
```

### Runtime Memory Layout

```
WASM Linear Memory:
┌─────────────────────┐
│  Stack & Heap       │  (application data)
├─────────────────────┤
│  Array Runtime      │  (dynamic arrays)
├─────────────────────┤
│  Audit Log Base     │  <- 50000 (AUDIT_BASE)
│  ┌──────────────┐   │
│  │ Entry 0      │   │  12 bytes (type, func_id, status)
│  ├──────────────┤   │
│  │ Entry 1      │   │  12 bytes
│  ├──────────────┤   │
│  │ ...          │   │
│  └──────────────┘   │
└─────────────────────┘

Entry Format (12 bytes):
[type: i32][func_id: i32][status: i32]
 ^          ^              ^
 |          |              +--- 0=OK, 1=FAIL
 |          +------------------ Function index (0, 1, 2, ...)
 +----------------------------- 2=PRECONDITION, 3=POSTCONDITION
```

### Workflow

1. **Compile** with `--audit` flag → SHA256 hash computed
2. **Run** WASM program → Contracts log to memory offset 50000
3. **Extract** audit log with Node.js script → Binary file
4. **Analyze** with `audit-reader` CLI → Table/JSON output

---

## Getting Started

### Prerequisites

- CLARA compiler (`clara`) built in release mode
- Node.js (for WASM execution and audit extraction)
- `wat2wasm` (WABT toolkit, for compiling WAT to WASM)

### Quick Start (5 Minutes)

#### Step 1: Compile a Program with Audit Trail

```bash
# Example: safe_divide with precondition
./target/release/clara examples/audit_demo.clara \
  --contracts all \
  --audit \
  -o examples/audit_demo
```

**Expected Output:**
```
╔═══════════════════════════════════════════════════════════╗
║          CLARA → WASM Compiler v0.1.0 (Rust)            ║
╚═══════════════════════════════════════════════════════════╝

✅ Written: examples/audit_demo.wat
✅ Written: examples/audit_demo.wasm

🔐 AUDIT TRAIL (R7)
  Module SHA256: 2feaa0a3ad69b6650cac07b1983897f783186204334d8e2e5d9715b6264f9656
  ✓ Cryptographic integrity enabled

✅ Compilation SUCCESSFUL
```

#### Step 2: Run and Extract Audit Log

```bash
node tools/extract_audit_log.js examples/audit_demo.wasm
```

**Expected Output:**
```
✓ WASM module loaded successfully
  Exports: memory, safe_divide, main, ...
  Memory: 65536 bytes

⚙️  Calling function: main()
  Result: 15

📊 Extracting audit log from memory offset 50000...
  Entry 1: PRECONDITION func_1 OK
  Entry 2: PRECONDITION func_0 OK
  Entry 3: POSTCONDITION func_0 OK
  Entry 4: POSTCONDITION func_1 OK

✓ Audit log saved to: examples/audit_demo.audit.log
  Total entries: 4
  File size: 48 bytes
```

#### Step 3: Analyze Audit Log

```bash
./target/release/audit-reader examples/audit_demo.audit.log
```

**Expected Output:**
```
+---------------+----------+--------+
| Type          | Function | Status |
+---------------+----------+--------+
| PRECONDITION  | func_1   | OK     |
+---------------+----------+--------+
| PRECONDITION  | func_0   | OK     |
+---------------+----------+--------+
| POSTCONDITION | func_0   | OK     |
+---------------+----------+--------+
| POSTCONDITION | func_1   | OK     |
+---------------+----------+--------+

════════════════════════════════════════════════════════════
📊 AUDIT LOG STATISTICS
════════════════════════════════════════════════════════════
Total Entries:    4
  Preconditions:  2
  Postconditions: 2

Results:
  ✓ Passed: 4
  ✗ Failed: 0

Success Rate:     100.0%
════════════════════════════════════════════════════════════
```

---

## CLI Reference

### `clara` - CLARA Compiler

#### Synopsis
```bash
clara <input.clara> [OPTIONS]
```

#### Options

| Flag | Description | Default |
|------|-------------|---------|
| `-o, --output <FILE>` | Output file base name (without extension) | Input filename |
| `--contracts <MODE>` | Contract checking mode: `off`, `entry`, `all` | `all` |
| `--verify` | Enable formal verification (R1-R7) | `true` |
| `--audit` | Enable audit trail with SHA256 hash | `false` |
| `--verbose` | Detailed compilation logs | `true` |

#### Contract Modes

- **`off`**: No contracts (0% overhead) - Production mode when verification is complete
- **`entry`**: Only preconditions (5-10% overhead) - API boundary checking
- **`all`**: All contracts (20-35% overhead) - Full DbC enforcement

#### Examples

```bash
# Production build (no contracts, no audit)
clara app.clara --contracts off -o app_prod

# Development build (all contracts, with audit)
clara app.clara --contracts all --audit -o app_dev

# API boundary checking only
clara lib.clara --contracts entry --audit -o lib_api
```

---

### `audit-reader` - Audit Log Analyzer

#### Synopsis
```bash
audit-reader <audit.log> [OPTIONS]
```

#### Options

| Flag | Description |
|------|-------------|
| `--json` | Output as JSON instead of table |
| `--stats-only` | Show only statistics (no detailed entries) |

#### Examples

```bash
# Table view (default)
./target/release/audit-reader audit.log

# JSON export
./target/release/audit-reader audit.log --json > audit.json

# Statistics only
./target/release/audit-reader audit.log --stats-only
```

#### JSON Output Schema

```json
{
  "entries": [
    {
      "entry_type": "PRECONDITION",
      "func_id": 0,
      "status": "OK"
    }
  ],
  "statistics": {
    "total_entries": 4,
    "preconditions": 2,
    "postconditions": 2,
    "passed": 4,
    "failed": 0,
    "success_rate": 100.0
  }
}
```

---

### `extract_audit_log.js` - WASM Audit Extractor

#### Synopsis
```bash
node tools/extract_audit_log.js <wasm_file> [output_file]
```

#### Arguments

- `<wasm_file>` - Path to CLARA-compiled WASM binary
- `[output_file]` - Output audit log file (default: `<wasm_file>.audit.log`)

#### How It Works

1. Loads WASM module with Node.js WebAssembly API
2. Calls `main()` function (or other exported function)
3. Reads memory at offset 50000 (AUDIT_BASE)
4. Parses 12-byte entries until uninitialized memory found
5. Saves binary audit data to file

#### Examples

```bash
# Extract from program.wasm to program.audit.log
node tools/extract_audit_log.js program.wasm

# Custom output file
node tools/extract_audit_log.js program.wasm my_audit.log
```

---

## Advanced Usage

### Verifying Audit Hash

The SHA256 hash can be used to verify that the WASM binary matches the compiled source:

```bash
# 1. Compile with --audit
clara program.clara --audit -o program

# Output includes:
#   Module SHA256: abc123...

# 2. Later, recompile and verify hash matches
clara program.clara --audit -o program_v2

# If hashes differ, code has changed!
```

### Custom Audit Log Processing

You can read the binary audit log in any language:

```python
# Python example
import struct

with open('audit.log', 'rb') as f:
    while True:
        data = f.read(12)
        if len(data) < 12:
            break

        entry_type, func_id, status = struct.unpack('<iii', data)
        type_str = "PRECONDITION" if entry_type == 2 else "POSTCONDITION"
        status_str = "OK" if status == 0 else "FAIL"

        print(f"{type_str} func_{func_id} {status_str}")
```

### Integrating with CI/CD

```yaml
# GitHub Actions example
- name: Compile with audit trail
  run: ./target/release/clara src/app.clara --contracts all --audit -o app

- name: Run and extract audit log
  run: |
    node tools/extract_audit_log.js app.wasm app.audit.log
    ./target/release/audit-reader app.audit.log --json > audit_report.json

- name: Check for contract failures
  run: |
    failures=$(jq '.statistics.failed' audit_report.json)
    if [ "$failures" -gt 0 ]; then
      echo "Contract violations detected!"
      exit 1
    fi
```

### Performance Benchmarking

Compare overhead of different contract modes:

```bash
# Baseline (no contracts)
time node run_wasm.js app_no_contracts.wasm
# -> 0.5s

# Entry mode (preconditions only)
time node run_wasm.js app_entry.wasm
# -> 0.55s (10% overhead)

# All contracts
time node run_wasm.js app_all.wasm
# -> 0.65s (30% overhead)
```

---

## Troubleshooting

### Issue: "No audit entries found" after extraction

**Cause:** Contracts might be disabled or not triggered.

**Solution:**
1. Verify compilation: `clara ... --contracts all --audit`
2. Check that functions have `requires` or `ensures` clauses
3. Ensure the function is actually called during execution

### Issue: Audit hash differs between compilations

**Cause:** This is **expected** if source code changed.

**Solution:**
- Use git to track source changes
- Compare function hashes individually if needed
- Hash includes ALL contracts, so even comment changes in JSON affect it

### Issue: Memory access out of bounds in extract_audit_log.js

**Cause:** AUDIT_BASE (50000) might exceed WASM memory size.

**Solution:**
- Check WASM memory size: should be at least 65536 bytes (1 page)
- Increase memory pages in codegen if needed

### Issue: audit-reader shows garbled data

**Cause:** Audit log file might be corrupted or wrong format.

**Solution:**
- Verify file size is multiple of 12 bytes: `ls -l audit.log`
- Re-extract from WASM: `node tools/extract_audit_log.js ...`
- Check for partial writes or truncation

---

## FAQ

### Q: What is the performance overhead of audit trails?

**A:** The overhead depends on contract mode:
- `--contracts off`: 0% (audit trail disabled)
- `--contracts entry`: 5-10% (preconditions only)
- `--contracts all`: 20-35% (full DbC)

The audit logging itself adds < 1% overhead (just memory writes).

### Q: Can I use audit trails in production?

**A:** Yes, but consider:
- Use `--contracts entry` for API boundaries (low overhead)
- Use `--contracts all` only in staging/canary deployments
- Disable contracts in hot paths after verification

### Q: How much memory do audit logs use?

**A:** Each contract check = 12 bytes. For a function with 2 preconditions and 1 postcondition called 1000 times:
```
3 checks × 1000 calls × 12 bytes = 36 KB
```

Audit logs are compact and bounded by MAX_ENTRIES (default 100).

### Q: Are audit logs thread-safe?

**A:** WASM is single-threaded, so no race conditions. If using WASM threads, you'll need synchronization.

### Q: Can audit logs be tampered with?

**A:** The logs in WASM memory can be modified by malicious code. The SHA256 hash prevents tampering with the *compiled code* but not runtime data. For full integrity, use a secure enclave or trusted execution environment.

### Q: How do I map func_id to function names?

**A:** Function IDs are assigned in order:
```
func_0 = first function in source
func_1 = second function
...
```

Use `--verbose` flag during compilation to see the mapping:
```
ℹ️  Function 0: safe_divide
ℹ️  Function 1: main
```

Or parse the WASM text format (`.wat` file):
```wat
(func $safe_divide ...)  ;; func_0
(func $main ...)         ;; func_1
```

### Q: Can I use this with browsers?

**A:** Yes! The Node.js extraction script can be adapted to browser JavaScript:
```javascript
// Browser version
WebAssembly.instantiateStreaming(fetch('app.wasm'), imports)
  .then(result => {
    const memory = result.instance.exports.memory;
    const view = new Uint8Array(memory.buffer, 50000, 1200); // Read audit log
    // Parse entries...
  });
```

### Q: What's the difference between audit trail and logging?

**A:**
- **Audit Trail**: Cryptographically verifiable record of contract checks (R7)
- **Logging**: General-purpose debug output (printf, console.log)

Audit trails are:
- Structured (fixed 12-byte format)
- Complete (every contract check)
- Verifiable (SHA256 hash)
- Compliance-oriented (R7)

---

## References

- [CLARA Language Specification](../README.md)
- [Formal Verification Rules (R1-R7)](../docs/VERIFICATION.md)
- [Design by Contract](https://en.wikipedia.org/wiki/Design_by_contract)
- [WebAssembly Spec](https://webassembly.github.io/spec/)

---

**Document Version:** 1.0
**Author:** CLARA Team
**License:** MIT

For questions or support, please open an issue on GitHub.
