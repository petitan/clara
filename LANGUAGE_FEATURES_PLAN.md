# CLARA Language Features Implementation Plan

**Status:** IN PROGRESS (Phase 1.1)
**Approach:** Test-Driven Development (TDD)
**Estimated Time:** 14-18 hours total
**Started:** 2025-10-21

## Overview

This plan implements 4 major language features for CLARA:
1. **Type System Expansion** - Multiple numeric types (int32, int64, float32, float64)
2. **Structs** - Complete implementation with memory layout
3. **Enums + Pattern Matching** - Sum types with exhaustive matching
4. **Result/Option Error Handling** - Built-in error handling types

## Critical Requirements

- ✅ **TDD Approach** - Write tests FIRST, then implement
- ✅ **Incremental** - Compiler must work after each phase
- ✅ **Backward Compatible** - Existing code must continue working
- ✅ **Type Safe** - Strong type checking in TypeChecker
- ✅ **WASM Target** - All features compile to valid WASM

---

## PHASE 1: Type System Expansion (~3-4 hours)

### Goal
Replace String-based types with proper Type enum supporting multiple numeric types.

### Current State
- ✅ Type enum created in src/ast/types.rs (lines 3-112)
- ✅ Primitive types: Int32, Int64, Float32, Float64, Bool, String, Void
- ✅ Compound types: Struct, Enum, Array
- ✅ Generic types: Option, Result
- ✅ Helper methods: from_string(), to_string(), is_numeric(), is_integer(), is_float()

### Subtasks

#### ✅ PHASE 1.1: AST Type enum expansion (COMPLETED)
**File:** `src/ast/types.rs`
- [x] Create Type enum with variants
- [x] Add serde attributes for backward compatibility
- [x] Implement from_string() parser
- [x] Implement to_string() display
- [x] Add helper methods (is_numeric, is_integer, is_float)

#### 🔄 PHASE 1.2: Parser type parsing updates (IN PROGRESS)
**File:** `src/parser.rs`
**TDD:** Write tests first in `tests/type_system_test.clara`

**Tests to write:**
```clara
// tests/type_system_test.clara
module type_system_test;

// Test int32 type
function test_int32(): void {
    declare x: int32 = 42;
    declare y: int32 = -100;
    print(x);  // Should print: 42
}

// Test float64 type
function test_float64(): void {
    declare pi: float64 = 3.14159;
    print(pi);  // Should print: 3.14159
}

// Test type mixing (should fail in type checker)
function test_type_mismatch(): void {
    declare x: int32 = 42;
    declare y: float64 = 3.14;
    declare z: int32 = x + y;  // ERROR: Cannot add int32 and float64
}

// Test explicit conversions
function test_conversions(): void {
    declare x: int32 = 42;
    declare y: float64 = as_float64(x);  // Explicit conversion
}
```

**Implementation:**
- Update parser to use Type::from_string() when parsing type annotations
- Update AST nodes to use Type instead of String:
  - Parameter::param_type: String → Type
  - Function::returns: String → Type
  - LocalVariable::var_type: String → Type
  - Declaration::var_type: String → Type

**Success criteria:**
- Parser accepts int32, int64, float32, float64 type annotations
- AST contains concrete Type enum variants (not Name(String))
- Backward compatibility: "number" still maps to Float64

#### ⏳ PHASE 1.3: TypeChecker type compatibility (PENDING)
**File:** `src/type_checker.rs`

**Tests to write:**
- Type compatibility rules (int32 + int32 → int32)
- Type mismatch errors (int32 + float64 → ERROR)
- Implicit widening (int32 → int64 OK, int64 → int32 ERROR)

**Implementation:**
- Add is_compatible() method to Type enum
- Update type_of_expression() to return Type instead of String
- Add type promotion rules (int32 can promote to int64, float32 to float64)
- Add type checking for:
  - Arithmetic operations (must be same numeric type)
  - Comparisons (must be same type)
  - Assignments (must be compatible)
  - Function calls (args must match param types)

**Success criteria:**
- Type mismatches caught at compile time
- Clear error messages (e.g., "Cannot add int32 and float64 at line 42")
- No runtime type errors in valid programs

#### ⏳ PHASE 1.4: Codegen WASM type mapping (PENDING)
**File:** `src/codegen.rs`

**Implementation:**
- Map Type enum to WASM types:
  - Int32 → i32
  - Int64 → i64
  - Float32 → f32
  - Float64 → f64
  - Bool → i32
- Update emit_expression() to use type-specific WASM instructions:
  - Int32: i32.add, i32.mul, i32.div_s, etc.
  - Float64: f64.add, f64.mul, f64.div, etc.
