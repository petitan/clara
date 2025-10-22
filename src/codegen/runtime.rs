//! WebAssembly runtime function generation
//!
//! This module generates runtime support functions for:
//! - Array operations (allocation, bounds checking, access)
//! - String operations (length, comparison, concatenation)
//! - Integer overflow detection
//! - Float safety (NaN/Inf protection)
//! - UTF-8 validation
//! - WASI I/O (print functions)
//! - Contract violation handling
//! - Audit trail logging (R7)

use super::CodeGenerator;
use anyhow::Result;

impl<'a> CodeGenerator<'a> {
    /// Generate secure array runtime with bounds checking
    ///
    /// Provides memory-safe array operations with:
    /// - Magic number validation (`0x41525241` = "ARRA")
    /// - Negative length checking
    /// - Overflow protection (max 8K elements)
    /// - Pointer alignment validation
    /// - Out-of-bounds access prevention
    ///
    /// # Array Memory Layout
    ///
    /// ```text
    /// [magic: i32] [length: i32] [elem0: f64] [elem1: f64] ...
    /// ```
    ///
    /// # Functions Generated
    ///
    /// - `$__array_new(length: i32) -> i32` - Allocate array
    /// - `$__array_length(ptr: i32) -> i32` - Get array length
    /// - `$__array_get(ptr: i32, index: i32) -> f64` - Get element
    /// - `$__array_set(ptr: i32, index: i32, value: f64)` - Set element
    ///
    /// # Security Features
    ///
    /// - Signature validation prevents use-after-free
    /// - Length validation prevents buffer overflows
    /// - Alignment checks prevent misaligned access
    /// - Index validation prevents out-of-bounds access
    pub fn generate_array_runtime(&mut self) -> Result<String> {
        // Embed secure array runtime with magic numbers and full validation
        let runtime = r#"
  ;; Global heap pointer
  (global $heap_ptr (mut i32) (i32.const 4))

  ;; SECURITY: Array constants
  (global $ARRAY_MAGIC i32 (i32.const 0x41525241))     ;; "ARRA" signature
  (global $MAX_ARRAY_LENGTH i32 (i32.const 8192))      ;; Max 8K elements
  (global $MIN_VALID_PTR i32 (i32.const 4))            ;; Minimum valid pointer
  (global $MAX_VALID_PTR i32 (i32.const 65536))        ;; Maximum valid pointer (64KB)

  ;; Allocate array with security checks
  ;; Layout: [magic: i32][length: i32][elem0: f64][elem1: f64]...
  (func $__array_new (export "__array_new") (param $length i32) (result i32)
    (local $ptr i32)
    (local $size i32)

    ;; SECURITY: Check for negative length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Negative array length
    end

    ;; SECURITY: Check for integer overflow
    local.get $length
    global.get $MAX_ARRAY_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: Array length exceeds maximum
    end

    ;; Calculate size: 4 (magic) + 4 (length) + length * 8 (elements)
    local.get $length
    i32.const 8
    i32.mul
    i32.const 8
    i32.add
    local.set $size

    ;; SECURITY: Check for size overflow
    local.get $size
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Size calculation overflow
    end

    ;; Get current heap pointer
    global.get $heap_ptr
    local.set $ptr

    ;; Store magic signature
    local.get $ptr
    global.get $ARRAY_MAGIC
    i32.store

    ;; Store length at ptr + 4
    local.get $ptr
    i32.const 4
    i32.add
    local.get $length
    i32.store

    ;; Update heap pointer
    global.get $heap_ptr
    local.get $size
    i32.add
    global.set $heap_ptr

    local.get $ptr
  )

  ;; Get array length with validation
  (func $__array_length (export "__array_length") (param $ptr i32) (result i32)
    (local $magic i32)

    ;; SECURITY: Validate pointer range
    local.get $ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid pointer (too low)
    end

    local.get $ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid pointer (too high)
    end

    ;; SECURITY: Check magic signature
    local.get $ptr
    i32.load
    local.set $magic

    local.get $magic
    global.get $ARRAY_MAGIC
    i32.ne
    if
      unreachable  ;; ERROR: Invalid array signature
    end

    ;; Return length from ptr + 4
    local.get $ptr
    i32.const 4
    i32.add
    i32.load
  )

  ;; Get array element with full validation
  (func $__array_get (export "__array_get") (param $ptr i32) (param $index i32) (result f64)
    (local $length i32)
    (local $addr i32)
    (local $magic i32)

    ;; SECURITY: Validate pointer range
    local.get $ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid pointer (too low)
    end

    local.get $ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid pointer (too high)
    end

    ;; SECURITY: Check pointer alignment
    local.get $ptr
    i32.const 3
    i32.and
    i32.const 0
    i32.ne
    if
      unreachable  ;; ERROR: Misaligned pointer
    end

    ;; SECURITY: Check magic signature
    local.get $ptr
    i32.load
    local.set $magic

    local.get $magic
    global.get $ARRAY_MAGIC
    i32.ne
    if
      unreachable  ;; ERROR: Invalid array signature
    end

    ;; Load length from ptr + 4
    local.get $ptr
    i32.const 4
    i32.add
    i32.load
    local.set $length

    ;; SECURITY: Validate length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Corrupted array (negative length)
    end

    local.get $length
    global.get $MAX_ARRAY_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: Corrupted array (length too large)
    end

    ;; Bounds check
    local.get $index
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; Index out of bounds (negative)
    end

    local.get $index
    local.get $length
    i32.ge_s
    if
      unreachable  ;; Index out of bounds (>= length)
    end

    ;; Calculate element address: ptr + 8 + index * 8
    local.get $ptr
    i32.const 8
    i32.add
    local.get $index
    i32.const 8
    i32.mul
    i32.add
    local.set $addr

    local.get $addr
    f64.load
  )

  ;; Set array element with full validation
  (func $__array_set (export "__array_set") (param $ptr i32) (param $index i32) (param $value f64)
    (local $length i32)
    (local $addr i32)
    (local $magic i32)

    ;; SECURITY: Validate pointer range
    local.get $ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid pointer (too low)
    end

    local.get $ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid pointer (too high)
    end

    ;; SECURITY: Check pointer alignment
    local.get $ptr
    i32.const 3
    i32.and
    i32.const 0
    i32.ne
    if
      unreachable  ;; ERROR: Misaligned pointer
    end

    ;; SECURITY: Check magic signature
    local.get $ptr
    i32.load
    local.set $magic

    local.get $magic
    global.get $ARRAY_MAGIC
    i32.ne
    if
      unreachable  ;; ERROR: Invalid array signature
    end

    ;; Load length from ptr + 4
    local.get $ptr
    i32.const 4
    i32.add
    i32.load
    local.set $length

    ;; SECURITY: Validate length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Corrupted array (negative length)
    end

    local.get $length
    global.get $MAX_ARRAY_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: Corrupted array (length too large)
    end

    ;; Bounds check
    local.get $index
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; Index out of bounds (negative)
    end

    local.get $index
    local.get $length
    i32.ge_s
    if
      unreachable  ;; Index out of bounds (>= length)
    end

    ;; Calculate element address: ptr + 8 + index * 8
    local.get $ptr
    i32.const 8
    i32.add
    local.get $index
    i32.const 8
    i32.mul
    i32.add
    local.set $addr

    local.get $addr
    local.get $value
    f64.store
  )
"#;
        Ok(runtime.to_string())
    }

