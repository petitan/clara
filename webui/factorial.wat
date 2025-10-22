(module
  (func $factorial (export "factorial") (param $n f64) (result f64)
    (local $result f64)
    (local $i f64)
    ;; PRECONDITION: n >= 0
    local.get $n
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation: n must be non-negative
    end
    ;; BODY
    f64.const 1
    local.set $result
    f64.const 1
    local.set $i
    loop $for_loop_0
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
        br $for_loop_0
      end
    end
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation: Result must be positive
    end
    local.get $result
  )
)