(module
  ;; WASI imports for I/O
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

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
  ;; WASI Print Runtime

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
  (func $__wasi_print_number (export "__wasi_print_number") (param $n f64)
    ;; TODO: Convert f64 to string representation
    ;; For now, just a placeholder
    nop
  )
  (func $test_enum_with_data (export "test_enum_with_data") (result f64)
    (local $result f64)
    (local $shape i32)
    (local $area f64)
    (local $r f64)
    (local $pi f64)
    (local $w f64)
    (local $h f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
;; Enum variant: Shape::Circle (tag=0, size=24)
    global.get $heap_ptr
    global.get $heap_ptr
    i32.const 0  ;; tag
    i32.store
;; Store field 0 at offset 8
    global.get $heap_ptr
    i32.const 8
    i32.add
    f64.const 5
    f64.store
    global.get $heap_ptr
    i32.const 24
    i32.add
    global.set $heap_ptr
    local.set $shape
    f64.const 0
    local.set $area
    ;; Match statement
    (block $match_end_0
      (block $match_arm_2_0
        (block $match_arm_1_0
          (block $match_arm_0_0
            local.get $shape  ;; scrutinee
            i32.load  ;; load tag
            br_table $match_arm_0_0 $match_arm_1_0 $match_arm_2_0
          )  ;; end block
          ;; Arm 0: Shape::Circle
          local.get $shape  ;; enum ptr
          i32.const 8  ;; field offset
          i32.add
          f64.load
          local.set $r
          f64.const 3.14159
          local.set $pi
          local.get $pi
          local.get $r
          local.get $r
          f64.mul
          f64.mul
          local.set $area
          br $match_end_0
        )  ;; end block
        ;; Arm 1: Shape::Rectangle
        local.get $shape  ;; enum ptr
        i32.const 8  ;; field offset
        i32.add
        f64.load
        local.set $w
        local.get $shape  ;; enum ptr
        i32.const 16  ;; field offset
        i32.add
        f64.load
        local.set $h
        local.get $w
        local.get $h
        f64.mul
        local.set $area
        br $match_end_0
      )  ;; end block
      ;; Arm 2: Shape::Point
      f64.const 0
      local.set $area
      br $match_end_0
    )  ;; end match
    local.get $area
    call $__wasi_print_number
    local.get $area
    local.set $result
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation: Area must be positive
    end
    local.get $result
  )
  (func $test_option_type (export "test_option_type") (result f64)
    (local $maybe i32)
    (local $result f64)
    (local $v f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
;; Enum variant: Option::Some (tag=0, size=16)
    global.get $heap_ptr
    global.get $heap_ptr
    i32.const 0  ;; tag
    i32.store
;; Store field 0 at offset 8
    global.get $heap_ptr
    i32.const 8
    i32.add
    f64.const 42
    f64.store
    global.get $heap_ptr
    i32.const 16
    i32.add
    global.set $heap_ptr
    local.set $maybe
    f64.const 0
    local.set $result
    ;; Match statement
    (block $match_end_1
      (block $match_arm_1_1
        (block $match_arm_0_1
          local.get $maybe  ;; scrutinee
          i32.load  ;; load tag
          br_table $match_arm_0_1 $match_arm_1_1
        )  ;; end block
        ;; Arm 0: Option::Some
        local.get $maybe  ;; enum ptr
        i32.const 8  ;; field offset
        i32.add
        f64.load
        local.set $v
        local.get $v
        local.set $result
        br $match_end_1
      )  ;; end block
      ;; Arm 1: Option::None
      f64.const -1
      local.set $result
      br $match_end_1
    )  ;; end match
    local.get $result
    call $__wasi_print_number
    local.get $result
  )
  (func $_start (export "_start")
    (local $r1 f64)
    (local $r2 f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 8000
    call $__wasi_print_number
    call $test_enum_with_data
    local.set $r1
    local.get $r1
    call $__wasi_print_number
    f64.const 9000
    call $__wasi_print_number
    call $test_option_type
    local.set $r2
    local.get $r2
    call $__wasi_print_number
    f64.const 99999
    call $__wasi_print_number
  )
)