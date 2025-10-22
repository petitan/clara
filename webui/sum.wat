(module
  (func $sum_to_n (export "sum_to_n") (param $n f64) (result f64)
    (local $result f64)
    (local $i f64)
    (local $sum f64)
    ;; BODY
    f64.const 0
    local.set $i
    f64.const 0
    local.set $sum
    loop $while_loop_0
      local.get $i
      local.get $n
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
        br $while_loop_0
      end
    end
    local.get $sum
    local.set $result
    ;; POSTCONDITION: result >= 0
    local.get $result
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation: Result must be non-negative
    end
    local.get $result
  )
)