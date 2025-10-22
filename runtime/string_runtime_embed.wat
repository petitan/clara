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
