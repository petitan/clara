(module
  ;; Memory for arrays and strings
  (memory (export "memory") 1)

  ;; Array Runtime

  (global $heap_ptr (mut i32) (i32.const 4))

  (func $__array_new (export "__array_new") (param $length i32) (result i32)
    (local $ptr i32)
    (local $size i32)
    local.get $length
    i32.const 8
    i32.mul
    i32.const 4
    i32.add
    local.set $size
    global.get $heap_ptr
    local.set $ptr
    local.get $ptr
    local.get $length
    i32.store
    global.get $heap_ptr
    local.get $size
    i32.add
    global.set $heap_ptr
    local.get $ptr
  )

  (func $__array_length (export "__array_length") (param $ptr i32) (result i32)
    local.get $ptr
    i32.load
  )

  (func $__array_get (export "__array_get") (param $ptr i32) (param $index i32) (result f64)
    (local $length i32)
    local.get $ptr
    i32.load
    local.set $length
    local.get $index
    i32.const 0
    i32.lt_s
    if
      unreachable
    end
    local.get $index
    local.get $length
    i32.ge_s
    if
      unreachable
    end
    local.get $ptr
    i32.const 4
    i32.add
    local.get $index
    i32.const 8
    i32.mul
    i32.add
    f64.load
  )

  (func $__array_set (export "__array_set") (param $ptr i32) (param $index i32) (param $value f64)
    (local $length i32)
    local.get $ptr
    i32.load
    local.set $length
    local.get $index
    i32.const 0
    i32.lt_s
    if
      unreachable
    end
    local.get $index
    local.get $length
    i32.ge_s
    if
      unreachable
    end
    local.get $ptr
    i32.const 4
    i32.add
    local.get $index
    i32.const 8
    i32.mul
    i32.add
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
  (func $max (export "max") (param $a f64) (param $b f64) (result f64)
    (local $result f64)
    ;; BODY
    local.get $a
    local.get $b
    f64.gt
    if (result f64)
      local.get $a
    else
      local.get $b
    end
    local.set $result
    ;; POSTCONDITION: result >= a and result >= b
    local.get $result
    local.get $a
    f64.ge
    local.get $result
    local.get $b
    f64.ge
    i32.and
    i32.eqz
    if
      unreachable  ;; Contract violation: Result must be >= both inputs
    end
    local.get $result
  )
)