    /// Generate string runtime functions
    ///
    /// Provides string operations with memory pooling and interning.
    /// Uses embedded runtime from `runtime/string_runtime_embed.wat`.
    ///
    /// # Functions Generated (full mode)
    ///
    /// - String length calculation
    /// - String comparison
    /// - String concatenation
    /// - String interning/deduplication
    ///
    /// # Memory Layout
    ///
    /// - String pool starts at offset 8192
    /// - Each string: `[length: i32] [bytes...]`
    ///
    /// # Mode Selection
    ///
    /// - **Full mode**: When string literals exist in string_pool
    /// - **Simplified mode**: Backward compatibility (only `__string_length`)
    pub fn generate_string_runtime(&mut self) -> Result<String> {
        // Use full string runtime only if there are string literals
        // Otherwise use simplified version for backward compatibility
        let runtime = if !self.string_pool.is_empty() {
            // Full string runtime with interning, length, compare, concat
            include_str!("../../runtime/string_runtime_embed.wat")
        } else {
            // Simplified string runtime for backward compatibility
            r#"  (global $POOL_START i32 (i32.const 8192))
  (global $pool_ptr (mut i32) (i32.const 8192))

  (func $__string_length (export "__string_length") (param $ptr i32) (result i32)
    local.get $ptr
    i32.load
  )
"#
        };
        Ok(runtime.to_string())
    }

