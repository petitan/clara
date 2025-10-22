(module
  ;; WASI imports for I/O
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  ;; Memory for arrays and strings
  (memory (export "memory") 1)

  ;; String Data Section
  ;; String: "\n╔═══════════════════════════════════════════════════════════╗\n"
  (data (i32.const 13000) "\b9\00\00\00\0a\e2\95\94\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\97\0a")
  ;; String: "║     CLARA FUNCTION CALL DEMO - Függvényhívások          ║\n"
  (data (i32.const 13189) "\44\00\00\00\e2\95\91     CLARA FUNCTION CALL DEMO - F\c3\bcggv\c3\a9nyh\c3\adv\c3\a1sok          \e2\95\91\0a")
  ;; String: "╚═══════════════════════════════════════════════════════════╝\n"
  (data (i32.const 13261) "\b8\00\00\00\e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\0a")
  ;; String: "\n"
  (data (i32.const 13449) "\01\00\00\00\0a")
  ;; String: "🔢 FIBONACCI SEQUENCE (első 10 szám):\n"
  (data (i32.const 13454) "\2a\00\00\00\f0\9f\94\a2 FIBONACCI SEQUENCE (els\c5\91 10 sz\c3\a1m):\0a")
  ;; String: "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
  (data (i32.const 13500) "\a6\00\00\00\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\0a")
  ;; String: "  fib("
  (data (i32.const 13670) "\06\00\00\00  fib(")
  ;; String: "█"
  (data (i32.const 13680) "\03\00\00\00\e2\96\88")
  ;; String: ") = "
  (data (i32.const 13687) "\04\00\00\00) = ")
  ;; String: "\n📐 FACTORIAL (n!):\n"
  (data (i32.const 13695) "\16\00\00\00\0a\f0\9f\93\90 FACTORIAL (n!):\0a")
  ;; String: "  "
  (data (i32.const 13721) "\02\00\00\00  ")
  ;; String: "! = "
  (data (i32.const 13727) "\04\00\00\00! = ")
  ;; String: "▓"
  (data (i32.const 13735) "\03\00\00\00\e2\96\93")
  ;; String: "\n➕ SUMMATION (1 + 2 + ... + n):\n"
  (data (i32.const 13742) "\22\00\00\00\0a\e2\9e\95 SUMMATION (1 + 2 + ... + n):\0a")
  ;; String: "  Σ(1.."
  (data (i32.const 13780) "\08\00\00\00  \ce\a3(1..")
  ;; String: "░"
  (data (i32.const 13792) "\03\00\00\00\e2\96\91")
  ;; String: "\n⚡ POWER (2^n):\n"
  (data (i32.const 13799) "\12\00\00\00\0a\e2\9a\a1 POWER (2^n):\0a")
  ;; String: "  2^"
  (data (i32.const 13821) "\04\00\00\00  2^")
  ;; String: " = "
  (data (i32.const 13829) "\03\00\00\00 = ")
  ;; String: "║  ✅ Mind a 4 függvény meghívva ciklusokban!              ║\n"
  (data (i32.const 13836) "\45\00\00\00\e2\95\91  \e2\9c\85 Mind a 4 f\c3\bcggv\c3\a9ny megh\c3\advva ciklusokban!              \e2\95\91\0a")
  ;; String: "║  ✅ Eredmények vizualizálva bar chartokkal!              ║\n"
  (data (i32.const 13909) "\44\00\00\00\e2\95\91  \e2\9c\85 Eredm\c3\a9nyek vizualiz\c3\a1lva bar chartokkal!              \e2\95\91\0a")
  ;; String: "║  ✅ 100% CLARA - Design by Contract!                     ║\n"
  (data (i32.const 13981) "\42\00\00\00\e2\95\91  \e2\9c\85 100% CLARA - Design by Contract!                     \e2\95\91\0a")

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
  (func $fibonacci (export "fibonacci") (param $n f64) (result f64)
    (local $result f64)
    (local $a f64)
    (local $b f64)
    (local $temp f64)
    (local $i f64)
    ;; PRECONDITION: n >= 0
    local.get $n
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 0
    local.set $a
    f64.const 1
    local.set $b
    f64.const 0
    local.set $temp
    local.get $n
    f64.const 1
    f64.lt
    if
      f64.const 0
      return
    end
    f64.const 2
    local.set $i
    loop $for_loop_0
      local.get $i
      local.get $n
      f64.const 1
      f64.add
      f64.lt
      if
        local.get $a
        local.get $b
        f64.add
        local.set $temp
        local.get $b
        local.set $a
        local.get $temp
        local.set $b
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_0
      end
    end
    local.get $b
    local.set $result
    ;; POSTCONDITION: result >= 0
    local.get $result
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation
    end
    local.get $result
  )
  (func $factorial (export "factorial") (param $n f64) (result f64)
    (local $result f64)
    (local $i f64)
    ;; PRECONDITION: n >= 0
    local.get $n
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 1
    local.set $result
    f64.const 1
    local.set $i
    loop $for_loop_1
      local.get $i
      local.get $n
      f64.const 1
      f64.add
      f64.lt
      if
        local.get $result
        local.get $i
        f64.mul
        local.set $result
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_1
      end
    end
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation
    end
    local.get $result
  )
  (func $sum_to_n (export "sum_to_n") (param $n f64) (result f64)
    (local $result f64)
    (local $sum f64)
    (local $i f64)
    ;; PRECONDITION: n >= 0
    local.get $n
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 0
    local.set $sum
    f64.const 1
    local.set $i
    loop $for_loop_2
      local.get $i
      local.get $n
      f64.const 1
      f64.add
      f64.lt
      if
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
    local.set $result
    ;; POSTCONDITION: result >= 0
    local.get $result
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation
    end
    local.get $result
  )
  (func $power (export "power") (param $base f64) (param $exp f64) (result f64)
    (local $result f64)
    (local $i f64)
    ;; PRECONDITION: exp >= 0
    local.get $exp
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    f64.const 1
    local.set $result
    f64.const 1
    local.set $i
    loop $for_loop_3
      local.get $i
      local.get $exp
      f64.const 1
      f64.add
      f64.lt
      if
        local.get $result
        local.get $base
        f64.mul
        local.set $result
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_3
      end
    end
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation
    end
    local.get $result
  )
  (func $_start (export "_start")
    (local $n f64)
    (local $fib_result f64)
    (local $bar f64)
    (local $n f64)
    (local $fact_result f64)
    (local $num f64)
    (local $bar2 f64)
    (local $n f64)
    (local $sum_result f64)
    (local $x f64)
    (local $bar3 f64)
    (local $n f64)
    (local $pow_result f64)
    (local $exp f64)
    (local $bar4 f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    i32.const 13000  ;; string "\n╔═══════════════════════════════════════════════════════════╗\n"
    call $__wasi_print
    i32.const 13189  ;; string "║     CLARA FUNCTION CALL DEMO - Függvényhívások          ║\n"
    call $__wasi_print
    i32.const 13261  ;; string "╚═══════════════════════════════════════════════════════════╝\n"
    call $__wasi_print
    i32.const 13449  ;; string "\n"
    call $__wasi_print
    i32.const 13454  ;; string "🔢 FIBONACCI SEQUENCE (első 10 szám):\n"
    call $__wasi_print
    i32.const 13500  ;; string "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
    call $__wasi_print
    f64.const 0
    local.set $n
    loop $for_loop_4
      local.get $n
      f64.const 10
      f64.lt
      if
        local.get $n
        call $fibonacci
        local.set $fib_result
        i32.const 13670  ;; string "  fib("
        call $__wasi_print
        i32.const 13680  ;; string "█"
        call $__wasi_print
        i32.const 13687  ;; string ") = "
        call $__wasi_print
        f64.const 1
        local.set $bar
        loop $for_loop_5
          local.get $bar
          local.get $fib_result
          f64.const 1
          f64.add
          f64.lt
          if
            i32.const 13680  ;; string "█"
            call $__wasi_print
            local.get $bar
            f64.const 1
            f64.add
            local.set $bar
            br $for_loop_5
          end
        end
        i32.const 13449  ;; string "\n"
        call $__wasi_print
        local.get $n
        f64.const 1
        f64.add
        local.set $n
        br $for_loop_4
      end
    end
    i32.const 13695  ;; string "\n📐 FACTORIAL (n!):\n"
    call $__wasi_print
    i32.const 13500  ;; string "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
    call $__wasi_print
    f64.const 0
    local.set $n
    loop $for_loop_6
      local.get $n
      f64.const 8
      f64.lt
      if
        local.get $n
        call $factorial
        local.set $fact_result
        i32.const 13721  ;; string "  "
        call $__wasi_print
        f64.const 1
        local.set $num
        loop $for_loop_7
          local.get $num
          local.get $n
          f64.const 1
          f64.add
          f64.lt
          if
            i32.const 13680  ;; string "█"
            call $__wasi_print
            local.get $num
            f64.const 1
            f64.add
            local.set $num
            br $for_loop_7
          end
        end
        i32.const 13727  ;; string "! = "
        call $__wasi_print
        f64.const 1
        local.set $bar2
        loop $for_loop_8
          local.get $bar2
          local.get $fact_result
          f64.const 10
          f64.div
          f64.const 1
          f64.add
          f64.lt
          if
            i32.const 13735  ;; string "▓"
            call $__wasi_print
            local.get $bar2
            f64.const 1
            f64.add
            local.set $bar2
            br $for_loop_8
          end
        end
        i32.const 13449  ;; string "\n"
        call $__wasi_print
        local.get $n
        f64.const 1
        f64.add
        local.set $n
        br $for_loop_6
      end
    end
    i32.const 13742  ;; string "\n➕ SUMMATION (1 + 2 + ... + n):\n"
    call $__wasi_print
    i32.const 13500  ;; string "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
    call $__wasi_print
    f64.const 1
    local.set $n
    loop $for_loop_9
      local.get $n
      f64.const 11
      f64.lt
      if
        local.get $n
        call $sum_to_n
        local.set $sum_result
        i32.const 13780  ;; string "  Σ(1.."
        call $__wasi_print
        f64.const 1
        local.set $x
        loop $for_loop_10
          local.get $x
          local.get $n
          f64.const 1
          f64.add
          f64.lt
          if
            i32.const 13680  ;; string "█"
            call $__wasi_print
            local.get $x
            f64.const 1
            f64.add
            local.set $x
            br $for_loop_10
          end
        end
        i32.const 13687  ;; string ") = "
        call $__wasi_print
        f64.const 1
        local.set $bar3
        loop $for_loop_11
          local.get $bar3
          local.get $sum_result
          f64.const 1
          f64.add
          f64.lt
          if
            i32.const 13792  ;; string "░"
            call $__wasi_print
            local.get $bar3
            f64.const 1
            f64.add
            local.set $bar3
            br $for_loop_11
          end
        end
        i32.const 13449  ;; string "\n"
        call $__wasi_print
        local.get $n
        f64.const 1
        f64.add
        local.set $n
        br $for_loop_9
      end
    end
    i32.const 13799  ;; string "\n⚡ POWER (2^n):\n"
    call $__wasi_print
    i32.const 13500  ;; string "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
    call $__wasi_print
    f64.const 0
    local.set $n
    loop $for_loop_12
      local.get $n
      f64.const 9
      f64.lt
      if
        f64.const 2
        local.get $n
        call $power
        local.set $pow_result
        i32.const 13821  ;; string "  2^"
        call $__wasi_print
        f64.const 1
        local.set $exp
        loop $for_loop_13
          local.get $exp
          local.get $n
          f64.const 1
          f64.add
          f64.lt
          if
            i32.const 13680  ;; string "█"
            call $__wasi_print
            local.get $exp
            f64.const 1
            f64.add
            local.set $exp
            br $for_loop_13
          end
        end
        i32.const 13829  ;; string " = "
        call $__wasi_print
        f64.const 1
        local.set $bar4
        loop $for_loop_14
          local.get $bar4
          local.get $pow_result
          f64.const 4
          f64.div
          f64.const 1
          f64.add
          f64.lt
          if
            i32.const 13735  ;; string "▓"
            call $__wasi_print
            local.get $bar4
            f64.const 1
            f64.add
            local.set $bar4
            br $for_loop_14
          end
        end
        i32.const 13449  ;; string "\n"
        call $__wasi_print
        local.get $n
        f64.const 1
        f64.add
        local.set $n
        br $for_loop_12
      end
    end
    i32.const 13000  ;; string "\n╔═══════════════════════════════════════════════════════════╗\n"
    call $__wasi_print
    i32.const 13836  ;; string "║  ✅ Mind a 4 függvény meghívva ciklusokban!              ║\n"
    call $__wasi_print
    i32.const 13909  ;; string "║  ✅ Eredmények vizualizálva bar chartokkal!              ║\n"
    call $__wasi_print
    i32.const 13981  ;; string "║  ✅ 100% CLARA - Design by Contract!                     ║\n"
    call $__wasi_print
    i32.const 13261  ;; string "╚═══════════════════════════════════════════════════════════╝\n"
    call $__wasi_print
    i32.const 13449  ;; string "\n"
    call $__wasi_print
  )
)