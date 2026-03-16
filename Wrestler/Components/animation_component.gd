class_name AnimationComponent extends AnimationPlayer

## Signal that the animation has finished.
signal anim_finished(anim_name: String)

func _ready() -> void:
	animation_finished.connect(_on_anim_finished)

## Plays the animation if it exists.
func play_anim(anim_name: String) -> void:
	if has_animation(anim_name):
		play(anim_name)
	else:
		push_warning("AnimationComponent: '%s' not found." % anim_name)

## Emits a signal whenever a current animation finishes.
func _on_anim_finished(anim_name: String) -> void:
	anim_finished.emit(anim_name)
