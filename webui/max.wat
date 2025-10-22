(module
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