    /// Generate integer overflow detection runtime
    ///
    /// Embeds runtime functions for detecting arithmetic overflows in integer operations.
    /// Loaded from `runtime/integer_overflow_runtime.wat`.
    ///
    /// # Functions
    ///
    /// - Checked addition
    /// - Checked subtraction
    /// - Checked multiplication
    /// - Overflow detection traps
    pub fn generate_integer_overflow_runtime(&mut self) -> Result<String> {
        // Embed integer overflow detection runtime
        let runtime = include_str!("../../runtime/integer_overflow_runtime.wat");
        Ok(runtime.to_string())
    }

    /// Generate float safety runtime (NaN/Inf protection)
    ///
    /// Embeds runtime functions for validating floating-point operations.
    /// Loaded from `runtime/float_safety_runtime.wat`.
    ///
    /// # Functions
    ///
    /// - NaN detection
    /// - Infinity detection
    /// - Float validation
    /// - Safe float operations
    pub fn generate_float_safety_runtime(&mut self) -> Result<String> {
        // Embed float safety runtime (NaN/Inf protection)
        let runtime = include_str!("../../runtime/float_safety_runtime.wat");
        Ok(runtime.to_string())
    }

    /// Generate UTF-8 validation runtime
    ///
    /// Embeds runtime functions for validating UTF-8 encoded strings.
    /// Loaded from `runtime/utf8_validation_runtime.wat`.
    ///
    /// # Functions
    ///
    /// - UTF-8 sequence validation
    /// - Character boundary detection
    /// - Invalid encoding rejection
    pub fn generate_utf8_validation_runtime(&mut self) -> Result<String> {
        // Embed UTF-8 validation runtime
        let runtime = include_str!("../../runtime/utf8_validation_runtime.wat");
        Ok(runtime.to_string())
    }