- Update emit_local() to use correct WASM type
- Update emit_param() to use correct WASM type

**Success criteria:**
- Generated WASM uses correct instruction types
- wat2wasm validates generated WASM
- Runtime behavior matches expected types

---

## PHASE 2: Structs (~4-5 hours)

### Goal
Complete struct implementation with memory layout and field access.

### Current State
- ✅ StructDef already exists in AST (lines 152-158)
- ❌ No struct literal parsing
- ❌ No field access (dot notation)
- ❌ No memory layout in codegen

### Subtasks

#### ⏳ PHASE 2.1: Struct literal parsing
**TDD:** Write `tests/struct_test.clara`

```clara
module struct_test;

struct Point {
    x: float64,
    y: float64
}

function test_struct_literal(): void {
    declare p: Point = Point { x: 3.0, y: 4.0 };
    print(p.x);  // Should print: 3.0
}
```

**Implementation:**
- Add StructLiteral variant to Expression enum
- Parse `TypeName { field: value, ... }` syntax
- Store in AST as StructLiteral { type_name: String, fields: Vec<(String, Expression)> }

#### ⏳ PHASE 2.2: Field access
**Implementation:**
- Add FieldAccess variant to Expression enum
- Parse `expr.field_name` syntax
- Store as FieldAccess { object: Box<Expression>, field: String }

#### ⏳ PHASE 2.3: TypeChecker struct validation
**Implementation:**
- Validate struct definitions (no duplicate fields)
- Validate struct literals (all fields present, correct types)
- Validate field access (struct has that field)
- Track struct definitions in type environment

#### ⏳ PHASE 2.4: Codegen memory layout
**Implementation:**
- Allocate linear memory for structs
- Calculate field offsets (8-byte aligned)
- Emit struct_new function (allocates memory, initializes fields)
- Emit field access (base_ptr + offset)
- Track memory allocator (simple bump allocator)

**Memory layout example:**
```
Point struct:
  offset 0: x (f64, 8 bytes)
  offset 8: y (f64, 8 bytes)
  total size: 16 bytes

Memory allocation:
  [global $heap_ptr i32 (i32.const 65536)]  ;; Start at 64KB

  (func $Point_new (param $x f64) (param $y f64) (result i32)
    global.get $heap_ptr
    local.tee $ptr
    local.get $x
    f64.store offset=0
    local.get $ptr
    local.get $y
    f64.store offset=8
    local.get $ptr
    i32.const 16
    i32.add
    global.set $heap_ptr
    local.get $ptr
  )
```

---

## PHASE 3: Enums + Pattern Matching (~5-6 hours)

### Goal
Implement tagged unions with exhaustive pattern matching.

### Subtasks

#### ⏳ PHASE 3.1: Enum definition in AST
**TDD:** Write `tests/enum_test.clara`

```clara
module enum_test;

enum Color {
    Red,
    Green,
    Blue,
    RGB(int32, int32, int32)
}

function test_enum(): void {
    declare c: Color = Color::Red;
    match c {
        Color::Red => print("red"),
        Color::Green => print("green"),
        Color::Blue => print("blue"),
        Color::RGB(r, g, b) => print(r)
    }
}
```

**Implementation:**
- Add EnumDef struct to types.rs:
```rust
pub struct EnumDef {
    pub visibility: Visibility,
    pub name: String,
    pub variants: Vec<EnumVariant>,
}

pub struct EnumVariant {
    pub name: String,
    pub fields: Vec<Field>,  // Empty for unit variants
}
```

- Add Match statement variant:
```rust
Match {
    scrutinee: Expression,
    arms: Vec<MatchArm>,
}

pub struct MatchArm {
    pub pattern: Pattern,
    pub body: Vec<Statement>,
}

pub enum Pattern {
    EnumVariant { enum_name: String, variant: String, bindings: Vec<String> },
    Wildcard,
}
```

#### ⏳ PHASE 3.2: WASM tagged union layout
**Implementation:**
- Represent enum as (tag: i32, data: bytes)
- Tag = variant index (0, 1, 2, ...)
- Data = largest variant's size
- Example for Color:
  - Red: tag=0, data=empty
  - RGB: tag=3, data=12 bytes (3 × i32)

#### ⏳ PHASE 3.3: Pattern matching codegen
**Implementation:**
- Use br_table for tag dispatch
- Bind variables for variant fields
- Check exhaustiveness (all variants covered)

