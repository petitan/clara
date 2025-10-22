(module
  ;; Memory: 1 page = 64KB
  (memory (export "memory") 1)

  ;; String pool: 4-4099 (4KB)
  ;; pool_ptr at address 0
  (global $POOL_START i32 (i32.const 4))
  (global $POOL_END i32 (i32.const 4100))

  ;; SECURITY: String constants
  (global $STRING_MAGIC i32 (i32.const 0x53545247))    ;; "STRG" signature
  (global $MAX_STRING_LENGTH i32 (i32.const 4096))     ;; Max 4KB per string
  (global $MIN_VALID_PTR i32 (i32.const 4))            ;; Minimum valid pointer
  (global $MAX_VALID_PTR i32 (i32.const 65536))        ;; Maximum valid pointer

  ;; Initialize pool pointer to start of pool
  (func $init_string_pool (export "__string_init")
    i32.const 0
    global.get $POOL_START
    i32.store
  )

  ;; Get current pool pointer
  (func $get_pool_ptr (result i32)
    i32.const 0
    i32.load
  )

  ;; Set pool pointer
  (func $set_pool_ptr (param $ptr i32)
    i32.const 0
    local.get $ptr
    i32.store
  )

  ;; String intern: __string_intern(data_ptr: i32, length: i32) -> string_ptr: i32
  ;; If string exists, return existing pointer
  ;; Otherwise, allocate and return new pointer
  (func $string_intern (export "__string_intern") (param $data_ptr i32) (param $length i32) (result i32)
    (local $pool_ptr i32)
    (local $current i32)
    (local $current_len i32)
    (local $new_ptr i32)
    (local $i i32)
    (local $byte i32)

    ;; SECURITY: Validate data_ptr is in valid range
    local.get $data_ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid data pointer (too low)
    end

    local.get $data_ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid data pointer (too high)
    end

    ;; SECURITY: Check for negative length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Negative string length
    end

    ;; SECURITY: Check for integer overflow - length too large
    local.get $length
    global.get $MAX_STRING_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: String length exceeds maximum
    end

    ;; SECURITY: Input sanitization - check for null bytes
    i32.const 0
    local.set $i
    (block $sanitize_done
      (loop $sanitize_loop
        local.get $i
        local.get $length
        i32.ge_u
        br_if $sanitize_done

        ;; Load byte
        local.get $data_ptr
        local.get $i
        i32.add
        i32.load8_u
        local.set $byte

        ;; Check for null byte (potential exploit)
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
    global.get $POOL_START
    local.set $current

    call $get_pool_ptr
    local.set $pool_ptr

    (block $search_done
      (loop $search_loop
        ;; If current >= pool_ptr, not found
        local.get $current
        local.get $pool_ptr
        i32.ge_u
        br_if $search_done

        ;; Load current string length
        local.get $current
        i32.load
        local.set $current_len

        ;; If lengths match, compare strings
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

              ;; Compare byte at position i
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
                ;; Not equal, continue outer loop
                br $compare_done
              end

              local.get $i
              i32.const 1
              i32.add
              local.set $i
              br $compare_loop
            )
          )

          ;; If we compared all bytes successfully, return current
          local.get $i
          local.get $length
          i32.eq
          if
            local.get $current
            return
          end
        end

        ;; Move to next string: current + 4 + current_len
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
    call $get_pool_ptr
    local.set $new_ptr

    ;; Check if we have space
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $length
    i32.add
    global.get $POOL_END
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

        ;; Copy byte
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
    call $set_pool_ptr

    ;; Return new pointer
    local.get $new_ptr
  )

  ;; Get string length: __string_length(string_ptr: i32) -> length: i32
  (func $string_length (export "__string_length") (param $ptr i32) (result i32)
    ;; SECURITY: Validate pointer
    local.get $ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too low)
    end

    local.get $ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too high)
    end

    local.get $ptr
    i32.load
  )

  ;; Compare strings: __string_compare(ptr1: i32, ptr2: i32) -> i32
  ;; Returns: 0 if equal, -1 if ptr1 < ptr2, 1 if ptr1 > ptr2
  (func $string_compare (export "__string_compare") (param $ptr1 i32) (param $ptr2 i32) (result i32)
    (local $len1 i32)
    (local $len2 i32)
    (local $min_len i32)
    (local $i i32)
    (local $byte1 i32)
    (local $byte2 i32)

    ;; SECURITY: Validate ptr1
    local.get $ptr1
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid ptr1 (too low)
    end

    local.get $ptr1
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid ptr1 (too high)
    end

    ;; SECURITY: Validate ptr2
    local.get $ptr2
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid ptr2 (too low)
    end

    local.get $ptr2
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid ptr2 (too high)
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

        ;; Load bytes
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

        ;; Compare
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

    ;; Equal
    i32.const 0
  )

  ;; Concatenate strings: __string_concat(ptr1: i32, ptr2: i32) -> new_ptr: i32
  (func $string_concat (export "__string_concat") (param $ptr1 i32) (param $ptr2 i32) (result i32)
    (local $len1 i32)
    (local $len2 i32)
    (local $new_len i32)
    (local $new_ptr i32)
    (local $i i32)

    ;; SECURITY: Validate ptr1
    local.get $ptr1
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid ptr1 (too low)
    end

    local.get $ptr1
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid ptr1 (too high)
    end

    ;; SECURITY: Validate ptr2
    local.get $ptr2
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid ptr2 (too low)
    end

    local.get $ptr2
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid ptr2 (too high)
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
      unreachable  ;; ERROR: Corrupted string (negative length)
    end

    local.get $len2
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Corrupted string (negative length)
    end

    ;; Calculate new length
    local.get $len1
    local.get $len2
    i32.add
    local.set $new_len

    ;; SECURITY: Check for overflow in new_len
    local.get $new_len
    local.get $len1
    i32.lt_u
    if
      unreachable  ;; ERROR: Integer overflow in concatenation
    end

    ;; SECURITY: Check total length doesn't exceed max
    local.get $new_len
    global.get $MAX_STRING_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: Concatenated string exceeds maximum
    end

    ;; Get new pointer
    call $get_pool_ptr
    local.set $new_ptr

    ;; Check space
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $new_len
    i32.add
    global.get $POOL_END
    i32.gt_u
    if
      unreachable  ;; String pool overflow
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
    call $set_pool_ptr

    ;; Return new pointer
    local.get $new_ptr
  )
)
