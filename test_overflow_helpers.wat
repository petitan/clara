(module
  ;; Test integer overflow runtime helpers

  (func $i32_add_checked (param $a i32) (param $b i32) (result i32)
    (local $result i32)

    ;; Perform addition
    local.get $a
    local.get $b
    i32.add
    local.set $result

    ;; Check for positive overflow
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

    ;; Check for negative overflow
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
      unreachable
    end

    local.get $result
  )

  (func $test (export "test") (result i32)
    i32.const 100
    i32.const 200
    call $i32_add_checked
  )
)
