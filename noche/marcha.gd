extends RefCounted

# Metros por segundo. El anfitrión aplica estos límites también a clientes antiguos.
const FORWARD := 3.4
const SIDE := 3.0
const BACK := 2.1
const RUN := 5.6
const ACCEL := 14.0
const BRAKE := 24.0
const AIR := 1.6
const STRIDE := PI / 1.08

static func velocity(current: Vector3, axes: Vector2, yaw: float, grounded: bool, dt: float, fast := false, arcade := false) -> Vector3:
	var stick := axes.limit_length(1.)
	if stick.length_squared() < .001:
		stick = Vector2.ZERO
	var target := Vector3(stick.x * SIDE, 0., stick.y * (BACK if stick.y > 0. else FORWARD))
	if fast:target *= RUN / FORWARD
	target = target.rotated(Vector3.UP, -yaw)
	var rate := BRAKE if target.is_zero_approx() or current.dot(target) < 0. else ACCEL
	var air_rate := (13.0 if target.is_zero_approx() else 7.5) if arcade else AIR
	return current.move_toward(target, (rate if grounded else air_rate) * dt).limit_length(RUN)
