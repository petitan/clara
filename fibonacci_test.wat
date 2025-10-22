(module
  (func $fibonacci (export "fibonacci") (param $n f64) (result f64)
    (local $result f64)
    (local $prev f64)
    (local $curr f64)
    (local $temp f64)
    (local $i f64)
    ;; PRECONDITION: n >= 0
    local.get $n
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation: n must be non-negative
    end
    ;; BODY
    local.get $n
    f64.const 1
    f64.le
    if
      local.get $n
      return
    end
    f64.const 0
    local.set $prev
    f64.const 1
    local.set $curr
    f64.const 0
    local.set $temp
    f64.const 2
    local.set $i
    loop $for_loop_0
      local.get $i
      local.get $n
      f64.const 1
      f64.add
      f64.lt
      if
        local.get $prev
        local.get $curr
        f64.add
        local.set $temp
        local.get $curr
        local.set $prev
        local.get $temp
        local.set $curr
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_0
      end
    end
    local.get $curr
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