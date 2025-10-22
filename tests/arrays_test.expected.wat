(module
  ;; Memory for arrays and strings
  (memory (export "memory") 1)

  ;; Array Runtime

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
  ;; String Runtime
  (global $POOL_START i32 (i32.const 8192))
  (global $pool_ptr (mut i32) (i32.const 8192))

  (func $__string_length (export "__string_length") (param $ptr i32) (result i32)
    local.get $ptr
    i32.load
  )
  ;; Integer Overflow Detection Runtime
;; ========================================================================
;; INTEGER OVERFLOW DETECTION RUNTIME
;; ========================================================================
;; Defense-in-depth overflow protection for integer arithmetic
;; All operations trap on overflow/underflow instead of wrapping silently

;; ========================================================================
;; i32 CHECKED OPERATIONS
;; ========================================================================

;; Checked i32 addition: trap on overflow
;; Algorithm: (a>0 && b>0 && res<0) || (a<0 && b<0 && res>=0) = overflow
(func $i32_add_checked (param $a i32) (param $b i32) (result i32)
  (local $result i32)

  ;; Perform addition
  local.get $a
  local.get $b
  i32.add
  local.set $result

  ;; Check for positive overflow: (a > 0 && b > 0 && result < 0)
  local.get $a
  i32.const 0
  i32.gt_s

  local.get $b
  i32.const 0
  i32.gt_s
  i32.and

  local.get $result
  i32.const 0
  i32.lt_s
  i32.and

  ;; Check for negative overflow: (a < 0 && b < 0 && result >= 0)
  local.get $a
  i32.const 0
  i32.lt_s

  local.get $b
  i32.const 0
  i32.lt_s
  i32.and

  local.get $result
  i32.const 0
  i32.ge_s
  i32.and

  ;; If either overflow condition is true, trap
  i32.or
  if
    unreachable  ;; TRAP: Integer overflow in i32 addition
  end

  local.get $result
)

;; Checked i32 subtraction: trap on underflow
;; Algorithm: (a>=0 && b<0 && res<0) || (a<0 && b>0 && res>=0) = overflow
(func $i32_sub_checked (param $a i32) (param $b i32) (result i32)
  (local $result i32)

  ;; Perform subtraction
  local.get $a
  local.get $b
  i32.sub
  local.set $result

  ;; Check for positive overflow: (a >= 0 && b < 0 && result < 0)
  local.get $a
  i32.const 0
  i32.ge_s

  local.get $b
  i32.const 0
  i32.lt_s
  i32.and

  local.get $result
  i32.const 0
  i32.lt_s
  i32.and

  ;; Check for negative overflow: (a < 0 && b > 0 && result >= 0)
  local.get $a
  i32.const 0
  i32.lt_s

  local.get $b
  i32.const 0
  i32.gt_s
  i32.and

  local.get $result
  i32.const 0
  i32.ge_s
  i32.and

  ;; If either overflow condition is true, trap
  i32.or
  if
    unreachable  ;; TRAP: Integer underflow in i32 subtraction
  end

  local.get $result
)

;; Checked i32 multiplication: trap on overflow
;; Algorithm: Check if (result / b) != a, which means overflow occurred
(func $i32_mul_checked (param $a i32) (param $b i32) (result i32)
  (local $result i32)

  ;; Handle special case: multiplication by 0 is always safe
  local.get $a
  i32.const 0
  i32.eq
  local.get $b
  i32.const 0
  i32.eq
  i32.or
  if
    i32.const 0
    return
  end

  ;; Perform multiplication
  local.get $a
  local.get $b
  i32.mul
  local.set $result

  ;; Check overflow: (result / b) != a
  local.get $result
  local.get $b
  i32.div_s

  local.get $a
  i32.ne
  if
    unreachable  ;; TRAP: Integer overflow in i32 multiplication
  end

  local.get $result
)

;; Checked i32 division: trap on division by zero
;; Note: WASM already traps on div by zero, but we make it explicit
(func $i32_div_checked (param $a i32) (param $b i32) (result i32)
  ;; Check for division by zero
  local.get $b
  i32.const 0
  i32.eq
  if
    unreachable  ;; TRAP: Division by zero
  end

  ;; Check for i32::MIN / -1 overflow (special case in i32)
  local.get $a
  i32.const -2147483648  ;; i32::MIN
  i32.eq

  local.get $b
  i32.const -1
  i32.eq
  i32.and
  if
    unreachable  ;; TRAP: Integer overflow (i32::MIN / -1)
  end

  ;; Safe to divide
  local.get $a
  local.get $b
  i32.div_s
)

;; Checked i32 modulo: trap on division by zero
(func $i32_rem_checked (param $a i32) (param $b i32) (result i32)
  ;; Check for modulo by zero
  local.get $b
  i32.const 0
  i32.eq
  if
    unreachable  ;; TRAP: Modulo by zero
  end

  ;; Safe to modulo
  local.get $a
  local.get $b
  i32.rem_s
)

;; ========================================================================
;; i64 CHECKED OPERATIONS
;; ========================================================================

;; Checked i64 addition: trap on overflow
(func $i64_add_checked (param $a i64) (param $b i64) (result i64)
  (local $result i64)

  ;; Perform addition
  local.get $a
  local.get $b
  i64.add
  local.set $result

  ;; Check for positive overflow: (a > 0 && b > 0 && result < 0)
  local.get $a
  i64.const 0
  i64.gt_s

  local.get $b
  i64.const 0
  i64.gt_s
  i32.and

  local.get $result
  i64.const 0
  i64.lt_s
  i32.and

  ;; Check for negative overflow: (a < 0 && b < 0 && result >= 0)
  local.get $a
  i64.const 0
  i64.lt_s

  local.get $b
  i64.const 0
  i64.lt_s
  i32.and

  local.get $result
  i64.const 0
  i64.ge_s
  i32.and

  ;; If either overflow condition is true, trap
  i32.or
  if
    unreachable  ;; TRAP: Integer overflow in i64 addition
  end

  local.get $result
)

;; Checked i64 subtraction: trap on underflow
(func $i64_sub_checked (param $a i64) (param $b i64) (result i64)
  (local $result i64)

  ;; Perform subtraction
  local.get $a
  local.get $b
  i64.sub
  local.set $result

  ;; Check for positive overflow: (a >= 0 && b < 0 && result < 0)
  local.get $a
  i64.const 0
  i64.ge_s

  local.get $b
  i64.const 0
  i64.lt_s
  i32.and

  local.get $result
  i64.const 0
  i64.lt_s
  i32.and

  ;; Check for negative overflow: (a < 0 && b > 0 && result >= 0)
  local.get $a
  i64.const 0
  i64.lt_s

  local.get $b
  i64.const 0
  i64.gt_s
  i32.and

  local.get $result
  i64.const 0
  i64.ge_s
  i32.and

  ;; If either overflow condition is true, trap
  i32.or
  if
    unreachable  ;; TRAP: Integer underflow in i64 subtraction
  end

  local.get $result
)

;; Checked i64 multiplication: trap on overflow
(func $i64_mul_checked (param $a i64) (param $b i64) (result i64)
  (local $result i64)

  ;; Handle special case: multiplication by 0 is always safe
  local.get $a
  i64.const 0
  i64.eq
  local.get $b
  i64.const 0
  i64.eq
  i32.or
  if
    i64.const 0
    return
  end

  ;; Perform multiplication
  local.get $a
  local.get $b
  i64.mul
  local.set $result

  ;; Check overflow: (result / b) != a
  local.get $result
  local.get $b
  i64.div_s

  local.get $a
  i64.ne
  if
    unreachable  ;; TRAP: Integer overflow in i64 multiplication
  end

  local.get $result
)

;; Checked i64 division: trap on division by zero
(func $i64_div_checked (param $a i64) (param $b i64) (result i64)
  ;; Check for division by zero
  local.get $b
  i64.const 0
  i64.eq
  if
    unreachable  ;; TRAP: Division by zero
  end

  ;; Check for i64::MIN / -1 overflow
  local.get $a
  i64.const -9223372036854775808  ;; i64::MIN
  i64.eq

  local.get $b
  i64.const -1
  i64.eq
  i32.and
  if
    unreachable  ;; TRAP: Integer overflow (i64::MIN / -1)
  end

  ;; Safe to divide
  local.get $a
  local.get $b
  i64.div_s
)

;; Checked i64 modulo: trap on division by zero
(func $i64_rem_checked (param $a i64) (param $b i64) (result i64)
  ;; Check for modulo by zero
  local.get $b
  i64.const 0
  i64.eq
  if
    unreachable  ;; TRAP: Modulo by zero
  end

  ;; Safe to modulo
  local.get $a
  local.get $b
  i64.rem_s
)
  ;; Float Safety Runtime (NaN/Inf protection)
  ;; Float Safety Runtime - NaN and Infinity protection
  ;; SECURITY: These functions validate floating-point operations

  ;; Check if a float64 is NaN
  (func $__float_is_nan (param $val f64) (result i32)
    local.get $val
    local.get $val
    f64.ne  ;; NaN != NaN returns true
  )

  ;; Check if a float64 is Infinity (positive or negative)
  (func $__float_is_inf (param $val f64) (result i32)
    local.get $val
    f64.abs
    f64.const inf
    f64.eq
  )

  ;; Safe division: __float_div_checked(a: f64, b: f64) -> f64
  (func $__float_div_checked (param $a f64) (param $b f64) (result f64)
    (local $result f64)

    ;; SECURITY: Check for division by zero
    local.get $b
    f64.const 0.0
    f64.eq
    if
      unreachable  ;; ERROR: Division by zero
    end

    ;; SECURITY: Check for zero divided by zero (NaN)
    local.get $a
    f64.const 0.0
    f64.eq
    local.get $b
    f64.const 0.0
    f64.eq
    i32.and
    if
      unreachable  ;; ERROR: 0/0 produces NaN
    end

    ;; Perform division
    local.get $a
    local.get $b
    f64.div
    local.set $result

    ;; SECURITY: Check result for NaN
    local.get $result
    call $__float_is_nan
    if
      unreachable  ;; ERROR: Division produced NaN
    end

    ;; SECURITY: Check result for Infinity
    local.get $result
    call $__float_is_inf
    if
      unreachable  ;; ERROR: Division produced Infinity
    end

    local.get $result
  )

  ;; Safe square root: __float_sqrt(x: f64) -> f64
  (func $__float_sqrt (param $x f64) (result f64)
    (local $result f64)

    ;; SECURITY: Check for negative input
    local.get $x
    f64.const 0.0
    f64.lt
    if
      unreachable  ;; ERROR: Square root of negative number
    end

    ;; Calculate square root
    local.get $x
    f64.sqrt
    local.set $result

    ;; SECURITY: Check result for NaN (should not happen if input >= 0)
    local.get $result
    call $__float_is_nan
    if
      unreachable  ;; ERROR: Square root produced NaN
    end

    local.get $result
  )

  ;; Safe addition: __float_add_checked(a: f64, b: f64) -> f64
  (func $__float_add_checked (param $a f64) (param $b f64) (result f64)
    (local $result f64)

    ;; Perform addition
    local.get $a
    local.get $b
    f64.add
    local.set $result

    ;; SECURITY: Check result for NaN
    local.get $result
    call $__float_is_nan
    if
      unreachable  ;; ERROR: Addition produced NaN
    end

    ;; SECURITY: Check result for Infinity
    local.get $result
    call $__float_is_inf
    if
      unreachable  ;; ERROR: Addition produced Infinity
    end

    local.get $result
  )

  ;; Safe subtraction: __float_sub_checked(a: f64, b: f64) -> f64
  (func $__float_sub_checked (param $a f64) (param $b f64) (result f64)
    (local $result f64)

    ;; Perform subtraction
    local.get $a
    local.get $b
    f64.sub
    local.set $result

    ;; SECURITY: Check result for NaN
    local.get $result
    call $__float_is_nan
    if
      unreachable  ;; ERROR: Subtraction produced NaN
    end

    ;; SECURITY: Check result for Infinity
    local.get $result
    call $__float_is_inf
    if
      unreachable  ;; ERROR: Subtraction produced Infinity
    end

    local.get $result
  )

  ;; Safe multiplication: __float_mul_checked(a: f64, b: f64) -> f64
  (func $__float_mul_checked (param $a f64) (param $b f64) (result f64)
    (local $result f64)

    ;; Perform multiplication
    local.get $a
    local.get $b
    f64.mul
    local.set $result

    ;; SECURITY: Check result for NaN
    local.get $result
    call $__float_is_nan
    if
      unreachable  ;; ERROR: Multiplication produced NaN
    end

    ;; SECURITY: Check result for Infinity
    local.get $result
    call $__float_is_inf
    if
      unreachable  ;; ERROR: Multiplication produced Infinity
    end

    local.get $result
  )
  ;; UTF-8 Validation Runtime
  ;; UTF-8 Validation Runtime
  ;; SECURITY: Validates UTF-8 encoding compliance

  ;; UTF-8 format:
  ;; 1-byte: 0xxxxxxx (0x00-0x7F)
  ;; 2-byte: 110xxxxx 10xxxxxx (0xC0-0xDF, 0x80-0xBF)
  ;; 3-byte: 1110xxxx 10xxxxxx 10xxxxxx (0xE0-0xEF, 0x80-0xBF, 0x80-0xBF)
  ;; 4-byte: 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx (0xF0-0xF7, 0x80-0xBF, 0x80-0xBF, 0x80-0xBF)

  ;; Validate UTF-8 string: __string_validate_utf8(str_ptr: i32, length: i32) -> i32
  ;; Returns 1 if valid, 0 if invalid (triggers unreachable on invalid)
  (func $__string_validate_utf8 (export "__string_validate_utf8") (param $str_ptr i32) (param $length i32) (result i32)
    (local $i i32)
    (local $byte i32)
    (local $byte2 i32)
    (local $byte3 i32)
    (local $byte4 i32)

    ;; SECURITY: Check for null pointer
    local.get $str_ptr
    i32.const 0
    i32.eq
    if
      unreachable  ;; ERROR: Null string pointer
    end

    ;; SECURITY: Check for negative length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Negative string length
    end

    ;; Iterate through string bytes
    i32.const 0
    local.set $i

    (block $validation_done
      (loop $validation_loop
        ;; Check if we've reached the end
        local.get $i
        local.get $length
        i32.ge_u
        br_if $validation_done

        ;; Load current byte
        local.get $str_ptr
        local.get $i
        i32.add
        i32.load8_u
        local.set $byte

        ;; 1-byte sequence (ASCII): 0xxxxxxx
        local.get $byte
        i32.const 0x80
        i32.lt_u
        if
          ;; Valid ASCII character
          local.get $i
          i32.const 1
          i32.add
          local.set $i
          br $validation_loop
        end

        ;; 2-byte sequence: 110xxxxx 10xxxxxx
        local.get $byte
        i32.const 0xC0
        i32.ge_u
        local.get $byte
        i32.const 0xE0
        i32.lt_u
        i32.and
        if
          ;; Check if we have enough bytes
          local.get $i
          i32.const 1
          i32.add
          local.get $length
          i32.ge_u
          if
            unreachable  ;; ERROR: Truncated UTF-8 sequence
          end

          ;; Load second byte
          local.get $str_ptr
          local.get $i
          i32.const 1
          i32.add
          i32.add
          i32.load8_u
          local.set $byte2

          ;; Validate second byte (must be 10xxxxxx)
          local.get $byte2
          i32.const 0x80
          i32.lt_u
          local.get $byte2
          i32.const 0xC0
          i32.ge_u
          i32.or
          if
            unreachable  ;; ERROR: Invalid UTF-8 continuation byte
          end

          ;; SECURITY: Check for overlong encoding (must be >= 0x80)
          local.get $byte
          i32.const 0x1F
          i32.and
          i32.const 6
          i32.shl
          local.get $byte2
          i32.const 0x3F
          i32.and
          i32.or
          i32.const 0x80
          i32.lt_u
          if
            unreachable  ;; ERROR: Overlong UTF-8 encoding
          end

          local.get $i
          i32.const 2
          i32.add
          local.set $i
          br $validation_loop
        end

        ;; 3-byte sequence: 1110xxxx 10xxxxxx 10xxxxxx
        local.get $byte
        i32.const 0xE0
        i32.ge_u
        local.get $byte
        i32.const 0xF0
        i32.lt_u
        i32.and
        if
          ;; Check if we have enough bytes
          local.get $i
          i32.const 2
          i32.add
          local.get $length
          i32.ge_u
          if
            unreachable  ;; ERROR: Truncated UTF-8 sequence
          end

          ;; Load second and third bytes
          local.get $str_ptr
          local.get $i
          i32.const 1
          i32.add
          i32.add
          i32.load8_u
          local.set $byte2

          local.get $str_ptr
          local.get $i
          i32.const 2
          i32.add
          i32.add
          i32.load8_u
          local.set $byte3

          ;; Validate continuation bytes
          local.get $byte2
          i32.const 0x80
          i32.lt_u
          local.get $byte2
          i32.const 0xC0
          i32.ge_u
          i32.or
          if
            unreachable  ;; ERROR: Invalid UTF-8 continuation byte
          end

          local.get $byte3
          i32.const 0x80
          i32.lt_u
          local.get $byte3
          i32.const 0xC0
          i32.ge_u
          i32.or
          if
            unreachable  ;; ERROR: Invalid UTF-8 continuation byte
          end

          ;; SECURITY: Check for overlong encoding (must be >= 0x800)
          local.get $byte
          i32.const 0x0F
          i32.and
          i32.const 12
          i32.shl
          local.get $byte2
          i32.const 0x3F
          i32.and
          i32.const 6
          i32.shl
          i32.or
          local.get $byte3
          i32.const 0x3F
          i32.and
          i32.or
          i32.const 0x800
          i32.lt_u
          if
            unreachable  ;; ERROR: Overlong UTF-8 encoding
          end

          local.get $i
          i32.const 3
          i32.add
          local.set $i
          br $validation_loop
        end

        ;; 4-byte sequence: 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx
        local.get $byte
        i32.const 0xF0
        i32.ge_u
        local.get $byte
        i32.const 0xF8
        i32.lt_u
        i32.and
        if
          ;; Check if we have enough bytes
          local.get $i
          i32.const 3
          i32.add
          local.get $length
          i32.ge_u
          if
            unreachable  ;; ERROR: Truncated UTF-8 sequence
          end

          ;; Load continuation bytes
          local.get $str_ptr
          local.get $i
          i32.const 1
          i32.add
          i32.add
          i32.load8_u
          local.set $byte2

          local.get $str_ptr
          local.get $i
          i32.const 2
          i32.add
          i32.add
          i32.load8_u
          local.set $byte3

          local.get $str_ptr
          local.get $i
          i32.const 3
          i32.add
          i32.add
          i32.load8_u
          local.set $byte4

          ;; Validate continuation bytes
          local.get $byte2
          i32.const 0x80
          i32.lt_u
          local.get $byte2
          i32.const 0xC0
          i32.ge_u
          i32.or
          if
            unreachable  ;; ERROR: Invalid UTF-8 continuation byte
          end

          local.get $byte3
          i32.const 0x80
          i32.lt_u
          local.get $byte3
          i32.const 0xC0
          i32.ge_u
          i32.or
          if
            unreachable  ;; ERROR: Invalid UTF-8 continuation byte
          end

          local.get $byte4
          i32.const 0x80
          i32.lt_u
          local.get $byte4
          i32.const 0xC0
          i32.ge_u
          i32.or
          if
            unreachable  ;; ERROR: Invalid UTF-8 continuation byte
          end

          ;; SECURITY: Check for overlong encoding (must be >= 0x10000)
          local.get $byte
          i32.const 0x07
          i32.and
          i32.const 18
          i32.shl
          local.get $byte2
          i32.const 0x3F
          i32.and
          i32.const 12
          i32.shl
          i32.or
          local.get $byte3
          i32.const 0x3F
          i32.and
          i32.const 6
          i32.shl
          i32.or
          local.get $byte4
          i32.const 0x3F
          i32.and
          i32.or
          i32.const 0x10000
          i32.lt_u
          if
            unreachable  ;; ERROR: Overlong UTF-8 encoding
          end

          ;; SECURITY: Check for values above Unicode max (0x10FFFF)
          local.get $byte
          i32.const 0x07
          i32.and
          i32.const 18
          i32.shl
          local.get $byte2
          i32.const 0x3F
          i32.and
          i32.const 12
          i32.shl
          i32.or
          local.get $byte3
          i32.const 0x3F
          i32.and
          i32.const 6
          i32.shl
          i32.or
          local.get $byte4
          i32.const 0x3F
          i32.and
          i32.or
          i32.const 0x10FFFF
          i32.gt_u
          if
            unreachable  ;; ERROR: Invalid Unicode codepoint (> 0x10FFFF)
          end

          local.get $i
          i32.const 4
          i32.add
          local.set $i
          br $validation_loop
        end

        ;; If we reach here, the byte is invalid
        unreachable  ;; ERROR: Invalid UTF-8 byte sequence
      )
    )

    ;; String is valid UTF-8
    i32.const 1
  )
  ;; Contract violation handler

  ;; Contract violation handler (no-op in non-audit mode)
  (func $__contract_violation (export "__contract_violation")
    (param $error_type i32) (param $func_id i32) (param $contract_type i32)
    ;; No-op - actual crash happens via unreachable instruction after this call
    nop
  )
  ;; Phase 3: Reference Counting Runtime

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
  (func $sum_array (export "sum_array") (result f64)
    (local $result f64)
    (local $arr_0 f64)
    (local $arr_1 f64)
    (local $arr_2 f64)
    (local $arr_3 f64)
    (local $arr_4 f64)
    (local $sum f64)
    ;; BODY
    f64.const 1
    local.set $arr_0
    f64.const 2
    local.set $arr_1
    f64.const 3
    local.set $arr_2
    f64.const 4
    local.set $arr_3
    f64.const 5
    local.set $arr_4
    f64.const 0
    local.set $sum
    local.get $sum
    local.get $arr_0
    f64.add
    local.set $sum
    local.get $sum
    local.get $arr_1
    f64.add
    local.set $sum
    local.get $sum
    local.get $arr_2
    f64.add
    local.set $sum
    local.get $sum
    local.get $arr_3
    f64.add
    local.set $sum
    local.get $sum
    local.get $arr_4
    f64.add
    local.set $sum
    local.get $sum
    local.set $result
    ;; POSTCONDITION: result == 15
    local.get $result
    f64.const 15
    f64.ne
    if
      ;; Log contract violation details
      i32.const 100
      i32.const 0  ;; func_id: sum_array
      i32.const 1  ;; POSTCONDITION
      call $__contract_violation
      unreachable  ;; Contract violation: Sum of [1,2,3,4,5] must be 15
    end
    ;; POSTCONDITION: result == sum
    local.get $result
    local.get $sum
    f64.ne
    if
      ;; Log contract violation details
      i32.const 100
      i32.const 0  ;; func_id: sum_array
      i32.const 1  ;; POSTCONDITION
      call $__contract_violation
      unreachable  ;; Contract violation: Result equals the computed sum
    end
    local.get $result
  )
  (func $get_element (export "get_element") (param $index f64) (result f64)
    (local $result f64)
    (local $arr_0 f64)
    (local $arr_1 f64)
    (local $arr_2 f64)
    (local $arr_3 f64)
    (local $arr_4 f64)
    ;; PRECONDITION: index >= 0 and index < 5
    local.get $index
    f64.const 0
    f64.ge
    local.get $index
    f64.const 5
    f64.lt
    i32.and
    i32.eqz
    if
      ;; Log contract violation details
      i32.const 100
      i32.const 1  ;; func_id: get_element
      i32.const 0  ;; PRECONDITION
      call $__contract_violation
      unreachable  ;; Contract violation: Index must be in range [0, 5)
    end
    ;; BODY
    f64.const 10
    local.set $arr_0
    f64.const 20
    local.set $arr_1
    f64.const 30
    local.set $arr_2
    f64.const 40
    local.set $arr_3
    f64.const 50
    local.set $arr_4
    local.get $index
    f64.const 0
    f64.eq
    if
      local.get $arr_0
      return
    end
    local.get $index
    f64.const 1
    f64.eq
    if
      local.get $arr_1
      return
    end
    local.get $index
    f64.const 2
    f64.eq
    if
      local.get $arr_2
      return
    end
    local.get $index
    f64.const 3
    f64.eq
    if
      local.get $arr_3
      return
    end
    local.get $arr_4
    local.set $result
    ;; POSTCONDITION: result >= 0
    local.get $result
    f64.const 0
    f64.lt
    if
      ;; Log contract violation details
      i32.const 100
      i32.const 1  ;; func_id: get_element
      i32.const 1  ;; POSTCONDITION
      call $__contract_violation
      unreachable  ;; Contract violation: Result must be non-negative
    end
    ;; POSTCONDITION: result > index
    local.get $result
    local.get $index
    f64.le
    if
      ;; Log contract violation details
      i32.const 100
      i32.const 1  ;; func_id: get_element
      i32.const 1  ;; POSTCONDITION
      call $__contract_violation
      unreachable  ;; Contract violation: Result is greater than the index (array values are 10, 20, 30, 40, 50)
    end
    local.get $result
  )
  (func $max_in_array (export "max_in_array") (result f64)
    (local $result f64)
    (local $arr_0 f64)
    (local $arr_1 f64)
    (local $arr_2 f64)
    (local $arr_3 f64)
    (local $arr_4 f64)
    (local $max f64)
    ;; BODY
    f64.const 10
    local.set $arr_0
    f64.const 20
    local.set $arr_1
    f64.const 30
    local.set $arr_2
    f64.const 40
    local.set $arr_3
    f64.const 50
    local.set $arr_4
    local.get $arr_0
    local.set $max
    local.get $arr_1
    local.get $max
    f64.gt
    if
      local.get $arr_1
      local.set $max
    end
    local.get $arr_2
    local.get $max
    f64.gt
    if
      local.get $arr_2
      local.set $max
    end
    local.get $arr_3
    local.get $max
    f64.gt
    if
      local.get $arr_3
      local.set $max
    end
    local.get $arr_4
    local.get $max
    f64.gt
    if
      local.get $arr_4
      local.set $max
    end
    local.get $max
    local.set $result
    ;; POSTCONDITION: result == 50
    local.get $result
    f64.const 50
    f64.ne
    if
      ;; Log contract violation details
      i32.const 100
      i32.const 2  ;; func_id: max_in_array
      i32.const 1  ;; POSTCONDITION
      call $__contract_violation
      unreachable  ;; Contract violation: Max of [10,20,30,40,50] must be 50
    end
    ;; POSTCONDITION: result == max
    local.get $result
    local.get $max
    f64.ne
    if
      ;; Log contract violation details
      i32.const 100
      i32.const 2  ;; func_id: max_in_array
      i32.const 1  ;; POSTCONDITION
      call $__contract_violation
      unreachable  ;; Contract violation: Result equals the computed maximum
    end
    local.get $result
  )
)