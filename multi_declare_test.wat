(module
  (func $calculate_area (export "calculate_area") (param $width f64) (param $height f64) (result f64)
    (local $result f64)
    (local $perimeter f64)
    (local $area f64)
    (local $diagonal f64)
    ;; BODY
    f64.const 2
    local.get $width
    local.get $height
    f64.add
    f64.mul
    local.set $perimeter
    local.get $width
    local.get $height
    f64.mul
    local.set $area
    f64.const 0
    local.set $diagonal
    local.get $area
    local.set $result
    ;; POSTCONDITION: result == width * height
    local.get $result
    local.get $width
    local.get $height
    f64.mul
    f64.eq
    i32.eqz
    if
      unreachable  ;; Contract violation: Result must equal width * height
    end
    local.get $result
  )
  (func $swap_demo (export "swap_demo") (param $x f64) (param $y f64) (result f64)
    (local $result f64)
    (local $temp f64)
    (local $a f64)
    (local $b f64)
    ;; BODY
    local.get $x
    local.set $temp
    local.get $y
    local.set $a
    local.get $temp
    local.set $b
    local.get $a
    local.get $b
    f64.add
    local.set $result
    ;; POSTCONDITION: result == x + y
    local.get $result
    local.get $x
    local.get $y
    f64.add
    f64.eq
    i32.eqz
    if
      unreachable  ;; Contract violation: Result must equal x + y (sum of swapped values)
    end
    local.get $result
  )
)