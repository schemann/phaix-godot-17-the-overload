extends OmniLight3D
## A ceiling lamp: the light and the block it hangs from. A room puts one at every one of its lamp spots.

const OFF_GLASS := preload("fixture_off.tres") ## The fixture's glass when the lamp is off: it no longer glows.

@onready var fixture: MeshInstance3D = $Fixture
@onready var energy := light_energy ## The light the lamp gives when it is on.

## On or off. Off, the lamp gives no light, casts no shadow, and its glass does not glow.
func set_on(on: bool) -> void:
	light_energy = energy if on else 0.0
	shadow_enabled = on
	fixture.material_override = null if on else OFF_GLASS

## The colour of the light. The fixture keeps its own look.
func set_tint(color: Color) -> void:
	light_color = color
