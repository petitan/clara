# CLARA Control Flow Tests

TDD megközelítés - tesztek először, implementálás utána!

## 📋 Teszt Programok

### 1. IF Statement (`if_test.clara`)
**Teszt:** `max(a, b)` függvény - visszaadja a nagyobbat
```clara
if a > b:
  return a
else:
  return b
```

**WASM concept:**
- `if (result f64)...else...end`
- Condition on stack
- Both branches must have same type

### 2. WHILE Loop (`while_test.clara`)
**Teszt:** `sum_to_n(n)` - számok összege 0-tól n-ig
```clara
i = 0
sum = 0
while i < n:
  sum = sum + i
  i = i + 1
return sum
```

**WASM concept:**
- `loop $label ... br $label ... end`
- Condition check inside loop
- Branch breaks out when false

### 3. FOR Loop (`for_test.clara`)
**Teszt:** `factorial(n)` - faktoriális számítás
```clara
result = 1
for i from 1 to n:
  result = result * i
return result
```

**WASM concept:**
- Compiled to while loop
- Loop variable auto-managed
- Auto-increment at end

## 🎯 Expected Behavior

| Program | Input | Expected Output |
|---------|-------|-----------------|
| `max(10, 5)` | 10, 5 | 10 |
| `max(3, 7)` | 3, 7 | 7 |
| `sum_to_n(5)` | 5 | 10 (0+1+2+3+4) |
| `sum_to_n(10)` | 10 | 45 |
| `factorial(5)` | 5 | 120 |
| `factorial(0)` | 0 | 1 |

## 🚀 Running Tests

```bash
# Run all tests
cargo test

# Run specific test
cargo test test_if_statement
cargo test test_while_loop
cargo test test_for_loop

# Verbose output
cargo test -- --nocapture
```

## ❌ Current Status

**All tests FAIL** - Control flow not yet implemented!

Expected errors:
- ✗ Parser doesn't recognize `if`, `while`, `for` statements
- ✗ Type checker doesn't handle nested scopes
- ✗ Code generator doesn't emit WASM blocks/loops

## ✅ Implementation Checklist

- [ ] Parser: Add `if`, `while`, `for` to Statement enum
- [ ] Parser: Validate control flow syntax
- [ ] Type checker: Implement scope stack for nested blocks
- [ ] Type checker: Check condition is bool type
- [ ] Type checker: Check loop variable types
- [ ] Code generator: Emit WASM `if`/`else`/`end`
- [ ] Code generator: Emit WASM `loop`/`br` for loops
- [ ] Code generator: Handle `break`/`continue`
- [ ] Integration tests: All 3 tests pass

## 📊 Test Files

```
tests/
├── if_test.clara              # Test: IF statement
├── if_test.expected.wat       # Expected WAT output
├── while_test.clara           # Test: WHILE loop
├── while_test.expected.wat    # Expected WAT output
├── for_test.clara             # Test: FOR loop
├── for_test.expected.wat      # Expected WAT output
└── control_flow_tests.rs      # Rust integration tests
```

## 🎓 WASM Control Flow Primer

### IF Statement
```wat
;; Push condition
local.get $a
local.get $b
f64.gt

;; If block
if (result f64)
  local.get $a      ;; then branch
else
  local.get $b      ;; else branch
end
```

### WHILE Loop
```wat
loop $loop_label
  ;; Check condition
  local.get $i
  local.get $n
  f64.lt

  if
    ;; Loop body
    ...

    ;; Continue loop
    br $loop_label
  end
end
```

### FOR Loop (as WHILE)
```wat
;; Initialize loop variable
f64.const 1
local.set $i

loop $loop_label
  ;; Condition: i < end
  local.get $i
  local.get $end
  f64.lt

  if
    ;; Loop body
    ...

    ;; Increment
    local.get $i
    f64.const 1
    f64.add
    local.set $i

    ;; Continue
    br $loop_label
  end
end
```

---

**Next Step:** Implementálj control flow-t a compiler-ben, hogy ezek a tesztek passzoljanak!
