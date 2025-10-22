# CLARA Memory Management Design
**Ownership-Based Deterministic Memory Management**

---

## Overview

CLARA uses a deterministic ownership model similar to Rust, ensuring:
- **Memory safety**: No dangling pointers, no use-after-free
- **Deterministic cleanup**: Predictable deallocation at scope exit
- **Zero-cost abstractions**: Compile-time enforcement, minimal runtime overhead
- **WebAssembly compatibility**: Efficient linear memory management

---

## 1. Ownership Rules

### 1.1 Core Principles

1. **Single Owner**: Every value has exactly one owner
2. **Scope-Based Lifetime**: Values are deallocated when owner goes out of scope
3. **Move Semantics**: Assignment transfers ownership
4. **No Copy by Default**: Heap-allocated types must be explicitly moved or borrowed

### 1.2 Ownership Transfer (Move)

```json
{
  "statement": "declare",
  "name": "arr1",
  "type": "array<int32>",
  "value": {"array": [1, 2, 3]}
}
// arr1 owns the array

{
  "statement": "declare",
  "name": "arr2",
  "type": "array<int32>",
  "value": "arr1"  // MOVE: arr1 → arr2
}
// arr2 now owns the array, arr1 is INVALID

// ❌ ERROR: Use of moved value
{
  "statement": "print",
  "value": "arr1"  // Compile error: arr1 was moved
}
```

### 1.3 Copy Types

**Stack-only types** (automatically copied):
- `int32`, `int64`, `float32`, `float64`
- `bool`
- Small structs (all fields are Copy)

**Heap types** (move by default):
- `string`
- `array<T>`
- `struct` (if any field is non-Copy)
- `enum` (if any variant has non-Copy fields)

---

## 2. Borrowing

### 2.1 Immutable Borrow (Shared Reference)

**Syntax**:
```json
{
  "borrow": {
    "variable": "arr",
    "mutable": false
  }
}
```

**Rules**:
- Multiple immutable borrows allowed simultaneously
- Original owner cannot be modified while borrowed
- Borrow scope is lexical (until last use)

**Example**:
```json
{
  "name": "print_array",
  "params": [
    {"name": "arr", "type": "&array<int32>"}  // Immutable borrow
  ],
  "body": [
    {
      "statement": "print",
      "value": {"call": "__array_length", "args": ["arr"]}
    }
  ]
}
```

### 2.2 Mutable Borrow (Exclusive Reference)

**Syntax**:
```json
{
  "borrow": {
    "variable": "arr",
    "mutable": true
  }
}
```

**Rules**:
- Only ONE mutable borrow at a time
- No other borrows (mutable or immutable) can coexist
- Allows modification through the borrow

**Example**:
```json
{
  "name": "modify_array",
  "params": [
    {"name": "arr", "type": "&mut array<int32>"}  // Mutable borrow
  ],
  "body": [
    {
      "statement": "array_set",
      "array": "arr",
      "index": 0,
      "value": 42
    }
  ]
}
```

---

## 3. Lifetime Tracking

### 3.1 Scope-Based Lifetimes

```
function example() {
  declare arr1: array<int32> = [1, 2, 3];  // arr1 lifetime starts

  if (condition) {
    declare arr2: array<int32> = arr1;     // arr1 moved, arr2 lifetime starts
    // ... use arr2 ...
  }  // arr2 deallocated here (scope exit)

  // ❌ arr1 is invalid (moved)
}  // Function exit
```

### 3.2 Return Value Ownership

```json
{
  "name": "create_array",
  "returns": "array<int32>",
  "body": [
    {
      "statement": "declare",
      "name": "arr",
      "type": "array<int32>",
      "value": {"array": [1, 2, 3]}
    },
    {
      "statement": "return",
      "value": "arr"  // MOVE ownership to caller
    }
  ]
}
```

**Ownership transfer**:
- Return statement moves value to caller
- Local variable `arr` becomes invalid after return
- Caller receives ownership

---

## 4. Type System Extensions

### 4.1 New Type Annotations

```rust
Type::Owned(Box<Type>)        // Owned value (default)
Type::BorrowImmut(Box<Type>)  // &T (immutable borrow)
Type::BorrowMut(Box<Type>)    // &mut T (mutable borrow)
```

### 4.2 JSON Syntax for Borrows

**Function parameter with borrow**:
```json
{
  "name": "param_name",
  "type": "&array<int32>"      // Immutable borrow
}

{
  "name": "param_name",
  "type": "&mut array<int32>"  // Mutable borrow
}
```