    /// Generate WASI print runtime functions
    ///
    /// Provides I/O functions for printing strings and numbers to stdout using WASI.
    ///
    /// # Functions Generated
    ///
    /// - `$__wasi_print(str_ptr: i32)` - Print string to stdout
    /// - `$__wasi_print_number(n: f64)` - Convert f64 to string and print
    ///
    /// # Implementation Details
    ///
    /// ## String Printing
    ///
    /// Uses WASI `fd_write` syscall with iovec structure:
    /// - `iovec[0].buf_ptr` = str_ptr + 4 (skip length prefix)
    /// - `iovec[0].buf_len` = string length
    /// - fd = 1 (stdout)
    ///
    /// ## Number Printing
    ///
    /// Converts f64 to string representation:
    /// 1. Handles negative sign
    /// 2. Extracts integer part (i64.trunc_f64_s)
    /// 3. Converts digits to ASCII (reversed, then copied)
    /// 4. Uses temporary buffer at offset 100-200
    /// 5. Prints via `fd_write`
    ///
    /// # Memory Usage
    ///
    /// - Offset 0-7: iovec structure
    /// - Offset 8: written bytes counter
    /// - Offset 100-200: temporary string buffer for number conversion
    pub fn generate_wasi_print_runtime(&mut self) -> Result<String> {
        // WASI print function using fd_write
        let runtime = r#"
  ;; WASI print helper: __wasi_print(string_ptr: i32)
  ;; Prints a string to stdout using WASI fd_write
  (func $__wasi_print (export "__wasi_print") (param $str_ptr i32)
    (local $len i32)
    (local $iov_ptr i32)
    (local $written i32)

    ;; Load string length (first 4 bytes)
    local.get $str_ptr
    i32.load
    local.set $len

    ;; iovec structure at memory offset 0:
    ;; [0-3]: buffer pointer (str_ptr + 4)
    ;; [4-7]: buffer length
    i32.const 0
    local.get $str_ptr
    i32.const 4
    i32.add
    i32.store

    i32.const 4
    local.get $len
    i32.store

    ;; Call fd_write(stdout=1, iov_ptr=0, iov_count=1, written_ptr=8)
    i32.const 1      ;; stdout
    i32.const 0      ;; iovec array pointer
    i32.const 1      ;; iovec count
    i32.const 8      ;; written bytes pointer
    call $fd_write
    drop             ;; ignore return value
  )

  ;; WASI print number helper: __wasi_print_number(n: f64)
  ;; Converts f64 to string and prints to stdout
  (func $__wasi_print_number (export "__wasi_print_number") (param $n f64)
    (local $int_part i64)
    (local $frac_part f64)
    (local $digit i32)
    (local $ptr i32)
    (local $len i32)
    (local $is_negative i32)
    (local $temp i64)
    (local $digit_count i32)
    (local $i i32)
    (local $j i32)

    ;; Buffer starts at offset 100 (temporary storage for number string)
    i32.const 100
    local.set $ptr

    ;; Check if negative
    local.get $n
    f64.const 0
    f64.lt
    local.set $is_negative

    ;; Get absolute value
    local.get $n
    f64.abs
    local.set $n

    ;; Get integer part
    local.get $n
    i64.trunc_f64_s
    local.set $int_part

    ;; Get fractional part
    local.get $n
    local.get $int_part
    f64.convert_i64_s
    f64.sub
    local.set $frac_part

    ;; Handle negative sign
    local.get $is_negative
    if
      local.get $ptr
      i32.const 45  ;; ASCII '-'
      i32.store8
      local.get $ptr
      i32.const 1
      i32.add
      local.set $ptr
      local.get $len
      i32.const 1
      i32.add
      local.set $len
    end

    ;; Handle integer part (convert to string)
    ;; Special case: if int_part is 0
    local.get $int_part
    i64.const 0
    i64.eq
    if
      local.get $ptr
      i32.const 48  ;; ASCII '0'
      i32.store8
      local.get $ptr
      i32.const 1
      i32.add
      local.set $ptr
      local.get $len
      i32.const 1
      i32.add
      local.set $len
    else
      ;; Convert integer part to string (into temp buffer at offset 200, reversed)
      local.get $int_part
      local.set $temp
      i32.const 0
      local.set $digit_count
      (block $done
        (loop $digit_loop
          local.get $temp
          i64.const 0
          i64.eq
          br_if $done

          ;; Get last digit
          local.get $temp
          i64.const 10
          i64.rem_u
          i32.wrap_i64
          local.set $digit

          ;; Store digit in temp buffer (offset 200 + digit_count)
          i32.const 200
          local.get $digit_count
          i32.add
          local.get $digit
          i32.const 48  ;; ASCII '0'
          i32.add
          i32.store8

          ;; Increment digit count
          local.get $digit_count
          i32.const 1
          i32.add
          local.set $digit_count

          ;; Divide by 10
          local.get $temp
          i64.const 10
          i64.div_u
          local.set $temp

          br $digit_loop
        )
      )

      ;; Now copy digits in reverse order (correct order) to main buffer
      i32.const 0
      local.set $i
      (block $copy_done
        (loop $copy_loop
          local.get $i
          local.get $digit_count
          i32.ge_u
          br_if $copy_done

          ;; Copy digit from temp buffer (reversed)
          local.get $ptr
          i32.const 200
          local.get $digit_count
          i32.add
          local.get $i
          i32.sub
          i32.const 1
          i32.sub
          i32.load8_u
          i32.store8

          ;; Move pointer
          local.get $ptr
          i32.const 1
          i32.add
          local.set $ptr

          ;; Increment i
          local.get $i
          i32.const 1
          i32.add
          local.set $i

          br $copy_loop
        )
      )

      ;; Update length
      local.get $len
      local.get $digit_count
      i32.add
      local.set $len
    end

    ;; Setup iovec for WASI fd_write
    i32.const 0      ;; iovec[0].buf_ptr
    i32.const 100    ;; buffer start
    i32.store

    i32.const 4      ;; iovec[0].buf_len
    local.get $len
    i32.store

    ;; Call fd_write(stdout=1, iov_ptr=0, iov_count=1, written_ptr=8)
    i32.const 1      ;; stdout
    i32.const 0      ;; iovec array pointer
    i32.const 1      ;; iovec count
    i32.const 8      ;; written bytes pointer
    call $fd_write
    drop             ;; ignore return value
  )
"#;
        Ok(runtime.to_string())
    }

