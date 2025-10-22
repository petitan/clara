# CLARA Language Specification
**Version 0.1.0**
**Clean Language for Reliable Applications**

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Lexical Conventions](#2-lexical-conventions)
3. [Type System](#3-type-system)
4. [Expressions](#4-expressions)
5. [Statements](#5-statements)
6. [Functions](#6-functions)
7. [Design by Contract](#7-design-by-contract)
8. [Formal Verification Rules (R1-R7)](#8-formal-verification-rules-r1-r7)
9. [Module System](#9-module-system)
10. [WebAssembly Compilation](#10-webassembly-compilation)
11. [Runtime Semantics](#11-runtime-semantics)
12. [Standard Library](#12-standard-library)
13. [Appendix A: Grammar](#appendix-a-grammar)
14. [Appendix B: Examples](#appendix-b-examples)

---

## 1. Introduction

### 1.1 Scope

This document specifies the CLARA programming language. CLARA is a statically-typed, contract-based language designed for safety-critical applications that compile to WebAssembly.

### 1.2 Design Principles

1. **Safety First**: Type safety and contract enforcement prevent runtime errors
2. **Formal Verification**: All programs must pass R1-R7 verification rules
3. **Determinism**: Guaranteed deterministic execution (no recursion)
4. **Auditability**: Cryptographic audit trails for critical operations (R7)
5. **WebAssembly Target**: Efficient, portable, sandboxed execution

### 1.3 Conformance

A conforming CLARA implementation must:

- Accept all valid CLARA programs as specified in this document
- Reject all invalid programs with appropriate error messages
- Generate WebAssembly code that faithfully implements the semantics
- Enforce all formal verification rules (R1-R7)
- Provide contract checking in entry and all modes

### 1.4 Normative References

- WebAssembly Core Specification 1.0
- WebAssembly System Interface (WASI) Preview 1
- ISO/IEC 14882:2020 (for specification style reference)
- Design by Contract (Bertrand Meyer)

---

## 2. Lexical Conventions

### 2.1 Source Format

CLARA programs are represented as JSON documents conforming to the schema defined in this specification.

**Implementation Note**: While the current implementation uses JSON as the source format, future versions may support a textual syntax that compiles to the JSON representation.

### 2.2 Character Set

Source files shall use UTF-8 encoding. String literals may contain valid UTF-8 sequences.

### 2.3 Comments

JSON does not support comments. Documentation should be external or in contract message strings.

### 2.4 Identifiers

```ebnf
identifier = letter { letter | digit | "_" }
letter     = "a" .. "z" | "A" .. "Z"
digit      = "0" .. "9"
```

**Constraints**:
- Identifiers must not be empty
- Identifiers must not start with a digit
- Reserved keywords cannot be used as identifiers

**Reserved Keywords**:
```
module, imports, functions, structs, enums,
public, private, requires, ensures,
void, bool, int32, int64, float32, float64, string,
if, else, while, for, break, continue, return, match,
declare, assign, print, call
```

---

## 3. Type System

### 3.1 Type Categories

CLARA defines three categories of types:

1. **Primitive Types**: Scalar types with direct WebAssembly mapping
2. **Compound Types**: User-defined structs and enums
3. **Generic Types**: Parametric types (arrays, options, results)

### 3.2 Primitive Types

#### 3.2.1 Integer Types

| Type | Size | Range | WASM Type |
|------|------|-------|-----------|
| `int32` | 32-bit | -2³¹ to 2³¹-1 | `i32` |
| `int64` | 64-bit | -2⁶³ to 2⁶³-1 | `i64` |

**Aliases**: `i32` (for `int32`), `i64` (for `int64`)

**Semantics**:
- Integer operations use two's complement arithmetic
- Overflow behavior is defined by verification mode:
  - **Safe mode**: Overflow triggers runtime check (unreachable)
  - **Unchecked mode**: Wrapping overflow (modulo 2ⁿ)

#### 3.2.2 Floating-Point Types

| Type | Size | Precision | WASM Type |
|------|------|-----------|-----------|
| `float32` | 32-bit | IEEE 754 single | `f32` |
| `float64` | 64-bit | IEEE 754 double | `f64` |

**Aliases**: `f32` (for `float32`), `f64` (for `float64`), `number` (for `float64`)

**Semantics**:
- Follow IEEE 754 arithmetic rules
- NaN, Infinity, and -Infinity are valid values
- Comparison of NaN with any value (including NaN) is false

#### 3.2.3 Boolean Type

```
Type: bool
Values: true, false
WASM: i32 (0 = false, 1 = true)
```

**Semantics**:
- Logical operations: `and`, `or`, `not`
- Comparison operations return boolean values
- No implicit conversion to/from integers

#### 3.2.4 String Type

```
Type: string
WASM: Managed heap allocation (pointer + length)
Encoding: UTF-8
```

**Operations**:
- String concatenation: `__string_concat`
- String comparison: `__string_compare`
- String length: `__string_length`
- Character access: `__string_charAt`
- Substring: `__string_substring`

**Constraints**:
- Strings are immutable
- Maximum length is implementation-defined (typically 2³¹-1 bytes)

#### 3.2.5 Void Type

```
Type: void
Usage: Function return type only
WASM: No return value
```

**Constraints**:
- Cannot be used for variables or parameters
- Functions returning `void` must not return a value

### 3.3 Compound Types

#### 3.3.1 Struct Types

**Syntax**:
```json
{
  "visibility": "public" | "private",
  "struct": "StructName",
  "fields": [
    { "name": "field1", "type": "int32" },
    { "name": "field2", "type": "string" }
  ]
}
```

**Semantics**:
- Structs are value types (pass-by-value semantics)
- Field access: `struct.field`
- Struct literal construction: `{ field1: value1, field2: value2 }`

**Constraints**:
- Field names must be unique within a struct
- Recursive structs are not allowed
- All fields must have valid types

#### 3.3.2 Enum Types

**Syntax**:
```json
{
  "visibility": "public" | "private",
  "enum": "EnumName",
  "variants": [
    { "name": "Variant1", "fields": [] },
    { "name": "Variant2", "fields": [{"name": "x", "type": "int32"}] }
  ]
}
```

**Semantics**:
- Tagged unions with discriminant tag
- Pattern matching via `match` statements
- Variant construction: `EnumName::Variant(values)`

**Constraints**:
- Variant names must be unique within an enum
- Enum values cannot be compared for equality (no auto-derived traits)

### 3.4 Generic Types

#### 3.4.1 Array Type

```
Syntax: array<T>
Example: array<int32>, array<string>
```

**Operations**:
- Array literal: `[1, 2, 3]`
- Array index: `arr[index]`
- Array set: `arr[index] = value`
- Array length: `__array_length(arr)`

**Constraints**:
- Arrays are mutable
- Array bounds are checked at runtime
- Out-of-bounds access triggers `unreachable`
- Maximum array size is implementation-defined

#### 3.4.2 Option Type (Future)

```
Syntax: Option<T>
Variants: Some(T), None
Status: Reserved for future use
```

#### 3.4.3 Result Type (Future)

```
Syntax: Result<T, E>
Variants: Ok(T), Err(E)
Status: Reserved for future use
```

### 3.5 Type Compatibility

#### 3.5.1 Type Equality

Two types are equal if and only if:
- They are the same primitive type
- They are the same named type (struct/enum) with identical name
- They are generic types with equal type parameters

#### 3.5.2 Type Promotion

**Numeric Promotion Rules**:

| From | To | Rule |
|------|-----|------|
| `int32` | `int64` | Sign extension |
| `int32` | `float64` | Exact conversion (no precision loss for values ≤ 2⁵³) |
| `int64` | `float64` | May lose precision |
| `float32` | `float64` | Exact promotion |

**Implicit Conversions**:
- Integer literals in arithmetic operations promote to the largest type
- `int32 + int64` → `int64`
- `float32 + float64` → `float64`
- `int32 + float64` → `float64`

**Explicit Conversions**:
Not yet supported. Future versions will provide cast operators.

### 3.6 Type Inference

CLARA uses local type inference for:
- Array element types (from first element)
- Return types (from function signature)
- Expression types (from operand types)

**Example**:
```json
{
  "statement": "declare",
  "name": "arr",
  "type": "array<int32>",
  "value": {"array": [1, 2, 3]}
}
```

The array literal `[1, 2, 3]` is inferred to be `array<int32>` based on the declared type.

---

## 4. Expressions

### 4.1 Primary Expressions

#### 4.1.1 Literals

**Number Literals**:
```json
42          // int32 (if fits)
3.14159     // float64
2147483648  // int64 (exceeds int32 range)
```

**Boolean Literals**:
```json
true
false
```

**String Literals**:
```json
{"string_literal": {"value": "Hello, CLARA!"}}
```

**Array Literals**:
```json
{"array": [1, 2, 3, 4, 5]}
```

#### 4.1.2 Variable References

```json
{"expression": "variableName"}
```

Or simply:
```json
"variableName"
```

#### 4.1.3 Struct Literals

```json
{
  "struct_literal": {
    "struct_name": "Point",
    "fields": [
      {"name": "x", "value": 10},
      {"name": "y", "value": 20}
    ]
  }
}
```

#### 4.1.4 Enum Variants

```json
{
  "enum_variant": {
    "enum_name": "Option",
    "variant": "Some",
    "values": [42]
  }
}
```

### 4.2 Postfix Expressions

#### 4.2.1 Function Calls

```json
{
  "statement": "call",
  "function": "functionName",
  "args": [arg1, arg2],
  "store_in": "result"
}
```

**As Expression**:
```json
{
  "call": {
    "function": "square",
    "args": [5]
  }
}
```

#### 4.2.2 Array Indexing

```json
{
  "array_index": {
    "array": {"expression": "myArray"},
    "index": 3
  }
}
```

**Semantics**:
- Zero-based indexing
- Runtime bounds checking
- Negative indices are not allowed (type error)

#### 4.2.3 Field Access

```json
{
  "field_access": {
    "object": {"expression": "myStruct"},
    "field": "fieldName"
  }
}
```

### 4.3 Unary Expressions

#### 4.3.1 Logical Negation

```json
{
  "operation": "not",
  "operands": [boolExpression]
}
```

**Type Rule**: Operand must be `bool`, result is `bool`

### 4.4 Binary Expressions

#### 4.4.1 Arithmetic Operations

| Operation | JSON | Semantics | Types |
|-----------|------|-----------|-------|
| Addition | `"add"` | a + b | Numeric → Numeric |
| Subtraction | `"subtract"` | a - b | Numeric → Numeric |
| Multiplication | `"multiply"` | a × b | Numeric → Numeric |
| Division | `"divide"` | a ÷ b | Numeric → Numeric |
| Modulo | `"modulo"` | a mod b | Integer → Integer |

**Example**:
```json
{
  "operation": "add",
  "operands": [10, 20]
}
```

**Division by Zero**:
- Integer division by zero: Runtime trap (unreachable)
- Floating-point division by zero: Returns ±Infinity (IEEE 754)

**Overflow Behavior**:
- With contracts enforced: Runtime check, trap on overflow
- Without contracts: Wrapping behavior (modulo 2ⁿ)

#### 4.4.2 Comparison Operations

| Operation | JSON | Semantics | Types |
|-----------|------|-----------|-------|
| Equal | `"equal"` | a == b | T → bool |
| Not Equal | `"not_equal"` | a ≠ b | T → bool |
| Greater Than | `"greater"` | a > b | Numeric → bool |
| Less Than | `"less"` | a < b | Numeric → bool |
| Greater or Equal | `"greater_equal"` | a ≥ b | Numeric → bool |
| Less or Equal | `"less_equal"` | a ≤ b | Numeric → bool |

**Example**:
```json
{
  "operation": "greater_equal",
  "operands": ["x", 0]
}
```

#### 4.4.3 Logical Operations

| Operation | JSON | Semantics | Types |
|-----------|------|-----------|-------|
| Logical AND | `"and"` | a ∧ b | bool → bool |
| Logical OR | `"or"` | a ∨ b | bool → bool |

**Short-Circuit Evaluation**: Not guaranteed. Both operands are evaluated.

### 4.5 External Function Calls

```json
{
  "external_call": {
    "external_module": "wasi_snapshot_preview1",
    "external_function": "fd_write",
    "args": [fd, iovs, iovs_len, nwritten]
  }
}
```

**Supported WASI Functions**:
- `fd_write`, `fd_read`, `fd_close`, `fd_seek`
- `path_open`, `path_create_directory`, `path_remove_directory`
- `environ_get`, `environ_sizes_get`
- `clock_time_get`, `random_get`

**Type Checking**: External calls are type-checked against known WASI signatures.

---

## 5. Statements

### 5.1 Declaration Statement

**Single Declaration**:
```json
{
  "statement": "declare",
  "name": "variableName",
  "type": "int32",
  "value": initialValue
}
```

**Multiple Declaration**:
```json
{
  "statement": "declare_multi",
  "declarations": [
    {"name": "x", "type": "int32", "value": 0},
    {"name": "y", "type": "int32", "value": 0}
  ]
}
```

**Semantics**:
- Variables are immutable by default after initialization
- Must be initialized before use
- Scope: From declaration to end of block

**Constraints**:
- Variable names must be unique in scope
- Type must be valid
- Initial value must be type-compatible

### 5.2 Assignment Statement

```json
{
  "statement": "assign",
  "name": "variableName",
  "value": newValue
}
```

**Semantics**:
- Updates existing variable (makes it mutable)
- Type must match declared type

**Constraints**:
- Variable must be declared
- Value must be type-compatible

### 5.3 Array Assignment

```json
{
  "statement": "array_set",
  "array": "arrayName",
  "index": indexExpression,
  "value": valueExpression
}
```

**Semantics**:
- Sets array element at index
- Runtime bounds check
- Out-of-bounds triggers `unreachable`

### 5.4 Return Statement

```json
{
  "statement": "return",
  "value": returnExpression
}
```

Or for void returns:
```json
{
  "statement": "return"
}
```

**Constraints**:
- Return type must match function signature
- Void functions must not return a value
- Non-void functions must return a value

### 5.5 Conditional Statement (If)

```json
{
  "statement": "if",
  "condition": boolExpression,
  "then": [statements],
  "else": [statements]
}
```

**Semantics**:
- Condition must be boolean
- Both branches are optional
- Else branch defaults to empty

### 5.6 Loop Statements

#### 5.6.1 While Loop

```json
{
  "statement": "while",
  "condition": boolExpression,
  "body": [statements]
}
```

**Semantics**:
- Condition evaluated before each iteration
- Body executed while condition is true
- Break and continue supported

#### 5.6.2 For Loop

```json
{
  "statement": "for",
  "variable": "i",
  "type": "int32",
  "start": startExpression,
  "end": endExpression,
  "body": [statements]
}
```

**Semantics**:
- Loop variable is scoped to loop body
- Iteration from start (inclusive) to end (exclusive)
- Start and end are evaluated once before loop

### 5.7 Break and Continue

```json
{"statement": "break"}
{"statement": "continue"}
```

**Constraints**:
- Must appear inside loop body
- Break exits innermost loop
- Continue skips to next iteration

### 5.8 Pattern Matching (Match)

```json
{
  "statement": "match",
  "scrutinee": enumExpression,
  "arms": [
    {
      "pattern": {
        "enum_variant": {
          "enum_name": "Option",
          "variant": "Some",
          "bindings": ["value"]
        }
      },
      "body": [statements]
    }
  ]
}
```

**Semantics**:
- Scrutinee must be enum type
- Each arm pattern matches an enum variant
- Bindings extract variant fields
- First matching arm is executed

**Constraints**:
- All variants should be covered (warning if not)
- Bindings must match variant field count

### 5.9 Print Statement

```json
{
  "statement": "print",
  "value": expression
}
```

**Semantics**:
- Prints value to stdout via WASI `fd_write`
- Supports: int32, int64, float32, float64, bool, string

---

## 6. Functions

### 6.1 Function Declaration

```json
{
  "visibility": "public" | "private",
  "name": "functionName",
  "params": [
    {"name": "param1", "type": "int32"},
    {"name": "param2", "type": "string"}
  ],
  "returns": "int32",
  "requires": [preconditions],
  "ensures": [postconditions],
  "body": [statements]
}
```

### 6.2 Function Visibility

- **public**: Exported from module, callable externally
- **private**: Internal to module

### 6.3 Parameters

**Constraints**:
- Parameter names must be unique
- Parameters are immutable
- Pass-by-value semantics

### 6.4 Return Type

**Constraints**:
- Must be a valid type or `void`
- Non-void functions must return a value in all code paths

### 6.5 Special Functions

#### 6.5.1 Entry Point (_start)

```json
{
  "name": "_start",
  "params": [],
  "returns": "void",
  "visibility": "public"
}
```

**Semantics**:
- WASI entry point
- Called automatically when module is run
- Must be present in executable modules

---

## 7. Design by Contract

### 7.1 Contract Syntax

#### 7.1.1 Preconditions (requires)

```json
"requires": [
  {
    "condition": boolExpression,
    "message": "Error message"
  }
]
```

**Semantics**:
- Checked at function entry
- Must be true before function executes
- Violation triggers runtime error

#### 7.1.2 Postconditions (ensures)

```json
"ensures": [
  {
    "condition": boolExpression,
    "message": "Error message"
  }
]
```

**Semantics**:
- Checked before function return
- Must be true when function completes
- Special variable `result` refers to return value

### 7.2 Contract Modes

#### 7.2.1 Off Mode

```
--contracts off
```

- No contract checking
- Maximum performance
- Use only after verification

#### 7.2.2 Entry Mode

```
--contracts entry
```

- Check preconditions only
- Validates inputs
- Balanced performance

#### 7.2.3 All Mode

```
--contracts all
```

- Check all contracts (preconditions and postconditions)
- Maximum safety
- Development and critical systems

### 7.3 Contract Enforcement

**Runtime Behavior**:
```wasm
(if (i32.eqz (contract_check))
  (then (unreachable)))
```

Contract violations trigger WebAssembly `unreachable` instruction, causing immediate trap.

---

## 8. Formal Verification Rules (R1-R7)

### R1: Non-trivial Contracts

**Rule**: All contracts must reference at least one parameter or variable.

**Rationale**: Trivial contracts (e.g., `true`, `false`, `5 > 3`) provide no meaningful validation.

**Examples**:
```
❌ requires: true
❌ requires: 1 + 1 == 2
✅ requires: x > 0
✅ requires: len(array) > 0
```

**Enforcement**: Compile-time error

### R2: Type Consistency

**Rule**: All expressions and statements must be type-safe.

**Enforcement**: Type checker

**Examples**:
```
❌ int32 + string
❌ bool && int32
✅ int32 + int64
✅ bool && bool
```

### R3: Contract Coverage

**Rule**: Every function must have at least one contract (requires or ensures).

**Rationale**: Enforces Design by Contract discipline.

**Exemptions**: Built-in runtime functions (prefixed with `__`)

**Enforcement**: Compile-time error

### R4: Deterministic Execution

**Rule**: No recursion allowed (direct or indirect).

**Rationale**: Ensures bounded execution time and stack usage.

**Detection**: Call graph analysis

**Enforcement**: Compile-time error

**Examples**:
```
❌ function factorial(n) { return n * factorial(n-1); }
✅ function factorial(n) {
      result = 1;
      for i in 1..=n { result *= i; }
      return result;
    }
```

### R5: Runtime Contract Enforcement

**Rule**: Contract violations must trigger immediate failure (unreachable).

**Implementation**: Code generator injects checks

**WASM Code**:
```wasm
(if (i32.eqz (contract_check))
  (then (unreachable)))
```

### R6: No Tautologies

**Rule**: Contracts must not be tautological (always true/false).

**Detection**: Static analysis with SAT solving

**Examples**:
```
❌ requires: x > 0 || x <= 0  // Always true
❌ requires: x > 0 && x < 0   // Always false
✅ requires: x > 0 && x < 100
```

**Enforcement**: Compile-time warning/error

### R7: Audit Trail Integrity

**Rule**: Critical functions must have cryptographic audit trails.

**Implementation**:
- SHA-256 hash of function body + contracts
- Hash embedded in generated code
- Runtime verification on execution

**Usage**:
```bash
clara program.clara --audit
```

**Hash Computation**:
```rust
SHA256(function_body || requires || ensures)
```

---

## 9. Module System

### 9.1 Module Structure

```json
{
  "module": "moduleName",
  "imports": [
    "wasi_snapshot_preview1::fd_write"
  ],
  "structs": [...],
  "enums": [...],
  "functions": [...]
}
```

### 9.2 Imports

**Syntax**:
```json
"imports": ["module::function"]
```

**Supported Modules**:
- `wasi_snapshot_preview1` (WASI system interface)

### 9.3 Exports

All `public` functions are exported from the WebAssembly module.

---

## 10. WebAssembly Compilation

### 10.1 Type Mapping

| CLARA Type | WASM Type | Representation |
|------------|-----------|----------------|
| `int32` | `i32` | 32-bit signed integer |
| `int64` | `i64` | 64-bit signed integer |
| `float32` | `f32` | IEEE 754 single |
| `float64` | `f64` | IEEE 754 double |
| `bool` | `i32` | 0 = false, 1 = true |
| `string` | `i32` | Pointer to heap |
| `array<T>` | `i32` | Pointer to heap |
| `struct` | `i32` | Pointer to heap |
| `enum` | `i32` | Pointer to heap |

### 10.2 Memory Layout

#### 10.2.1 Linear Memory

```
0x00000000 - 0x0000FFFF : Reserved (64KB)
0x00010000 - ...        : Heap (dynamic allocation)
```

#### 10.2.2 Array Layout

```
[magic: i32][length: i32][elem0: T][elem1: T]...
```

**Magic Number**: `0xCAFEBABE` (array integrity check)

#### 10.2.3 String Layout

```
[length: i32][byte0: u8][byte1: u8]...
```

**Encoding**: UTF-8

### 10.3 Runtime Functions

**Array Runtime**:
- `__array_new(length) -> pointer`
- `__array_get(array, index) -> value`
- `__array_set(array, index, value)`
- `__array_length(array) -> length`

**String Runtime**:
- `__string_length(str) -> length`
- `__string_concat(s1, s2) -> str`
- `__string_compare(s1, s2) -> i32`

**Overflow Detection** (int32):
- `__check_add_overflow_i32(a, b) -> bool`
- `__check_mul_overflow_i32(a, b) -> bool`

### 10.4 Code Generation

#### 10.4.1 Expressions

**Arithmetic**:
```
add(a, b) →
  (local.get $a)
  (local.get $b)
  (i32.add)
```

**Function Call**:
```
call(func, args) →
  (push args...)
  (call $func)
```

#### 10.4.2 Statements

**If Statement**:
```wasm
(local.get $condition)
(if (then
  ...then_body...
) (else
  ...else_body...
))
```

**While Loop**:
```wasm
(block $break
  (loop $continue
    (local.get $condition)
    (i32.eqz)
    (br_if $break)
    ...body...
    (br $continue)
  )
)
```

#### 10.4.3 Contract Checking

```wasm
;; Precondition check
(local.get $param)
(i32.const 0)
(i32.gt_s)
(i32.eqz)
(if (then (unreachable)))

;; Function body
...

;; Postcondition check
(local.get $result)
(i32.const 0)
(i32.ge_s)
(i32.eqz)
(if (then (unreachable)))
```

---

## 11. Runtime Semantics

### 11.1 Execution Model

1. **Load**: WebAssembly module loaded by WASI runtime
2. **Initialize**: Linear memory and tables initialized
3. **Start**: `_start` function called (if present)
4. **Execute**: Function calls execute with contract checks
5. **Terminate**: Normal return or trap (contract violation)

### 11.2 Error Handling

**Contract Violations**: `unreachable` → Runtime trap

**Array Bounds**: `unreachable` → Runtime trap

**Division by Zero**:
- Integer: `unreachable`
- Float: IEEE 754 (Infinity)

### 11.3 Memory Management

CLARA uses an **ownership-based deterministic memory management** system inspired by Rust.

#### 11.3.1 Ownership Model

**Core Principles**:

1. **Single Owner**: Every heap-allocated value has exactly one owner
2. **Scope-Based Lifetime**: Values are automatically deallocated when owner goes out of scope
3. **Move Semantics**: Assignment transfers ownership (no implicit copy for heap types)
4. **Zero-Cost Abstractions**: Compile-time enforcement, minimal runtime overhead

**Example**:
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
  "value": "arr1"  // MOVE: ownership transferred
}
// arr2 now owns the array
// arr1 is INVALID (use triggers compile error)
```

#### 11.3.2 Copy vs Move Types

**Copy Types** (stack-allocated, implicitly copied):
- Primitive types: `int32`, `int64`, `float32`, `float64`, `bool`
- Small structs where all fields are `Copy`

**Move Types** (heap-allocated, ownership transferred):
- `string`
- `array<T>`
- Structs with non-Copy fields
- Enums with non-Copy variants

#### 11.3.3 Borrowing

**Immutable Borrow** (`&T`):
- Read-only access without transferring ownership
- Multiple immutable borrows allowed simultaneously
- Syntax: `"type": "&array<int32>"`

**Mutable Borrow** (`&mut T`):
- Exclusive access for modification
- Only ONE mutable borrow at a time
- Syntax: `"type": "&mut array<int32>"`

**Borrow Rules**:
- Either many `&T` OR one `&mut T` (not both)
- Borrows cannot outlive the owner
- Owner cannot be moved while borrowed

**Example**:
```json
{
  "name": "process",
  "params": [
    {"name": "data", "type": "&array<int32>"}
  ],
  "body": [
    {
      "statement": "print",
      "value": {"call": "__array_length", "args": ["data"]}
    }
  ]
}
// Caller retains ownership, 'process' only borrows
```

#### 11.3.4 Reference Counting Implementation

**Memory Layout**:
```
[refcount: i32][magic: i32][length: i32][data...]
```

**Operations**:
- **Allocation**: RC = 1
- **Borrow**: No RC change (compile-time only)
- **Move**: No RC change (ownership transfer)
- **Clone** (explicit): RC increment
- **Drop**: RC decrement, deallocate if zero

**Automatic Cleanup**:
- Deallocation happens at scope exit (deterministic)
- WebAssembly linear memory is reused
- No garbage collection pauses

#### 11.3.5 Verification Rules

**R8: Ownership Safety**
- ✅ Use after move → Compile error
- ✅ Double move → Compile error
- ✅ Use after scope → Compile error

**R9: Borrow Safety**
- ✅ Multiple mutable borrows → Compile error
- ✅ Mutable + immutable borrow coexistence → Compile error
- ✅ Dangling references → Compile error

**Stack**: WebAssembly call stack (implementation-defined limit)

---

## 12. Standard Library

### 12.1 Built-in Functions

#### 12.1.1 Array Operations

```
__array_new(length: float64) -> array<float64>
__array_get(array: array<T>, index: float64) -> T
__array_set(array: array<T>, index: float64, value: T)
__array_length(array: array<T>) -> float64
```

#### 12.1.2 String Operations

```
__string_length(str: string) -> float64
__string_concat(s1: string, s2: string) -> string
__string_compare(s1: string, s2: string) -> float64
__string_charAt(str: string, index: int32) -> int32
__string_substring(str: string, start: int32, end: int32) -> string
```

#### 12.1.3 Math Operations

```
__float_sqrt(x: float64) -> float64
```

#### 12.1.4 Print (via WASI)

```
print(value: T)  // T = int32 | int64 | float32 | float64 | bool | string
```

---

## Appendix A: Grammar

### A.1 Module Grammar (JSON Schema)

```json
{
  "type": "object",
  "properties": {
    "module": {"type": "string"},
    "imports": {"type": "array", "items": {"type": "string"}},
    "structs": {"type": "array", "items": {"$ref": "#/definitions/Struct"}},
    "enums": {"type": "array", "items": {"$ref": "#/definitions/Enum"}},
    "functions": {"type": "array", "items": {"$ref": "#/definitions/Function"}}
  },
  "required": ["module", "functions"]
}
```

### A.2 Statement Grammar

```ebnf
statement = declare | assign | array_set | return | call
          | if | while | for | break | continue | print | match

declare = "declare" identifier ":" type ["=" expression]

assign = identifier "=" expression

return = "return" [expression]
```

---

## Appendix B: Examples

### B.1 Factorial (Iterative)

```json
{
  "module": "factorial",
  "functions": [{
    "visibility": "public",
    "name": "factorial",
    "params": [{"name": "n", "type": "int32"}],
    "returns": "int32",
    "requires": [
      {"condition": {"operation": "greater_equal", "operands": ["n", 0]}}
    ],
    "ensures": [
      {"condition": {"operation": "greater", "operands": ["result", 0]}}
    ],
    "body": [
      {"statement": "declare", "name": "result", "type": "int32", "value": 1},
      {"statement": "declare", "name": "i", "type": "int32", "value": 1},
      {
        "statement": "for",
        "variable": "i",
        "type": "int32",
        "start": 1,
        "end": {"operation": "add", "operands": ["n", 1]},
        "body": [
          {
            "statement": "assign",
            "name": "result",
            "value": {"operation": "multiply", "operands": ["result", "i"]}
          }
        ]
      },
      {"statement": "return", "value": "result"}
    ]
  }]
}
```

### B.2 Safe Division with Contracts

```json
{
  "name": "safe_divide",
  "params": [
    {"name": "a", "type": "int32"},
    {"name": "b", "type": "int32"}
  ],
  "returns": "int32",
  "requires": [
    {
      "condition": {"operation": "not_equal", "operands": ["b", 0]},
      "message": "Division by zero"
    }
  ],
  "ensures": [
    {
      "condition": {
        "operation": "equal",
        "operands": [
          "result",
          {"operation": "divide", "operands": ["a", "b"]}
        ]
      }
    }
  ],
  "body": [
    {"statement": "return", "value": {"operation": "divide", "operands": ["a", "b"]}}
  ]
}
```

---

## Document History

| Version | Date | Changes |
|---------|------|---------|
| 0.1.0 | 2025-10-22 | Initial specification |

---

**End of Specification**
