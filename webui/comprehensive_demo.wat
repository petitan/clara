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
  (func $demo_1_basic_arithmetic (export "demo_1_basic_arithmetic") (result f64)
    (local $result f64)
    (local $a f64)
    (local $b f64)
    (local $sum f64)
    (local $product f64)
    (local $quotient f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 1000
    call $__wasi_print_number
    f64.const 10
    local.set $a
    f64.const 5
    local.set $b
    local.get $a
    local.get $b
    f64.add
    local.set $sum
    local.get $sum
    call $__wasi_print_number
    local.get $a
    local.get $b
    f64.mul
    local.set $product
    local.get $product
    call $__wasi_print_number
    local.get $a
    local.get $b
    f64.div
    local.set $quotient
    local.get $quotient
    call $__wasi_print_number
    local.get $sum
    local.set $result
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation: Result must be positive
    end
    local.get $result
  )
  (func $demo_2_conditionals (export "demo_2_conditionals") (param $x f64) (param $y f64) (result f64)
    (local $result f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 2000
    call $__wasi_print_number
    f64.const 0
    local.set $result
    local.get $x
    local.get $y
    f64.gt
    if
      f64.const 2001
      call $__wasi_print_number
      local.get $x
      local.set $result
    else
      f64.const 2002
      call $__wasi_print_number
      local.get $y
      local.set $result
    end
    local.get $result
    call $__wasi_print_number
    local.get $result
  )
  (func $demo_3_loops_while (export "demo_3_loops_while") (result f64)
    (local $result f64)
    (local $sum f64)
    (local $i f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 3000
    call $__wasi_print_number
    f64.const 0
    local.set $sum
    f64.const 1
    local.set $i
    loop $while_loop_0
      local.get $i
      f64.const 10
      f64.le
      if
        local.get $sum
        local.get $i
        f64.add
        local.set $sum
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $while_loop_0
      end
    end
    local.get $sum
    call $__wasi_print_number
    local.get $sum
    local.set $result
    ;; POSTCONDITION: result == 55
    local.get $result
    f64.const 55
    f64.ne
    if
      unreachable  ;; Contract violation: Sum of 1..10 must equal 55
    end
    local.get $result
  )
  (func $demo_4_loops_for (export "demo_4_loops_for") (result f64)
    (local $result f64)
    (local $factorial f64)
    (local $i f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 4000
    call $__wasi_print_number
    f64.const 1
    local.set $factorial
    f64.const 1
    local.set $i
    loop $for_loop_1
      local.get $i
      f64.const 6
      f64.lt
      if
        local.get $factorial
        local.get $i
        f64.mul
        local.set $factorial
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_1
      end
    end
    local.get $factorial
    call $__wasi_print_number
    local.get $factorial
    local.set $result
    ;; POSTCONDITION: result == 120
    local.get $result
    f64.const 120
    f64.ne
    if
      unreachable  ;; Contract violation: 5! must equal 120
    end
    local.get $result
  )
  (func $demo_5_arrays (export "demo_5_arrays") (result f64)
    (local $result f64)
    (local $val1 f64)
    (local $val2 f64)
    (local $val3 f64)
    (local $sum f64)
    (local $average f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 5000
    call $__wasi_print_number
    f64.const 10
    local.set $val1
    f64.const 20
    local.set $val2
    f64.const 30
    local.set $val3
    local.get $val1
    local.get $val2
    f64.add
    local.get $val3
    f64.add
    local.set $sum
    local.get $sum
    call $__wasi_print_number
    local.get $sum
    f64.const 3
    f64.div
    local.set $average
    local.get $average
    call $__wasi_print_number
    local.get $average
    local.set $result
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation: Average must be positive
    end
    local.get $result
  )
  (func $demo_6_structs_vector (export "demo_6_structs_vector") (result f64)
    (local $result f64)
    (local $v i32)
    (local $x_squared f64)
    (local $y_squared f64)
    (local $length_squared f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 6000
    call $__wasi_print_number
    ;; Struct literal: Vector2D
    global.get $heap_ptr
    ;; Store field 'x' at offset 0
    global.get $heap_ptr
    f64.const 3
    f64.store
    ;; Store field 'y' at offset 8
    global.get $heap_ptr
    i32.const 8
    i32.add
    f64.const 4
    f64.store
    global.get $heap_ptr
    i32.const 16
    i32.add
    global.set $heap_ptr
    local.set $v
    local.get $v
    ;; Field access .x
    f64.load
    local.get $v
    ;; Field access .x
    f64.load
    f64.mul
    local.set $x_squared
    local.get $v
    ;; Field access .y
    i32.const 8
    i32.add
    f64.load
    local.get $v
    ;; Field access .y
    i32.const 8
    i32.add
    f64.load
    f64.mul
    local.set $y_squared
    local.get $x_squared
    local.get $y_squared
    f64.add
    local.set $length_squared
    local.get $length_squared
    call $__wasi_print_number
    local.get $length_squared
    local.set $result
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation: Vector length must be positive
    end
    local.get $result
  )
  (func $demo_7_structs_circle (export "demo_7_structs_circle") (result f64)
    (local $result f64)
    (local $circle i32)
    (local $pi f64)
    (local $r_squared f64)
    (local $area f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 7000
    call $__wasi_print_number
    ;; Struct literal: Circle
    global.get $heap_ptr
    ;; Store field 'center_x' at offset 0
    global.get $heap_ptr
    f64.const 0
    f64.store
    ;; Store field 'center_y' at offset 8
    global.get $heap_ptr
    i32.const 8
    i32.add
    f64.const 0
    f64.store
    ;; Store field 'radius' at offset 16
    global.get $heap_ptr
    i32.const 16
    i32.add
    f64.const 5
    f64.store
    global.get $heap_ptr
    i32.const 24
    i32.add
    global.set $heap_ptr
    local.set $circle
    f64.const 3.14159
    local.set $pi
    local.get $circle
    ;; Field access .radius
    f64.load
    local.get $circle
    ;; Field access .radius
    f64.load
    f64.mul
    local.set $r_squared
    local.get $pi
    local.get $r_squared
    f64.mul
    local.set $area
    local.get $area
    call $__wasi_print_number
    local.get $area
    local.set $result
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation: Circle area must be positive
    end
    local.get $result
  )
  (func $demo_8_structs_rectangle (export "demo_8_structs_rectangle") (result f64)
    (local $result f64)
    (local $rect i32)
    (local $area f64)
    (local $perimeter f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 8000
    call $__wasi_print_number
    ;; Struct literal: Rectangle
    global.get $heap_ptr
    ;; Store field 'x' at offset 0
    global.get $heap_ptr
    f64.const 10
    f64.store
    ;; Store field 'y' at offset 8
    global.get $heap_ptr
    i32.const 8
    i32.add
    f64.const 20
    f64.store
    ;; Store field 'width' at offset 16
    global.get $heap_ptr
    i32.const 16
    i32.add
    f64.const 30
    f64.store
    ;; Store field 'height' at offset 24
    global.get $heap_ptr
    i32.const 24
    i32.add
    f64.const 40
    f64.store
    global.get $heap_ptr
    i32.const 32
    i32.add
    global.set $heap_ptr
    local.set $rect
    local.get $rect
    ;; Field access .width
    f64.load
    local.get $rect
    ;; Field access .height
    i32.const 8
    i32.add
    f64.load
    f64.mul
    local.set $area
    local.get $area
    call $__wasi_print_number
    f64.const 2
    local.get $rect
    ;; Field access .width
    f64.load
    local.get $rect
    ;; Field access .height
    i32.const 8
    i32.add
    f64.load
    f64.add
    f64.mul
    local.set $perimeter
    local.get $perimeter
    call $__wasi_print_number
    local.get $area
    local.set $result
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation: Rectangle area must be positive
    end
    local.get $result
  )
  (func $demo_9_boolean_logic (export "demo_9_boolean_logic") (result f64)
    (local $a f64)
    (local $b f64)
    (local $c f64)
    (local $result f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 9000
    call $__wasi_print_number
    f64.const 10
    local.set $a
    f64.const 20
    local.set $b
    f64.const 15
    local.set $c
    f64.const 0
    local.set $result
    local.get $b
    local.get $a
    f64.gt
    local.get $b
    local.get $c
    f64.gt
    i32.and
    if
      f64.const 9001
      call $__wasi_print_number
      local.get $b
      local.set $result
    else
      f64.const 9002
      call $__wasi_print_number
      local.get $a
      local.set $result
    end
    local.get $result
    call $__wasi_print_number
    local.get $result
  )
  (func $demo_10_break_continue (export "demo_10_break_continue") (result f64)
    (local $sum f64)
    (local $i f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 10000
    call $__wasi_print_number
    f64.const 0
    local.set $sum
    f64.const 0
    local.set $i
    loop $for_loop_2
      local.get $i
      f64.const 20
      f64.lt
      if
        local.get $i
        f64.const 15
        f64.eq
        if
          f64.const 10001
          call $__wasi_print_number
          br 1
        end
        local.get $i
        local.get $i
        f64.const 2
        f64.div
        f64.trunc
        f64.const 2
        f64.mul
        f64.sub
        f64.const 1
        f64.eq
        if
          br $for_loop_2
        end
        local.get $sum
        local.get $i
        f64.add
        local.set $sum
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_2
      end
    end
    local.get $sum
    call $__wasi_print_number
    local.get $sum
  )
  (func $_start (export "_start")
    (local $r1 f64)
    (local $r2 f64)
    (local $r3 f64)
    (local $r4 f64)
    (local $r5 f64)
    (local $r6 f64)
    (local $r7 f64)
    (local $r8 f64)
    (local $r9 f64)
    (local $r10 f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 0
    call $__wasi_print_number
    call $demo_1_basic_arithmetic
    local.set $r1
    local.get $r1
    call $__wasi_print_number
    f64.const 25
    f64.const 10
    call $demo_2_conditionals
    local.set $r2
    local.get $r2
    call $__wasi_print_number
    call $demo_3_loops_while
    local.set $r3
    local.get $r3
    call $__wasi_print_number
    call $demo_4_loops_for
    local.set $r4
    local.get $r4
    call $__wasi_print_number
    call $demo_5_arrays
    local.set $r5
    local.get $r5
    call $__wasi_print_number
    call $demo_6_structs_vector
    local.set $r6
    local.get $r6
    call $__wasi_print_number
    call $demo_7_structs_circle
    local.set $r7
    local.get $r7
    call $__wasi_print_number
    call $demo_8_structs_rectangle
    local.set $r8
    local.get $r8
    call $__wasi_print_number
    call $demo_9_boolean_logic
    local.set $r9
    local.get $r9
    call $__wasi_print_number
    call $demo_10_break_continue
    local.set $r10
    local.get $r10
    call $__wasi_print_number
    f64.const 99999
    call $__wasi_print_number
  )
)