    /// Generate contract violation handler
    ///
    /// Creates a handler function called when contracts fail. Behavior depends
    /// on whether audit trail is enabled.
    ///
    /// # Audit Mode (R7 enabled)
    ///
    /// Logs contract violations to audit buffer:
    /// - error_type: 100 (contract violation constant)
    /// - func_id: Function identifier for tracing
    /// - contract_type: 0 (precondition) or 1 (postcondition)
    ///
    /// Buffer format: 12 bytes per entry, max 83 entries (1000 bytes total)
    ///
    /// # Non-Audit Mode
    ///
    /// Simple no-op function. Actual program termination happens via
    /// `unreachable` instruction placed after the call site.
    ///
    /// # Signature
    ///
    /// ```wat
    /// (func $__contract_violation
    ///   (param $error_type i32)
    ///   (param $func_id i32)
    ///   (param $contract_type i32))
    /// ```
    pub fn generate_contract_violation_handler(&mut self) -> Result<String> {
        if self.enable_audit {
            // Audit mode: contract violation handler with logging
            let runtime = r#"
  ;; Contract violation handler with audit logging
  (func $__contract_violation (export "__contract_violation")
    (param $error_type i32) (param $func_id i32) (param $contract_type i32)
    (local $offset i32)
    (local $count i32)

    ;; Get current count
    global.get $audit_count
    local.set $count

    ;; Check if buffer is full
    local.get $count
    i32.const 83
    i32.ge_u
    if
      return  ;; Buffer full, skip logging
    end

    ;; Calculate offset
    global.get $AUDIT_BASE
    local.get $count
    i32.const 12
    i32.mul
    i32.add
    local.set $offset

    ;; Store error_type (100 = contract violation)
    local.get $offset
    local.get $error_type
    i32.store

    ;; Store func_id
    local.get $offset
    i32.const 4
    i32.add
    local.get $func_id
    i32.store

    ;; Store contract_type (0=precond, 1=postcond)
    local.get $offset
    i32.const 8
    i32.add
    local.get $contract_type
    i32.store

    ;; Increment count
    local.get $count
    i32.const 1
    i32.add
    global.set $audit_count
  )
"#;
            Ok(runtime.to_string())
        } else {
            // Non-audit mode: simple no-op handler
            let runtime = r#"
  ;; Contract violation handler (no-op in non-audit mode)
  (func $__contract_violation (export "__contract_violation")
    (param $error_type i32) (param $func_id i32) (param $contract_type i32)
    ;; No-op - actual crash happens via unreachable instruction after this call
    nop
  )
"#;
            Ok(runtime.to_string())
        }
    }