### 4.3 Explicit Move Annotation

```json
{
  "statement": "assign",
  "name": "dest",
  "value": {
    "move": "source"  // Explicit move
  }
}
```

---

## 5. Borrow Checker Rules

### 5.1 Validation Rules

**R8: Ownership Validity**
- ✅ Every value has exactly one owner
- ❌ Use of moved values
- ❌ Double move

**R9: Borrow Safety**
- ✅ Either multiple `&T` OR one `&mut T`
- ❌ Mutable + immutable borrow coexistence
- ❌ Multiple mutable borrows

**R10: Lifetime Validity**
- ✅ Borrows don't outlive their owner
- ❌ Dangling references
- ❌ Return reference to local variable

### 5.2 Compile-Time Checks

```rust
// In type checker:
struct OwnershipChecker {
    owned_vars: HashSet<String>,      // Currently owned variables
    moved_vars: HashSet<String>,       // Variables that were moved
    borrows: HashMap<String, BorrowState>,  // Active borrows
}

enum BorrowState {
    None,
    Immutable(usize),  // Count of immutable borrows
    Mutable,           // One mutable borrow
}
```

---

## 6. WebAssembly Code Generation

### 6.1 Reference Counting

**Array/String Layout** (with RC):
```
[refcount: i32][magic: i32][length: i32][data...]
```

**Operations**:
```wasm
;; Increment reference count
(func $__rc_increment (param $ptr i32)
  (local $rc i32)
  (local.set $rc (i32.load (local.get $ptr)))
  (i32.store (local.get $ptr) (i32.add (local.get $rc) (i32.const 1)))
)

;; Decrement and deallocate if zero
(func $__rc_decrement (param $ptr i32)
  (local $rc i32)
  (local.set $rc (i32.load (local.get $ptr)))
  (local.set $rc (i32.sub (local.get $rc) (i32.const 1)))
  (i32.store (local.get $ptr) (local.get $rc))

  (if (i32.eqz (local.get $rc))
    (then
      (call $__deallocate (local.get $ptr))
    )
  )
)
```

### 6.2 Scope Exit Cleanup

```wasm
(func $example
  (local $arr i32)

  ;; Allocate array
  (local.set $arr (call $__array_new (f64.const 3)))

  ;; ... use array ...

  ;; Automatic cleanup at scope exit
  (call $__rc_decrement (local.get $arr))
)
```

### 6.3 Move Semantics (Zero Cost)

```wasm
;; Move is just a copy of the pointer, no RC changes
(func $move_example
  (local $arr1 i32)
  (local $arr2 i32)

  (local.set $arr1 (call $__array_new (f64.const 3)))

  ;; Move: arr1 → arr2 (just copy pointer)
  (local.set $arr2 (local.get $arr1))
  ;; arr1 is now INVALID (marked by type checker)

  ;; Cleanup only arr2 (owner)
  (call $__rc_decrement (local.get $arr2))
)
```

### 6.4 Borrow (No RC Change)

```wasm
;; Borrow: pass pointer without RC increment
(func $caller
  (local $arr i32)

  (local.set $arr (call $__array_new (f64.const 3)))

  ;; Borrow: just pass pointer
  (call $use_array (local.get $arr))

  ;; Still owner, cleanup
  (call $__rc_decrement (local.get $arr))
)

(func $use_array (param $arr_borrow i32)
  ;; Use borrowed array (no ownership transfer)
  ;; No RC increment/decrement needed
)
```

---

## 7. Contract Integration

### 7.1 Ownership Preconditions

```json
{
  "requires": [
    {
      "condition": {"operation": "is_owned", "operands": ["arr"]},
      "message": "Array must be owned (not moved)"
    }
  ]
}
```

### 7.2 Borrow Postconditions

```json
{
  "ensures": [
    {
      "condition": {"operation": "borrow_released", "operands": ["arr"]},
      "message": "All borrows must be released"
    }
  ]
}
```

---

## 8. Examples

### 8.1 Safe Array Transfer

```json
{
  "name": "transfer_ownership",
  "params": [],
  "returns": "void",
  "requires": [],
  "ensures": [],
  "body": [
    {
      "statement": "declare",
      "name": "arr1",
      "type": "array<int32>",
      "value": {"array": [1, 2, 3]}
    },
    {
      "statement": "declare",
      "name": "arr2",
      "type": "array<int32>",
      "value": {"move": "arr1"}
    },
    {
      "statement": "print",
      "value": {"call": "__array_length", "args": ["arr2"]}
    }
  ]
}
// ✅ arr2 deallocated at function exit
// ❌ arr1 cannot be used after move
```