```wat
;; match color {
;;   Red => ...,
;;   RGB(r,g,b) => ...
;; }

local.get $color
i32.load offset=0  ;; Load tag

(block $end
  (block $RGB
    (block $Red
      br_table $Red $RGB $end  ;; Jump based on tag
    )
    ;; Red arm
    br $end
  )
  ;; RGB arm
  local.get $color
  i32.load offset=4   ;; Load r
  local.set $r
  ;; ... load g, b
  br $end
)
```

---

## PHASE 4: Result/Option Error Handling (~2-3 hours)

### Goal
Built-in Option<T> and Result<T,E> types with try syntax.

### Subtasks

#### ⏳ PHASE 4.1: Built-in Option and Result enums
**TDD:** Write `tests/error_handling_test.clara`

```clara
module error_handling_test;

function safe_divide(a: float64, b: float64): Result<float64, string> {
    if b == 0.0 {
        return Err("Division by zero");
    }
    return Ok(a / b);
}

function test_result(): void {
    declare result: Result<float64, string> = safe_divide(10.0, 2.0);
    match result {
        Ok(value) => print(value),
        Err(msg) => print(msg)
    }
}
```

**Implementation:**
- Pre-define Option and Result as built-in enums
- Add to type environment automatically
- Use same enum machinery from Phase 3

#### ⏳ PHASE 4.2: Try syntax sugar (optional)
**Implementation:**
- Parse `try expr` as sugar for match with early return
- `let x = try safe_divide(a, b)` → expands to:
```clara
let x = match safe_divide(a, b) {
    Ok(val) => val,
    Err(e) => return Err(e)
};
```

---

## Testing Strategy (TDD)

### Test Files to Create
1. `tests/type_system_test.clara` - Type system basics
2. `tests/struct_test.clara` - Struct literals and field access
3. `tests/enum_test.clara` - Enum definitions and matching
4. `tests/error_handling_test.clara` - Result/Option types
5. `tests/integration_test.clara` - All features combined

### Test Execution
```bash
# After each phase, run:
cargo build --release
./target/release/clara tests/type_system_test.clara -o test_output --contracts all
wat2wasm test_output.wat
wasm-objdump -x test_output.wasm

# Verify WASM is valid and has correct types
```

### Acceptance Criteria
- ✅ All tests compile without errors
- ✅ Generated WASM is valid (wat2wasm succeeds)
- ✅ Runtime behavior matches expected output
- ✅ Type errors caught at compile time
- ✅ Clear error messages

---

## Rollback Plan

If any phase fails:
1. **Revert to last working commit**
2. **Check this plan** for what was attempted
3. **Review test failures** - what specifically broke?
4. **Fix incrementally** - one test at a time
5. **Re-run full test suite** before continuing

**Git workflow:**
```bash
git checkout -b phase-1-type-system
# Work on phase 1...
git commit -m "Phase 1.1: AST Type enum"
git commit -m "Phase 1.2: Parser updates"
# etc.

# If failure:
git reset --hard HEAD~1  # Go back one commit
```

---

## Progress Tracking

### Completed
- [x] PHASE 1.1: AST Type enum expansion (2025-10-21)

### In Progress
- [ ] PHASE 1.2: Parser type parsing updates

### Pending
- [ ] PHASE 1.3: TypeChecker type compatibility
- [ ] PHASE 1.4: Codegen WASM type mapping
- [ ] PHASE 2: Structs complete implementation
- [ ] PHASE 3: Enums + Pattern Matching
- [ ] PHASE 4: Result/Option error handling
- [ ] Tests and documentation

---

## Notes and Decisions

### Design Decisions
1. **Type enum with serde skip** - Allows backward compatibility while migrating
2. **Name(String) fallback** - Parser can accept any type, resolved in type checker
3. **TDD approach** - Write tests first, prevents regressions
4. **Incremental phases** - Compiler works after each phase

### Compatibility Strategy
- Old code using "number" → maps to Float64
- Old code using "bool" → maps to Bool
- Gradually migrate AST to use Type enum
- Type checker is source of truth for type resolution

### WASM Type Mapping
| CLARA Type | WASM Type | Size (bytes) |
|------------|-----------|--------------|
| int32      | i32       | 4            |
| int64      | i64       | 8            |
| float32    | f32       | 4            |
| float64    | f64       | 8            |
| bool       | i32       | 4            |
| Struct     | i32 (ptr) | varies       |
| Enum       | i32 (ptr) | varies       |

---

**Last Updated:** 2025-10-21
**Current Phase:** 1.2 (Parser updates)
**Next Milestone:** Complete Phase 1 (Type System)