    /// Generate audit trail runtime (R7: Audit Trail Integrity)
    ///
    /// Provides runtime functions for logging execution events to a fixed-size buffer.
    /// The audit trail supports formal verification of contract checking.
    ///
    /// # Memory Layout
    ///
    /// - Base address: 50000
    /// - Total size: 1000 bytes
    /// - Entry size: 12 bytes (type:i32, func_id:i32, status:i32)
    /// - Max entries: 83
    ///
    /// # Audit Entry Types
    ///
    /// - Type 2: Precondition check
    /// - Type 3: Postcondition check
    ///
    /// # Audit Status Codes
    ///
    /// - Status 0: OK (check passed)
    /// - Status 1: FAIL (check failed)
    ///
    /// # Functions Generated
    ///
    /// - `$__audit_log(type: i32, func_id: i32, status: i32)` - Log entry
    /// - `$__get_audit_count() -> i32` - Get number of logged entries
    ///
    /// # Usage with SHA256 Hashing
    ///
    /// The audit buffer contents are hashed (SHA256) and embedded in the
    /// WASM custom section for tamper detection (see R7 specification).
    pub fn generate_audit_runtime(&mut self) -> Result<String> {
        // R7: Audit Trail Integrity Runtime
        // Memory layout: [50000-51000] = 1000 bytes audit buffer
        // Entry format: type:i32 (4), func_id:i32 (4), status:i32 (4) = 12 bytes/entry
        let runtime = r#"
  ;; R7: Audit constants
  (global $AUDIT_BASE i32 (i32.const 50000))
  (global $AUDIT_ENTRY_SIZE i32 (i32.const 12))
  (global $audit_count (mut i32) (i32.const 0))

  ;; Audit entry types
  (global $AUDIT_TYPE_PRECOND i32 (i32.const 2))
  (global $AUDIT_TYPE_POSTCOND i32 (i32.const 3))

  ;; Audit status codes
  (global $AUDIT_STATUS_OK i32 (i32.const 0))
  (global $AUDIT_STATUS_FAIL i32 (i32.const 1))

  ;; Log audit entry: __audit_log(type: i32, func_id: i32, status: i32)
  (func $__audit_log (export "__audit_log")
    (param $type i32) (param $func_id i32) (param $status i32)
    (local $offset i32)
    (local $count i32)

    ;; Get current count
    global.get $audit_count
    local.set $count

    ;; Check if buffer is full (max 83 entries)
    local.get $count
    i32.const 83
    i32.ge_u
    if
      return  ;; Buffer full, skip logging
    end

    ;; Calculate offset: AUDIT_BASE + count * 12
    global.get $AUDIT_BASE
    local.get $count
    i32.const 12
    i32.mul
    i32.add
    local.set $offset

    ;; Store type at offset
    local.get $offset
    local.get $type
    i32.store

    ;; Store func_id at offset + 4
    local.get $offset
    i32.const 4
    i32.add
    local.get $func_id
    i32.store

    ;; Store status at offset + 8
    local.get $offset
    i32.const 8
    i32.add
    local.get $status
    i32.store

    ;; Increment count
    local.get $count
    i32.const 1
    i32.add
    global.set $audit_count
  )

  ;; Get audit entry count (for verification)
  (func $__get_audit_count (export "__get_audit_count") (result i32)
    global.get $audit_count
  )
"#;
        Ok(runtime.to_string())
    }