### 8.2 Borrow for Read-Only Access

```json
{
  "name": "process_array",
  "params": [
    {"name": "data", "type": "&array<int32>"}
  ],
  "returns": "int32",
  "requires": [
    {
      "condition": {
        "operation": "greater",
        "operands": [
          {"call": "__array_length", "args": ["data"]},
          0
        ]
      }
    }
  ],
  "ensures": [],
  "body": [
    {
      "statement": "return",
      "value": {
        "call": "__array_get",
        "args": ["data", 0]
      }
    }
  ]
}
```

### 8.3 Mutable Borrow

```json
{
  "name": "modify_array",
  "params": [
    {"name": "data", "type": "&mut array<int32>"}
  ],
  "returns": "void",
  "requires": [],
  "ensures": [],
  "body": [
    {
      "statement": "array_set",
      "array": "data",
      "index": 0,
      "value": 42
    }
  ]
}
```

---

## 9. Implementation Phases

### Phase 1: Core Ownership (MVP)
- [x] Design document
- [ ] AST types for move/borrow
- [ ] Type checker ownership tracking
- [ ] Simple move semantics validation
- [ ] Scope-based deallocation codegen

### Phase 2: Borrow Checker
- [ ] Immutable borrow tracking
- [ ] Mutable borrow validation
- [ ] Lifetime analysis
- [ ] Borrow conflict detection

### Phase 3: Reference Counting
- [ ] RC runtime functions
- [ ] RC increment/decrement injection
- [ ] Optimizations (elide unnecessary RC ops)

### Phase 4: Advanced Features
- [ ] Explicit `clone()` operation
- [ ] Custom Drop implementations
- [ ] Weak references
- [ ] Interior mutability

---

## 10. Performance Characteristics

### 10.1 Time Complexity

| Operation | Complexity |
|-----------|------------|
| Move | O(1) - pointer copy |
| Borrow | O(1) - no RC change |
| Clone | O(n) - deep copy |
| Dealloc | O(1) - RC decrement |

### 10.2 Space Overhead

- **Per allocation**: +8 bytes (refcount + magic)
- **Per borrow**: 0 bytes (compile-time only)
- **Per move**: 0 bytes (pointer copy)

### 10.3 WASM Binary Size

- **RC runtime**: ~200 bytes
- **Per function**: +10-50 bytes (cleanup code)

---

## 11. Comparison with Other Systems

| Feature | CLARA | Rust | C++ | Java |
|---------|-------|------|-----|------|
| Ownership | ✅ Yes | ✅ Yes | ❌ No | ❌ No |
| Borrow Checker | ✅ Yes | ✅ Yes | ❌ No | ❌ No |
| Reference Counting | ✅ Yes | Opt-in (Rc) | Opt-in (shared_ptr) | ❌ No |
| Garbage Collection | ❌ No | ❌ No | ❌ No | ✅ Yes |
| Deterministic Dealloc | ✅ Yes | ✅ Yes | ⚠️ RAII | ❌ No |
| Compile-time Safety | ✅ Yes | ✅ Yes | ⚠️ Partial | ❌ No |

---

## 12. Migration Path

### 12.1 Backward Compatibility

**Legacy code** (no ownership annotations):
- Default to owned semantics
- Warning: "Consider adding explicit ownership"
- Automatic deallocation at scope exit

**New code** (with ownership):
- Explicit `&T` and `&mut T` annotations
- Compile errors for borrow violations
- Move semantics enforced

### 12.2 Opt-In Flag

```bash
clara program.clara --memory-management ownership
clara program.clara --memory-management gc      # Future: GC mode
clara program.clara --memory-management manual  # Legacy: manual
```

---

## 13. Open Questions

1. **String literal ownership**: Should string literals be `'static` or owned?
2. **Closure captures**: How to handle move vs. borrow in closures? (Future feature)
3. **Async/await**: Lifetime implications for async code? (Future feature)
4. **FFI**: How to handle ownership across WASI boundaries?

---

## 14. References

- Rust Ownership System: https://doc.rust-lang.org/book/ch04-00-understanding-ownership.html
- WebAssembly Linear Memory: https://webassembly.github.io/spec/core/syntax/instructions.html#memory-instructions
- Reference Counting in WASM: https://fitzgen.github.io/wasm-reference-types/

---

**Status**: Design Phase Complete ✅
**Next**: AST Implementation
