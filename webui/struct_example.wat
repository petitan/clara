(module
  ;; WASI imports for I/O
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  ;; Memory for arrays and strings
  (memory (export "memory") 1)

  ;; String Data Section
  ;; String: "=== CLARA Struct Example ===\n"
  (data (i32.const 13000) "\1d\00\00\00=== CLARA Struct Example ===\0a")
  ;; String: "\n"
  (data (i32.const 13033) "\01\00\00\00\0a")
  ;; String: "1. Simple Point struct:\n"
  (data (i32.const 13038) "\18\00\00\001. Simple Point struct:\0a")
  ;; String: "   Point created: (10.0, 20.0)\n"
  (data (i32.const 13066) "\1f\00\00\00   Point created: (10.0, 20.0)\0a")
  ;; String: "   Accessing field .x\n"
  (data (i32.const 13101) "\16\00\00\00   Accessing field .x\0a")
  ;; String: "2. Rectangle with calculated area:\n"
  (data (i32.const 13127) "\23\00\00\002. Rectangle with calculated area:\0a")
  ;; String: "   Rectangle: 5.0 x 3.0\n"
  (data (i32.const 13166) "\18\00\00\00   Rectangle: 5.0 x 3.0\0a")
  ;; String: "   Area: 15.0\n"
  (data (i32.const 13194) "\0e\00\00\00   Area: 15.0\0a")
  ;; String: "3. Mixed-type struct (Person):\n"
  (data (i32.const 13212) "\1f\00\00\003. Mixed-type struct (Person):\0a")
  ;; String: "   Person created\n"
  (data (i32.const 13247) "\12\00\00\00   Person created\0a")
  ;; String: "   - age: float64\n"
  (data (i32.const 13269) "\12\00\00\00   - age: float64\0a")
  ;; String: "   - score: float64\n"
  (data (i32.const 13291) "\14\00\00\00   - score: float64\0a")
  ;; String: "   - active: bool\n"
  (data (i32.const 13315) "\12\00\00\00   - active: bool\0a")
  ;; String: "4. Function call with struct params:\n"
  (data (i32.const 13337) "\25\00\00\004. Function call with struct params:\0a")
  ;; String: "   Distance squared between points\n"
  (data (i32.const 13378) "\23\00\00\00   Distance squared between points\0a")
  ;; String: "=== All struct operations successful! ===\n"
  (data (i32.const 13417) "\2a\00\00\00=== All struct operations successful! ===\0a")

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
  ;; String pool: 8192-12288 (4KB) - starts after array heap
  ;; pool_ptr stored at address 8188
  (global $STRING_POOL_PTR_ADDR i32 (i32.const 8188))
  (global $STRING_POOL_START i32 (i32.const 8192))
  (global $STRING_POOL_END i32 (i32.const 12288))

  ;; SECURITY: String constants
  (global $STRING_MAGIC i32 (i32.const 0x53545247))    ;; "STRG" signature
  (global $MAX_STRING_LENGTH i32 (i32.const 4096))     ;; Max 4KB per string
  (global $MIN_VALID_STRING_PTR i32 (i32.const 8192))  ;; Minimum valid string pointer
  (global $MAX_VALID_STRING_PTR i32 (i32.const 12288)) ;; Maximum valid string pointer

  ;; Initialize string pool pointer
  (func $__string_init (export "__string_init")
    global.get $STRING_POOL_PTR_ADDR
    global.get $STRING_POOL_START
    i32.store
  )

  ;; Get current pool pointer
  (func $__string_get_pool_ptr (result i32)
    global.get $STRING_POOL_PTR_ADDR
    i32.load
  )

  ;; Set pool pointer
  (func $__string_set_pool_ptr (param $ptr i32)
    global.get $STRING_POOL_PTR_ADDR
    local.get $ptr
    i32.store
  )

  ;; String intern: __string_intern(data_ptr: i32, length: i32) -> string_ptr: i32
  (func $__string_intern (export "__string_intern") (param $data_ptr i32) (param $length i32) (result i32)
    (local $pool_ptr i32)
    (local $current i32)
    (local $current_len i32)
    (local $new_ptr i32)
    (local $i i32)
    (local $byte i32)

    ;; SECURITY: Validate data_ptr
    local.get $data_ptr
    i32.const 4
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid data pointer (too low)
    end

    local.get $data_ptr
    i32.const 65536
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid data pointer (too high)
    end

    ;; SECURITY: Check length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Negative string length
    end

    local.get $length
    global.get $MAX_STRING_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: String length exceeds maximum
    end

    ;; SECURITY: Check for null bytes
    i32.const 0
    local.set $i
    (block $sanitize_done
      (loop $sanitize_loop
        local.get $i
        local.get $length
        i32.ge_u
        br_if $sanitize_done

        local.get $data_ptr
        local.get $i
        i32.add
        i32.load8_u
        local.set $byte

        local.get $byte
        i32.const 0
        i32.eq
        if
          unreachable  ;; ERROR: Null byte in string
        end

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $sanitize_loop
      )
    )

    ;; Search for existing string
    global.get $STRING_POOL_START
    local.set $current

    call $__string_get_pool_ptr
    local.set $pool_ptr

    (block $search_done
      (loop $search_loop
        local.get $current
        local.get $pool_ptr
        i32.ge_u
        br_if $search_done

        local.get $current
        i32.load
        local.set $current_len

        local.get $current_len
        local.get $length
        i32.eq
        if
          ;; Compare bytes
          i32.const 0
          local.set $i
          (block $compare_done
            (loop $compare_loop
              local.get $i
              local.get $length
              i32.ge_u
              br_if $compare_done

              local.get $current
              i32.const 4
              i32.add
              local.get $i
              i32.add
              i32.load8_u

              local.get $data_ptr
              local.get $i
              i32.add
              i32.load8_u

              i32.ne
              if
                br $compare_done
              end

              local.get $i
              i32.const 1
              i32.add
              local.set $i
              br $compare_loop
            )
          )

          local.get $i
          local.get $length
          i32.eq
          if
            local.get $current
            return
          end
        end

        local.get $current
        i32.const 4
        i32.add
        local.get $current_len
        i32.add
        local.set $current

        br $search_loop
      )
    )

    ;; String not found, allocate new
    call $__string_get_pool_ptr
    local.set $new_ptr

    ;; Check space
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $length
    i32.add
    global.get $STRING_POOL_END
    i32.gt_u
    if
      unreachable  ;; String pool overflow
    end

    ;; Store length
    local.get $new_ptr
    local.get $length
    i32.store

    ;; Copy data
    i32.const 0
    local.set $i
    (block $copy_done
      (loop $copy_loop
        local.get $i
        local.get $length
        i32.ge_u
        br_if $copy_done

        local.get $new_ptr
        i32.const 4
        i32.add
        local.get $i
        i32.add

        local.get $data_ptr
        local.get $i
        i32.add
        i32.load8_u

        i32.store8

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $copy_loop
      )
    )

    ;; Update pool pointer
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $length
    i32.add
    call $__string_set_pool_ptr

    local.get $new_ptr
  )

  ;; Get string length: __string_length(string_ptr: i32) -> length: i32
  (func $__string_length (export "__string_length") (param $ptr i32) (result i32)
    ;; SECURITY: Validate pointer
    local.get $ptr
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too low)
    end

    local.get $ptr
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too high)
    end

    local.get $ptr
    i32.load
  )

  ;; Compare strings: __string_compare(ptr1: i32, ptr2: i32) -> i32
  (func $__string_compare (export "__string_compare") (param $ptr1 i32) (param $ptr2 i32) (result i32)
    (local $len1 i32)
    (local $len2 i32)
    (local $min_len i32)
    (local $i i32)
    (local $byte1 i32)
    (local $byte2 i32)

    ;; SECURITY: Validate ptr1
    local.get $ptr1
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable
    end

    local.get $ptr1
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable
    end

    ;; SECURITY: Validate ptr2
    local.get $ptr2
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable
    end

    local.get $ptr2
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable
    end

    ;; If same pointer, equal
    local.get $ptr1
    local.get $ptr2
    i32.eq
    if
      i32.const 0
      return
    end

    ;; Load lengths
    local.get $ptr1
    i32.load
    local.set $len1

    local.get $ptr2
    i32.load
    local.set $len2

    ;; Get min length
    local.get $len1
    local.get $len2
    i32.lt_u
    if
      local.get $len1
      local.set $min_len
    else
      local.get $len2
      local.set $min_len
    end

    ;; Compare bytes
    i32.const 0
    local.set $i
    (block $compare_done
      (loop $compare_loop
        local.get $i
        local.get $min_len
        i32.ge_u
        br_if $compare_done

        local.get $ptr1
        i32.const 4
        i32.add
        local.get $i
        i32.add
        i32.load8_u
        local.set $byte1

        local.get $ptr2
        i32.const 4
        i32.add
        local.get $i
        i32.add
        i32.load8_u
        local.set $byte2

        local.get $byte1
        local.get $byte2
        i32.lt_u
        if
          i32.const -1
          return
        end

        local.get $byte1
        local.get $byte2
        i32.gt_u
        if
          i32.const 1
          return
        end

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $compare_loop
      )
    )

    ;; All bytes equal, compare lengths
    local.get $len1
    local.get $len2
    i32.lt_u
    if
      i32.const -1
      return
    end

    local.get $len1
    local.get $len2
    i32.gt_u
    if
      i32.const 1
      return
    end

    i32.const 0
  )

  ;; Concatenate strings: __string_concat(ptr1: i32, ptr2: i32) -> new_ptr: i32
  (func $__string_concat (export "__string_concat") (param $ptr1 i32) (param $ptr2 i32) (result i32)
    (local $len1 i32)
    (local $len2 i32)
    (local $new_len i32)
    (local $new_ptr i32)
    (local $i i32)

    ;; SECURITY: Validate ptr1
    local.get $ptr1
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable
    end

    local.get $ptr1
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable
    end

    ;; SECURITY: Validate ptr2
    local.get $ptr2
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable
    end

    local.get $ptr2
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable
    end

    ;; Load lengths
    local.get $ptr1
    i32.load
    local.set $len1

    local.get $ptr2
    i32.load
    local.set $len2

    ;; SECURITY: Validate lengths
    local.get $len1
    i32.const 0
    i32.lt_s
    if
      unreachable
    end

    local.get $len2
    i32.const 0
    i32.lt_s
    if
      unreachable
    end

    ;; Calculate new length
    local.get $len1
    local.get $len2
    i32.add
    local.set $new_len

    ;; SECURITY: Check for overflow
    local.get $new_len
    local.get $len1
    i32.lt_u
    if
      unreachable
    end

    local.get $new_len
    global.get $MAX_STRING_LENGTH
    i32.gt_u
    if
      unreachable
    end

    ;; Get new pointer
    call $__string_get_pool_ptr
    local.set $new_ptr

    ;; Check space
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $new_len
    i32.add
    global.get $STRING_POOL_END
    i32.gt_u
    if
      unreachable
    end

    ;; Store length
    local.get $new_ptr
    local.get $new_len
    i32.store

    ;; Copy first string
    i32.const 0
    local.set $i
    (block $copy1_done
      (loop $copy1_loop
        local.get $i
        local.get $len1
        i32.ge_u
        br_if $copy1_done

        local.get $new_ptr
        i32.const 4
        i32.add
        local.get $i
        i32.add

        local.get $ptr1
        i32.const 4
        i32.add
        local.get $i
        i32.add
        i32.load8_u

        i32.store8

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $copy1_loop
      )
    )

    ;; Copy second string
    i32.const 0
    local.set $i
    (block $copy2_done
      (loop $copy2_loop
        local.get $i
        local.get $len2
        i32.ge_u
        br_if $copy2_done

        local.get $new_ptr
        i32.const 4
        i32.add
        local.get $len1
        i32.add
        local.get $i
        i32.add

        local.get $ptr2
        i32.const 4
        i32.add
        local.get $i
        i32.add
        i32.load8_u

        i32.store8

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $copy2_loop
      )
    )

    ;; Update pool pointer
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $new_len
    i32.add
    call $__string_set_pool_ptr

    local.get $new_ptr
  )

  ;; Get character at index: __string_charAt(str_ptr: i32, index: i32) -> char: i32
  (func $__string_charAt (export "__string_charAt") (param $str_ptr i32) (param $index i32) (result i32)
    (local $length i32)

    ;; SECURITY: Validate string pointer
    local.get $str_ptr
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too low)
    end

    local.get $str_ptr
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too high)
    end

    ;; Get string length
    local.get $str_ptr
    i32.load
    local.set $length

    ;; SECURITY: Check negative index
    local.get $index
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Negative string index
    end

    ;; SECURITY: Check index bounds
    local.get $index
    local.get $length
    i32.ge_u
    if
      unreachable  ;; ERROR: String index out of bounds
    end

    ;; Load character at index (str_ptr + 4 + index)
    local.get $str_ptr
    i32.const 4
    i32.add
    local.get $index
    i32.add
    i32.load8_u
  )

  ;; Substring: __string_substring(str_ptr: i32, start: i32, end: i32) -> new_ptr: i32
  (func $__string_substring (export "__string_substring") (param $str_ptr i32) (param $start i32) (param $end i32) (result i32)
    (local $length i32)
    (local $sub_len i32)
    (local $new_ptr i32)
    (local $i i32)

    ;; SECURITY: Validate string pointer
    local.get $str_ptr
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too low)
    end

    local.get $str_ptr
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too high)
    end

    ;; Get string length
    local.get $str_ptr
    i32.load
    local.set $length

    ;; SECURITY: Validate start index
    local.get $start
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Negative start index
    end

    local.get $start
    local.get $length
    i32.gt_u
    if
      unreachable  ;; ERROR: Start index out of bounds
    end

    ;; SECURITY: Validate end index
    local.get $end
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Negative end index
    end

    local.get $end
    local.get $length
    i32.gt_u
    if
      unreachable  ;; ERROR: End index out of bounds
    end

    ;; SECURITY: Check start <= end
    local.get $start
    local.get $end
    i32.gt_u
    if
      unreachable  ;; ERROR: Start index greater than end index
    end

    ;; Calculate substring length
    local.get $end
    local.get $start
    i32.sub
    local.set $sub_len

    ;; Get new pool pointer
    call $__string_get_pool_ptr
    local.set $new_ptr

    ;; Check space
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $sub_len
    i32.add
    global.get $STRING_POOL_END
    i32.gt_u
    if
      unreachable  ;; ERROR: String pool overflow
    end

    ;; Store length
    local.get $new_ptr
    local.get $sub_len
    i32.store

    ;; Copy substring data
    i32.const 0
    local.set $i
    (block $copy_done
      (loop $copy_loop
        local.get $i
        local.get $sub_len
        i32.ge_u
        br_if $copy_done

        local.get $new_ptr
        i32.const 4
        i32.add
        local.get $i
        i32.add

        local.get $str_ptr
        i32.const 4
        i32.add
        local.get $start
        i32.add
        local.get $i
        i32.add
        i32.load8_u

        i32.store8

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $copy_loop
      )
    )

    ;; Update pool pointer
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $sub_len
    i32.add
    call $__string_set_pool_ptr

    local.get $new_ptr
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
  (func $calculate_distance (export "calculate_distance") (param $p1 i32) (param $p2 i32) (result f64)
    (local $dx f64)
    (local $dy f64)
    (local $dx_squared f64)
    (local $dy_squared f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    local.get $p2
    ;; Field access .x
    f64.load
    local.get $p1
    ;; Field access .x
    f64.load
    f64.sub
    local.set $dx
    local.get $p2
    ;; Field access .y
    i32.const 8
    i32.add
    f64.load
    local.get $p1
    ;; Field access .y
    i32.const 8
    i32.add
    f64.load
    f64.sub
    local.set $dy
    local.get $dx
    local.get $dx
    f64.mul
    local.set $dx_squared
    local.get $dy
    local.get $dy
    f64.mul
    local.set $dy_squared
    local.get $dx_squared
    local.get $dy_squared
    f64.add
  )
  (func $_start (export "_start")
    (local $p1 i32)
    (local $x_val f64)
    (local $rect i32)
    (local $person i32)
    (local $p2 i32)
    (local $dist_squared f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    i32.const 13000  ;; string "=== CLARA Struct Example ===\n"
    call $__wasi_print
    i32.const 13033  ;; string "\n"
    call $__wasi_print
    i32.const 13038  ;; string "1. Simple Point struct:\n"
    call $__wasi_print
    ;; Struct literal: Point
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
    global.get $heap_ptr
    i32.const 16
    i32.add
    global.set $heap_ptr
    local.set $p1
    i32.const 13066  ;; string "   Point created: (10.0, 20.0)\n"
    call $__wasi_print
    local.get $p1
    ;; Field access .x
    f64.load
    local.set $x_val
    i32.const 13101  ;; string "   Accessing field .x\n"
    call $__wasi_print
    i32.const 13033  ;; string "\n"
    call $__wasi_print
    i32.const 13127  ;; string "2. Rectangle with calculated area:\n"
    call $__wasi_print
    ;; Struct literal: Rectangle
    global.get $heap_ptr
    ;; Store field 'width' at offset 0
    global.get $heap_ptr
    f64.const 5
    f64.store
    ;; Store field 'height' at offset 8
    global.get $heap_ptr
    i32.const 8
    i32.add
    f64.const 3
    f64.store
    ;; Store field 'area' at offset 16
    global.get $heap_ptr
    i32.const 16
    i32.add
    f64.const 5
    f64.const 3
    f64.mul
    f64.store
    global.get $heap_ptr
    i32.const 24
    i32.add
    global.set $heap_ptr
    local.set $rect
    i32.const 13166  ;; string "   Rectangle: 5.0 x 3.0\n"
    call $__wasi_print
    i32.const 13194  ;; string "   Area: 15.0\n"
    call $__wasi_print
    i32.const 13033  ;; string "\n"
    call $__wasi_print
    i32.const 13212  ;; string "3. Mixed-type struct (Person):\n"
    call $__wasi_print
    ;; Struct literal: Person
    global.get $heap_ptr
    ;; Store field 'age' at offset 0
    global.get $heap_ptr
    f64.const 25
    f64.store
    ;; Store field 'score' at offset 8
    global.get $heap_ptr
    i32.const 8
    i32.add
    f64.const 95.5
    f64.store
    ;; Store field 'active' at offset 16
    global.get $heap_ptr
    i32.const 16
    i32.add
    i32.const 1
    i32.store
    global.get $heap_ptr
    i32.const 20
    i32.add
    global.set $heap_ptr
    local.set $person
    i32.const 13247  ;; string "   Person created\n"
    call $__wasi_print
    i32.const 13269  ;; string "   - age: float64\n"
    call $__wasi_print
    i32.const 13291  ;; string "   - score: float64\n"
    call $__wasi_print
    i32.const 13315  ;; string "   - active: bool\n"
    call $__wasi_print
    i32.const 13033  ;; string "\n"
    call $__wasi_print
    i32.const 13337  ;; string "4. Function call with struct params:\n"
    call $__wasi_print
    ;; Struct literal: Point
    global.get $heap_ptr
    ;; Store field 'x' at offset 0
    global.get $heap_ptr
    f64.const 13
    f64.store
    ;; Store field 'y' at offset 8
    global.get $heap_ptr
    i32.const 8
    i32.add
    f64.const 24
    f64.store
    global.get $heap_ptr
    i32.const 16
    i32.add
    global.set $heap_ptr
    local.set $p2
    local.get $p1
    local.get $p2
    call $calculate_distance
    local.set $dist_squared
    i32.const 13378  ;; string "   Distance squared between points\n"
    call $__wasi_print
    i32.const 13033  ;; string "\n"
    call $__wasi_print
    i32.const 13417  ;; string "=== All struct operations successful! ===\n"
    call $__wasi_print
  )
)