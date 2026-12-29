extends RefCounted

## Actions take the puppets out of their opening pose, play a short phrase,
## then return them to their marks. Positions are in stage coordinates.
const LEADS := ["creep", "hop", "dive", "twirl", "slide", "flutter", "strut", "roll", "float"]
const TOYS := ["grow", "shake", "shine", "shrink", "spin", "lift", "bounce", "fall", "nod", "teeter"]
const DUETS := ["rocket", "hide", "orbit", "sway", "race", "leap", "bow", "sleep", "freeze", "wave"]
const EXTRAS := ["curtain", "trail", "step"]
const LEFT := Vector3(-1.18, -.39, 0)
const RIGHT := Vector3(1.18, -.509, 0)
const ACT_TIME := 2.64


static func sound(verb: String) -> String:
	match verb:
		"rocket", "race":
			return "boost"
		"shine", "twirl", "spin", "orbit":
			return "secret"
		"bow", "nod", "sleep", "hide", "freeze", "creep":
			return "place"
		"hop", "strut", "leap", "bounce", "fall", "grow":
			return "spring"
		"shake", "teeter", "sway", "wave":
			return "trade"
		"shrink":
			return "undo"
	return "glide"


static func apply(who: Node3D, actor: int, verb: String, u: float, still: bool) -> void:
	var hero := actor == 0
	var direction := 1. if hero else -1.
	var start := LEFT if hero else RIGHT
	var p := start
	var yaw := .22 * direction
	var pitch := -.1
	var tilt := 0.
	var stretch := 1.
	var size := 1.33 if hero else 1.28
	var t := smoothstep(0., 1., u)
	var arc := sin(u * PI)
	var lift := sin(t * PI)
	var cycle := u * TAU
	var beat := sin(cycle * 3.)
	var bounce := absf(beat)
	var off := direction * sin(cycle * 2.)
	var roll := smoothstep(.1, .9, u)
	var prep := smoothstep(.01, .13, u) - smoothstep(.13, .21, u)
	var envelope := smoothstep(.01, .13, u) * (1. - smoothstep(.85, 1., u))
	var play := (hero and verb in LEADS) or (not hero and verb in TOYS) or verb in DUETS or verb in EXTRAS
	if still and play and u < 1.:
		# A fixed pose and a spotlight replace the motion.
		yaw = .1
		tilt = direction * (.13 if verb not in ["fall", "sleep"] else .53)
		p.y += .1
		if verb == "grow":
			size *= 1.22
		if verb == "shrink":
			size *= .67
		if verb == "teeter":
			tilt = -.71
			pitch = .73
			p += Vector3(.43, -.2, .37)
	elif play:
		match verb:
			"creep":
				p += Vector3(.73 * lift, (.105 * bounce - .21) * envelope, 0)
				tilt = -.10 * beat * envelope
				yaw += .31 * arc
			"hop":
				p.y += bounce * .62 * envelope
				p.x += .63 * lift
				tilt = .21 * off * envelope
				stretch += (bounce * .18 - .074) * envelope
			"dive":
				p.y += .41 * sin(t * TAU) + .16 * lift
				p.x += .85 * lift
				tilt = -.78 * sin(t * TAU)
				yaw += .47 * arc
			"twirl", "spin":
				yaw += TAU * roll * direction * 2
				p.y += .53 * lift
				tilt = .23 * arc
				p.x += .34 * direction * lift
			"slide":
				p.x += .56 * sin(t * TAU) + .27 * lift
				tilt = -.30 * sin(cycle) * envelope
				p.y -= .09 * arc
			"flutter", "float":
				p.x += .61 * lift
				p.y += (.5 if verb == "float" else .62 + .09 * beat) * arc
				tilt = -.16 * off * envelope
			"strut":
				tilt = -.24 * beat * envelope
				p.x += .8 * lift
				p.y += (.16 * bounce - .16) * envelope
				pitch -= .14 * arc
			"roll":
				tilt = -TAU * roll
				p.x += .76 * lift
				p.y += .19 * arc - .18 * prep
			"grow", "shrink":
				var amount := (.47 if verb == "grow" else -.68) * (1. + .069 * beat) * envelope
				size *= 1. + amount
				p.y += .55 * amount
				tilt = .11 * arc
			"shake":
				p.x += .067 * sin(cycle * 11.) * arc
				tilt = .31 * sin(cycle * 7.) * arc
				p.y += .07 * arc
			"teeter":
				# Rock around the rim, nearly topple, then recover. A round
				# biscuit needs depth and travel to show more than a spin.
				var rock := sin(cycle * 2.14) * envelope * (1. - .43 * smoothstep(.61, .97, u))
				tilt = -.72 * rock
				pitch += .83 * rock
				p.x += .49 * rock
				p.y -= .61 * (1. - cos(.83 * rock))
				p.z += .47 * rock
			"shine":
				p.y += .32 * lift
				yaw += .49 * beat * arc
				size *= 1. + .14 * bounce * arc
			"lift":
				p.y += .91 * lift - .13 * prep
				tilt = .16 * beat * arc
				yaw += .47 * lift
			"bounce":
				p.y += .77 * bounce * envelope
				stretch += .27 * (bounce - .45) * envelope
			"fall":
				tilt = -1.24 * envelope
				p.x += .41 * arc
				p.y -= .17 * lift
			"nod":
				pitch += .81 * bounce * arc
				p.y -= .12 * bounce * arc
			"rocket":
				p.y += .94 * pow(lift, 1.8) - .19 * prep
				p.x += .31 * direction * arc
				size *= 1. - .33 * lift
				stretch += .14 * lift - .16 * prep
				tilt += direction * .16 * sin(cycle) * arc
			"hide":
				p.x -= 2.19 * direction * lift
				size *= 1. - .67 * envelope
				tilt = direction * .34 * arc
				p.y -= .24 * lift
			"orbit":
				var phase := TAU * roll
				p.x = start.x * cos(phase)
				p.y = start.y + .46 * envelope + .61 * direction * sin(phase)
				p.z += direction * .33 * sin(phase)
				size *= 1. - .36 * envelope
				yaw += TAU * t * direction
			"sway":
				p.x += .47 * off * envelope * direction
				tilt = .34 * sin(cycle * 2. + .24) * envelope
				p.y += .18 * bounce * arc
			"race":
				p.x += 1.32 * sin(cycle) * arc
				tilt -= .44 * cos(cycle) * arc
				yaw += .56 * cos(cycle) * arc
				p.y += .11 * bounce * arc
			"leap":
				p.y += .81 * absf(sin(cycle)) * envelope - .14 * prep
				p.x += .23 * direction * arc
				stretch += .11 * bounce * arc - .16 * prep
			"bow", "curtain":
				pitch += .95 * envelope
				p.y -= .23 * envelope
				tilt = .11 * direction * arc
			"sleep":
				tilt = -.73 * direction * envelope
				p.x += .34 * direction * arc
				p.y -= .32 * envelope
				stretch -= .13 * arc
			"freeze":
				p.y += .32 * envelope
				tilt = -.34 * direction * envelope
				pitch += .17 * arc
			"wave":
				tilt = .34 * beat * arc
				yaw += .63 * off * arc
				p.y += .23 * arc
			"step", "trail":
				yaw += direction * .34 * beat * arc
				p.y += .29 * arc
				tilt = .11 * off * arc
	elif not still:
		# The listening puppet follows the speaker.
		yaw += direction * .36 * arc
		tilt = -.12 * direction * arc
		pitch += .12 * beat * arc
	who.position = p
	who.rotation = Vector3(pitch, yaw, tilt)
	who.scale = Vector3(1. / sqrt(stretch), stretch, 1. / sqrt(stretch)) * size
