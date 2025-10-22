(module
  (func $is_in_range (export "is_in_range") (param $x f64) (param $min f64) (param $max f64) (result i32)
    (local $result i32)
    (local $above_min i32)
    (local $below_max i32)
    ;; BODY
    local.get $x
    local.get $min
    f64.ge
    local.set $above_min
    local.get $x
    local.get $max
    f64.le
    local.set $below_max
    local.get $above_min
    local.get $below_max
    i32.and
    local.set $result
    ;; POSTCONDITION: not result or x >= min and x <= max
    local.get $result
    i32.eqz
    local.get $x
    local.get $min
    f64.ge
    local.get $x
    local.get $max
    f64.le
    i32.and
    i32.or
    i32.eqz
    if
      unreachable  ;; Contract violation: If result is true, then x must be in range [min, max]
    end
    local.get $result
  )
  (func $is_valid (export "is_valid") (param $age f64) (param $has_license i32) (result i32)
    (local $result i32)
    (local $is_adult i32)
    ;; BODY
    local.get $age
    f64.const 18
    f64.ge
    local.set $is_adult
    local.get $is_adult
    local.get $has_license
    i32.and
    local.set $result
    ;; POSTCONDITION: not result or age >= 18 and has_license
    local.get $result
    i32.eqz
    local.get $age
    f64.const 18
    f64.ge
    local.get $has_license
    i32.and
    i32.or
    i32.eqz
    if
      unreachable  ;; Contract violation: If result is true, then age >= 18 and has_license must be true
    end
    local.get $result
  )
  (func $can_access (export "can_access") (param $is_member i32) (param $is_guest i32) (result i32)
    (local $result i32)
    ;; BODY
    local.get $is_member
    local.get $is_guest
    i32.or
    local.set $result
    ;; POSTCONDITION: not result or is_member or is_guest
    local.get $result
    i32.eqz
    local.get $is_member
    local.get $is_guest
    i32.or
    i32.or
    i32.eqz
    if
      unreachable  ;; Contract violation: If result is true, then is_member or is_guest must be true
    end
    local.get $result
  )
  (func $is_locked (export "is_locked") (param $is_open i32) (result i32)
    (local $result i32)
    ;; BODY
    local.get $is_open
    i32.eqz
    local.set $result
    ;; POSTCONDITION: not result or not is_open
    local.get $result
    i32.eqz
    local.get $is_open
    i32.eqz
    i32.or
    i32.eqz
    if
      unreachable  ;; Contract violation: If result is true, then is_open must be false
    end
    local.get $result
  )
)