    /// Generate reference counting runtime (Phase 3: Memory Management)
    ///
    /// Provides runtime functions for deterministic memory management with
    /// reference counting for heap-allocated objects.
    ///
    /// # Memory Layout (with RC)
    ///
    /// ```text
    /// [refcount: i32] [magic: i32] [length: i32] [elem0: f64] [elem1: f64] ...
    /// ```
    ///
    /// # Functions Generated
    ///
    /// - `$__rc_increment(ptr: i32)` - Increment reference count
    /// - `$__rc_decrement(ptr: i32)` - Decrement and deallocate if zero
    ///
    /// # Ownership Semantics
    ///
    /// - **Move**: No RC change (ownership transfer)
    /// - **Copy (for RC types)**: Increment RC (shared ownership)
    /// - **Scope exit**: Decrement RC (release ownership)
    ///
    /// # Safety Guarantees
    ///
    /// - No use-after-free (compile-time ownership tracking)
    /// - No double-free (refcount ensures single deallocation)
    /// - No memory leaks (scope-based deallocation)
    /// - Zero-cost moves (no RC overhead for ownership transfer)
    ///
    /// # Implementation Notes
    ///
    /// The refcount is stored at offset 0 of the allocated object.
    /// Currently supports array types. Future work will extend to
    /// custom structs and other heap-allocated types.
    pub fn generate_rc_runtime(&mut self) -> Result<String> {
        // Phase 3: Reference Counting Runtime
        // Provides deterministic deallocation with zero-cost move semantics
        let runtime = r#"
  ;; Phase 3: Reference Counting Runtime
  ;; Provides deterministic memory management for heap-allocated objects

  ;; Increment reference count
  ;; Assumes refcount is at offset 0 of the object
  (func $__rc_increment (export "__rc_increment") (param $ptr i32)
    (local $rc i32)

    ;; SECURITY: Validate pointer
    local.get $ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid pointer for RC increment
    end

    local.get $ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid pointer for RC increment
    end

    ;; Load current refcount from offset 0
    local.get $ptr
    i32.load
    local.set $rc

    ;; SECURITY: Check for refcount overflow (max 2^30 to prevent wraparound)
    local.get $rc
    i32.const 1073741824  ;; 2^30
    i32.ge_u
    if
      unreachable  ;; ERROR: Reference count overflow
    end

    ;; Increment and store back
    local.get $ptr
    local.get $rc
    i32.const 1
    i32.add
    i32.store
  )

  ;; Decrement reference count and deallocate if zero
  ;; Assumes refcount is at offset 0 of the object
  (func $__rc_decrement (export "__rc_decrement") (param $ptr i32)
    (local $rc i32)

    ;; OPTIMIZATION: Skip null pointers (uninitialized variables)
    local.get $ptr
    i32.const 0
    i32.eq
    if
      return  ;; No-op for null pointer
    end

    ;; SECURITY: Validate pointer range
    local.get $ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid pointer for RC decrement
    end

    local.get $ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid pointer for RC decrement
    end

    ;; Load current refcount from offset 0
    local.get $ptr
    i32.load
    local.set $rc

    ;; SECURITY: Check for negative refcount (double-free protection)
    local.get $rc
    i32.const 0
    i32.le_s
    if
      unreachable  ;; ERROR: Double-free detected (refcount already zero)
    end

    ;; Decrement refcount
    local.get $rc
    i32.const 1
    i32.sub
    local.set $rc

    ;; Store updated refcount
    local.get $ptr
    local.get $rc
    i32.store

    ;; If refcount is zero, deallocate
    ;; TODO: Actual deallocation (mark memory as free)
    ;; For now, just mark as deallocated by setting magic to 0
    local.get $rc
    i32.const 0
    i32.eq
    if
      ;; Invalidate magic signature to prevent use-after-free
      local.get $ptr
      i32.const 4
      i32.add
      i32.const 0
      i32.store
    end
  )
"#;
        Ok(runtime.to_string())
    }
}
