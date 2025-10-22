(module
  (func $safe_divide (export "safe_divide") (param $a f64) (param $b f64) (result f64)
    (local $result f64)
    ;; PRECONDITION: b != 0
    local.get $b
    f64.const 0
    f64.eq
    if
      unreachable  ;; Contract violation: Divisor cannot be zero
    end
    ;; BODY
    local.get $a
    local.get $b
    f64.div
    local.set $result
    ;; POSTCONDITION: result * b == a
    local.get $result
    local.get $b
    f64.mul
    local.get $a
    f64.eq
    i32.eqz
    if
      unreachable  ;; Contract violation: Result must satisfy: result * b == a
    end
    local.get $result
  )
)