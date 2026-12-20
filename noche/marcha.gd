extends RefCounted

# Metros por segundo. El anfitrión aplica estos límites también a clientes antiguos.
const FORWARD := 2.65
const SIDE := 2.4
const BACK := 1.7
const ACCEL := 10.0
const BRAKE := 17.0
const AIR := 1.6
const STRIDE := PI / 1.08

static func velocity(current: Vector3, axes: Vector2, yaw: float, grounded: bool, dt: float) -> Vector3:
	var stick := axes.limit_length(1.)
	if stick.length_squared() < .001:
		stick = Vector2.ZERO
	var target := Vector3(stick.x * SIDE, 0., stick.y * (BACK if stick.y > 0. else FORWARD))
	target = target.rotated(Vector3.UP, -yaw)
	var rate := BRAKE if target.is_zero_approx() or current.dot(target) < 0. else ACCEL
	return current.move_toward(target, (rate if grounded else AIR) * dt).limit_length(FORWARD)
