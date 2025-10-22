# Testing Gap Analysis - Contract Type Safety Issue

## 🐛 Discovered Bug

**Issue**: Contract code generator used f64 operations for all types, including int32/int64.

**Example**:
```wat
;; WRONG - Before fix
local.get $fd    ;; i32 parameter
f64.const 0      ;; ❌ f64 literal
f64.lt           ;; ❌ f64 comparison

;; CORRECT - After fix
local.get $fd    ;; i32 parameter
i32.const 0      ;; ✅ i32 literal
i32.lt_s         ;; ✅ i32 comparison
```

**Impact**: Any contract using int32/int64 types would generate invalid WAT.

---

## ❌ Why Tests Didn't Catch This

### 1. **No Integer Type Contract Tests**

**Current State**:
```
tests/contracts_test.clara - ALL use "number" (f64)
tests/overflow_integer_test.clara - Uses int32 BUT no non-trivial contracts
tests/external_call_test.clara - First test with int32 + contracts
```

**Gap**: NO test combined int32/int64 types WITH non-trivial preconditions/postconditions.

### 2. **Test Assertions Too Weak**

**Current Assertions**:
```rust
// Only checks for string presence
assert!(wat.contains("PRECONDITION"));
assert!(wat.contains("POSTCONDITION"));
assert!(wat.contains("Contract violation"));
```

**Missing**:
- ✗ WAT syntax validation (wat2wasm success)
- ✗ Type-specific instruction verification
- ✗ Operand type matching

### 3. **Expected WAT Files**

**Problem**: `contracts_test.expected.wat` only contains f64 contracts.

**Files checked**:
```bash
tests/contracts_test.expected.wat - Only f64 types
tests/if_test.expected.wat - Only f64 types
tests/while_test.expected.wat - Only f64 types
```

No expected.wat file tests int32 contracts.

### 4. **wat2wasm Validation Missing**

**Current**: Tests compile to WAT, but don't verify WASM generation succeeds.

**Example**:
```rust
// This would have caught the bug!
let wasm_result = Command::new("wat2wasm")
    .arg("test_output.wat")
    .output();
assert!(wasm_result.is_ok(), "WAT should be valid");
```

---

## ✅ What Should Have Existed

### Test Case: Integer Contracts

```json
{
  "name": "test_int32_contracts",
  "params": [
    {"name": "fd", "type": "int32"},
    {"name": "count", "type": "int32"}
  ],
  "requires": [
    {"condition": {"operation": "greater_equal", "operands": ["fd", 0]}},
    {"condition": {"operation": "greater", "operands": ["count", 0]}}
  ],
  "ensures": [
    {"condition": {"operation": "greater_equal", "operands": ["result", 0]}}
  ]
}
```

**This would have generated**:
```wat
;; BEFORE FIX - Invalid!
local.get $fd
f64.const 0    ;; ❌ Type mismatch
f64.lt

;; wat2wasm ERROR!
```

### Better Test Assertion

```rust
#[test]
fn test_int32_contracts_generate_valid_wat() {
    let compiler = Compiler::new(false, ContractMode::All, false, false);
    let result = compiler.compile(Path::new("tests/int32_contracts.clara"), Some(output));

    assert!(result.is_ok());

    // ✅ Verify WASM generation succeeds
    let wasm_path = Path::new("test_output.wasm");
    assert!(wasm_path.exists(), "WASM file should be generated");

    // ✅ Verify contains int32 instructions
    let wat = fs::read_to_string("test_output.wat").unwrap();
    assert!(wat.contains("i32.const"), "Should use i32 constants");
    assert!(wat.contains("i32.lt_s") || wat.contains("i32.ge_s"),
            "Should use i32 comparisons");
    assert!(!wat.contains("f64.const 0"), "Should NOT use f64 for int32 params");
}
```

---

## 📊 Test Coverage Matrix

| Type   | Contracts | Expression | Control Flow | External Call | Status |
|--------|-----------|------------|--------------|---------------|--------|
| f64    | ✅        | ✅         | ✅           | ❌            | Good   |
| int32  | ❌        | ✅         | ✅           | ✅            | **GAP**|
| int64  | ❌        | ❌         | ❌           | ❌            | **GAP**|
| bool   | ❌        | ✅         | ✅           | ❌            | **GAP**|

**Legend**:
- ✅ = Tested
- ❌ = Not tested / Gap

---

## 🎯 Recommendations

### Immediate Actions

1. **Add Integer Contract Tests**
   - `tests/int32_contracts_test.clara` - preconditions with int32
   - `tests/int64_contracts_test.clara` - postconditions with int64
   - `tests/mixed_type_contracts_test.clara` - multiple parameter types

2. **Enhance Test Assertions**
   ```rust
   fn assert_wasm_valid(wat_path: &Path) {
       let status = Command::new("wat2wasm")
           .arg(wat_path)
           .status()
           .expect("wat2wasm should run");
       assert!(status.success(), "Generated WAT must be valid");
   }
   ```

3. **Type-Specific Verification**
   ```rust
   fn assert_contract_uses_correct_type(wat: &str, param_type: &str) {
       match param_type {
           "int32" => {
               assert!(wat.contains("i32.const"));
               assert!(wat.contains("i32.lt_s") ||
                      wat.contains("i32.ge_s") ||
                      wat.contains("i32.eq"));
           }
           "int64" => {
               assert!(wat.contains("i64.const"));
           }
           "number" => {
               assert!(wat.contains("f64.const"));
           }
           _ => panic!("Unknown type")
       }
   }
   ```

### Long-term Improvements

1. **Property-Based Testing**
   - Generate random contracts with various types
   - Verify WAT validity for all combinations

2. **Integration Tests**
   - Actually run WASM modules with wasmtime
   - Verify contract violations trigger unreachable

3. **Fuzzing**
   - Fuzz contract expressions with different types
   - Check for type safety violations

---

## 📈 Success Metrics

- [ ] 100% type coverage for contracts (int32, int64, float32, f64, bool)
- [ ] All tests verify wat2wasm success
- [ ] Property tests for type safety
- [ ] Zero type mismatches in generated WAT

---

## 💡 Lessons Learned

1. **Test the combinations**: Testing int32 and testing contracts separately wasn't enough
2. **Validate outputs**: String matching isn't sufficient - validate the actual tool output (wat2wasm)
3. **Expected files are not enough**: They lock in current behavior, even if wrong
4. **Type safety requires type diversity**: Only testing one type (f64) misses type-related bugs

---

**Status**: Gap identified, fix implemented, new tests added.
**Next**: Expand test suite with comprehensive type coverage.
