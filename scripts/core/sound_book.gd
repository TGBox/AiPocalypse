class_name SoundBook
extends RefCounted

## Recipes for all sounds of the game. Every sound has several variants,
## so that nothing repeats exactly, least of all footsteps.

const VARIANTS: Dictionary = {
	"step_stone": 5, "step_wood": 5, "step_dirt": 5, "step_metal": 5,
	"shot": 3, "boom": 2, "rifle": 2, "nail": 4, "zap": 3, "swing": 3, "punch": 3, "slice": 3,
	"blower": 2, "wreath": 2, "flesh": 4, "clank": 4, "fall": 2, "scrap": 2, "splat": 2,
	"open": 2, "bag": 2, "reload": 2, "bons": 2, "eat": 2, "spray": 1, "miss": 3,
	"click": 3, "type": 4, "alarm": 1, "level": 1, "knell": 1,
}

var _rng: RandomNumberGenerator = null


func _init(rng: RandomNumberGenerator) -> void:
	_rng = rng


func sound(id: String) -> SoundClip:
	match id:
		"step_stone":
			return _step(0.17, 620.0, 125.0).noise(0.012, 0.09, 2100.0, 900.0, 0.10, 0.008, 0.022, SoundClip.Pass.BAND).finish(0.34)
		"step_wood":
			return _step(0.24, 420.0, 115.0).ring(0.004, [[_near(172.0), 0.30, 0.035], [_near(263.0), 0.16, 0.024], [_near(418.0), 0.06, 0.014]], 1.0, 0.004).finish(0.36)
		"step_dirt":
			return _step(0.20, 520.0, 110.0).grains(0.006, 0.09, 11, 700.0, 2300.0, 0.30).finish(0.32)
		"step_metal":
			return _step(0.34, 520.0, 125.0).ring(0.003, [[_near(236.0), 0.13, 0.060], [_near(391.0), 0.07, 0.050], [_near(655.0), 0.03, 0.030]], 1.0, 0.004).finish(0.32)
		"shot":
			return _gun(0.75, 1.0).finish(0.70)
		"rifle":
			return _gun(1.05, 0.82).noise(0.05, 0.9, 900.0, 220.0, 0.22, 0.05, 0.22).finish(0.78)
		"boom":
			return _gun(1.30, 0.62).noise(0.0, 0.5, 700.0, 140.0, 1.0, 0.004, 0.13).tone(0.0, 0.6, 96.0, 42.0, 0.6, 0.004, 0.14).finish(0.85)
		"nail":
			return _clip(0.30).noise(0.0, 0.05, 2600.0, 900.0, 0.55, 0.002, 0.012, SoundClip.Pass.BAND, 0.9).tone(0.0, 0.12, _near(170.0), 70.0, 0.7, 0.002, 0.030) \
				.ring(0.004, [[_near(610.0), 0.12, 0.018], [_near(987.0), 0.07, 0.012]], 1.0).noise(0.02, 0.22, 3400.0, 1800.0, 0.10, 0.010, 0.050, SoundClip.Pass.BAND, 0.8).finish(0.50)
		"zap":
			return _clip(0.50).noise(0.0, 0.40, 1900.0, 420.0, 0.45, 0.006, 0.090, SoundClip.Pass.BAND, 2.4).tone(0.0, 0.42, _near(640.0), 130.0, 0.32, 0.008, 0.100) \
				.tone(0.0, 0.42, _near(646.0), 131.0, 0.24, 0.008, 0.100).grains(0.02, 0.28, 16, 1500.0, 3600.0, 0.22, 0.003).tone(0.0, 0.2, 90.0, 50.0, 0.4, 0.005, 0.05).finish(0.52)
		"swing":
			return _clip(0.28).noise(0.0, 0.25, _near(420.0), _near(1150.0), 0.8, 0.110, 0.045, SoundClip.Pass.BAND, 1.3).finish(0.26)
		"miss":
			return _clip(0.30).noise(0.0, 0.28, _near(1500.0), 480.0, 0.7, 0.030, 0.070, SoundClip.Pass.BAND, 2.0).finish(0.20)
		"punch":
			return _clip(0.26).noise(0.0, 0.14, _near(620.0), 160.0, 1.1, 0.003, 0.030).tone(0.0, 0.20, _near(140.0), 62.0, 0.6, 0.003, 0.040).finish(0.55)
		"slice":
			return _clip(0.34).noise(0.0, 0.12, _near(3200.0), 1400.0, 0.30, 0.012, 0.030, SoundClip.Pass.BAND, 1.1).noise(0.03, 0.20, 700.0, 200.0, 0.9, 0.006, 0.045) \
				.tone(0.03, 0.18, _near(120.0), 60.0, 0.35, 0.004, 0.045).grains(0.05, 0.14, 7, 400.0, 1100.0, 0.5, 0.009).finish(0.50)
		"flesh":
			return _clip(0.34).noise(0.0, 0.16, _near(520.0), 170.0, 1.0, 0.005, 0.036).grains(0.02, 0.17, 9, 300.0, 950.0, 0.7, 0.011).tone(0.0, 0.16, _near(115.0), 62.0, 0.3, 0.004, 0.040).finish(0.46)
		"clank":
			return _clip(0.60).noise(0.0, 0.05, 1500.0, 500.0, 0.5, 0.002, 0.012).ring(0.0, _metal(_near(270.0), 0.10), 0.32).tone(0.0, 0.12, _near(120.0), 70.0, 0.4, 0.003, 0.030).finish(0.42)
		"splat":
			return _clip(1.10).noise(0.0, 0.30, 700.0, 110.0, 1.2, 0.004, 0.070).tone(0.0, 0.32, 95.0, 48.0, 0.5, 0.004, 0.080).grains(0.04, 0.85, 34, 260.0, 1200.0, 0.75, 0.014).finish(0.64)
		"fall":
			return _clip(0.75).noise(0.0, 0.18, 380.0, 120.0, 1.0, 0.008, 0.045).tone(0.0, 0.20, 100.0, 55.0, 0.45, 0.006, 0.050) \
				.noise(0.17, 0.22, 300.0, 100.0, 0.8, 0.010, 0.055).tone(0.17, 0.24, 85.0, 50.0, 0.4, 0.008, 0.055).grains(0.25, 0.30, 6, 500.0, 1300.0, 0.14).finish(0.50)
		"scrap":
			return _scrap()
		"blower":
			return _blower()
		"wreath":
			return _clip(0.50).noise(0.0, 0.40, _near(500.0), 1300.0, 0.6, 0.090, 0.090, SoundClip.Pass.BAND, 1.0).grains(0.04, 0.34, 20, 1600.0, 3600.0, 0.24, 0.004).finish(0.34)
		"open":
			return _clip(0.70).ring(0.0, [[_near(310.0), 0.4, 0.020], [_near(520.0), 0.2, 0.012]], 0.8).noise(0.05, 0.45, 260.0, 420.0, 0.5, 0.16, 0.12, SoundClip.Pass.BAND, 3.0) \
				.noise(0.42, 0.16, 300.0, 120.0, 0.9, 0.006, 0.040).tone(0.42, 0.18, 94.0, 58.0, 0.5, 0.005, 0.045).finish(0.40)
		"bag":
			return _clip(0.40).noise(0.0, 0.30, _near(1300.0), 800.0, 0.35, 0.060, 0.070, SoundClip.Pass.BAND, 0.8).grains(0.03, 0.26, 14, 900.0, 2600.0, 0.26, 0.007).finish(0.24)
		"reload":
			return _clip(0.50).ring(0.0, [[_near(720.0), 0.25, 0.014], [_near(1180.0), 0.12, 0.010]], 0.9).noise(0.0, 0.04, 1800.0, 900.0, 0.35, 0.002, 0.010) \
				.ring(0.20, [[_near(480.0), 0.35, 0.020], [_near(860.0), 0.16, 0.012]], 1.0).noise(0.20, 0.07, 1300.0, 500.0, 0.5, 0.002, 0.016).tone(0.20, 0.10, 150.0, 80.0, 0.4, 0.003, 0.025).finish(0.38)
		"bons":
			return _clip(0.32).grains(0.0, 0.22, 16, 1400.0, 3400.0, 0.35, 0.004).noise(0.0, 0.2, 2200.0, 1500.0, 0.10, 0.03, 0.05, SoundClip.Pass.BAND).finish(0.22)
		"eat":
			return _clip(0.62).grains(0.0, 0.10, 9, 500.0, 1500.0, 0.6, 0.008).grains(0.22, 0.10, 8, 450.0, 1300.0, 0.5, 0.008).grains(0.42, 0.10, 6, 400.0, 1100.0, 0.4, 0.009).finish(0.32)
		"spray":
			return _clip(0.65).noise(0.0, 0.55, 3000.0, 3800.0, 0.5, 0.050, 0.30, SoundClip.Pass.BAND, 0.7).finish(0.20)
		"alarm":
			return _clip(1.9).ring(0.0, _bell(98.0, 0.55), 0.42, 0.020).noise(0.0, 0.5, 300.0, 90.0, 0.5, 0.03, 0.12).finish(0.46)
		"knell":
			return _clip(4.2).ring(0.0, _bell(130.8, 1.3), 0.45, 0.006).ring(1.8, _bell(130.8, 1.1), 0.25, 0.006).finish(0.55)
		"level":
			return _clip(1.7).ring(0.0, _mallet(392.0), 0.5, 0.004).ring(0.14, _mallet(493.9), 0.5, 0.004).ring(0.28, _mallet(587.3), 0.55, 0.004).ring(0.46, _mallet(784.0), 0.5, 0.004).finish(0.40)
		"type":
			return _clip(0.05).noise(0.0, 0.03, _near(1500.0), 700.0, 0.4, 0.002, 0.006, SoundClip.Pass.BAND, 0.9).tone(0.0, 0.03, _near(210.0), 160.0, 0.3, 0.002, 0.008).finish(0.13)
	return _clip(0.09).ring(0.0, [[_near(330.0), 0.5, 0.012], [_near(560.0), 0.18, 0.007]], 1.0, 0.003).noise(0.0, 0.02, 1400.0, 800.0, 0.15, 0.002, 0.005).finish(0.24)


## Slowly breathing pad with wind and a few lonely noises. Loops without a seam.
func music(track: String) -> SoundClip:
	var chords: Dictionary = {
		"burg": [82.4, 110.0, 164.8, 246.9], "tief": [61.7, 82.4, 98.0, 164.8], "stadt": [73.4, 98.0, 146.8, 233.1],
		"orgel": [98.0, 130.8, 196.0, 311.1], "amt": [87.3, 116.5, 174.6, 220.0], "titel": [65.4, 130.8, 155.6, 196.0],
	}
	var length: float = 24.0
	var clip: SoundClip = SoundClip.new(length, _rng, true)
	_pad(clip, chords.get(track, chords["stadt"]), length)
	for i: int in 6:
		var breeze: float = 170.0 if track in ["tief", "orgel", "amt"] else 330.0
		clip.noise(i * 4.0 + _rng.randf() * 1.5, 7.0, _near(breeze), _near(breeze * 1.5), 0.05 if track == "orgel" else 0.11, 3.0, 1.6, SoundClip.Pass.BAND, 1.1)
	match track:
		"burg":
			for at: float in [3.5, 15.2]:
				clip.ring(at, _bell(220.0, 0.9), 0.045, 0.01)
			for at: float in [8.0, 8.7, 19.6]:
				clip.tone(at, 0.4, 82.0, 60.0, 0.12, 0.01, 0.08)
		"tief":
			for at: float in [1.7, 6.4, 7.1, 13.8, 20.9]:
				clip.tone(at, 0.35, _near(760.0), 1050.0, 0.045, 0.004, 0.05)
			for at: float in [10.5, 22.0]:
				clip.ring(at, _metal(92.0, 0.8), 0.07, 0.03)
		"stadt":
			for at: float in [5.0, 5.9, 17.4]:
				_crow(clip, at)
			clip.ring(11.5, _bell(146.8, 1.4), 0.06, 0.01)
		"orgel":
			for at: float in [2.0, 10.0, 18.0]:
				clip.ring(at, _bell(98.0, 1.8), 0.07, 0.02)
		"amt":
			for at: int in 24:
				clip.ring(at, [[620.0 if at % 2 == 0 else 540.0, 1.0, 0.010]], 0.022, 0.002)
			clip.ring(13.0, _bell(174.6, 0.8), 0.035, 0.01)
		"titel":
			for note: Array in [[1.0, 261.6], [4.0, 311.1], [7.0, 293.7], [10.0, 196.0], [13.0, 261.6], [16.0, 233.1], [19.0, 196.0]]:
				clip.ring(note[0], _mallet(note[1]), 0.075, 0.012)
	return clip.finish(0.55)


func _clip(seconds: float) -> SoundClip:
	return SoundClip.new(seconds, _rng)


func _near(pitch: float) -> float:
	return pitch * _rng.randf_range(0.92, 1.08)


## Heel first, then the rest of the foot. Dull, because people wear shoes.
func _step(length: float, dullness: float, weight: float) -> SoundClip:
	var roll: float = _rng.randf_range(0.030, 0.045)
	return _clip(length).noise(0.0, 0.07, _near(dullness), 140.0, 0.9, 0.005, 0.018).tone(0.0, 0.09, _near(weight), weight * 0.7, 0.24, 0.005, 0.018) \
		.noise(roll, 0.08, _near(dullness * 1.3), 200.0, 0.40, 0.008, 0.020)


## Crack, body, pressure wave and the echo between the houses.
func _gun(length: float, pitch: float) -> SoundClip:
	return _clip(length).noise(0.0, 0.05, 5200.0 * pitch, 1800.0 * pitch, 0.55, 0.0008, 0.007) \
		.noise(0.0, 0.26, _near(2300.0) * pitch, 300.0 * pitch, 1.7, 0.0015, 0.042).tone(0.0, 0.25, _near(150.0) * pitch, 52.0 * pitch, 0.75, 0.002, 0.045) \
		.noise(0.03, length - 0.05, 850.0 * pitch, 180.0, 0.26, 0.020, 0.14).noise(0.13, length - 0.15, 600.0 * pitch, 160.0, 0.13, 0.030, 0.13)


func _scrap() -> SoundClip:
	var clip: SoundClip = _clip(1.0).noise(0.0, 0.2, 420.0, 130.0, 0.9, 0.005, 0.05).tone(0.0, 0.2, 105.0, 60.0, 0.35, 0.005, 0.05)
	for i: int in 6:
		clip.ring(0.03 + i * 0.09 + _rng.randf() * 0.05, _metal(_near(250.0 + i * 55.0), 0.05), 0.24 - i * 0.03)
	return clip.finish(0.46)


func _blower() -> SoundClip:
	var clip: SoundClip = _clip(0.95)
	clip.noise(0.0, 0.9, 700.0, 1100.0, 0.7, 0.12, 0.30, SoundClip.Pass.BAND, 0.8)
	for partial: int in range(1, 6):
		clip.tone(0.0, 0.9, 74.0 * partial, 96.0 * partial, 0.30 / partial, 0.10, 0.30)
	return clip.finish(0.46)


func _crow(clip: SoundClip, at: float) -> void:
	for i: int in 3:
		clip.noise(at + i * 0.34, 0.26, _near(980.0), 760.0, 0.055, 0.04, 0.07, SoundClip.Pass.BAND, 5.0)


func _metal(base: float, decay: float) -> Array:
	return [[base, 0.8, decay], [base * 1.58, 0.5, decay * 0.8], [base * 2.24, 0.3, decay * 0.55], [base * 2.92, 0.14, decay * 0.35]]


func _bell(base: float, decay: float) -> Array:
	return [[base * 0.5, 0.5, decay * 1.2], [base, 0.8, decay], [base * 1.19, 0.4, decay * 0.7], [base * 1.5, 0.25, decay * 0.6], [base * 2.0, 0.30, decay * 0.5], [base * 2.74, 0.10, decay * 0.25]]


func _mallet(base: float) -> Array:
	return [[base, 0.9, 0.28], [base * 2.0, 0.12, 0.12], [base * 3.93, 0.10, 0.05]]


## Each voice consists of two slightly detuned waves. Whole cycles per loop keep it seamless.
func _pad(clip: SoundClip, chord: Array, length: float) -> void:
	for j: int in chord.size():
		for detune: float in [-1.0, 1.5]:
			var turn: float = TAU * roundf(float(chord[j]) * length + detune * 2.0) / length / SoundClip.RATE
			var swell: float = TAU * (j + 1) / length / SoundClip.RATE
			var loud: float = 0.13 / (1.0 + j * 0.35)
			var shift: float = _rng.randf() * TAU
			for i: int in clip.samples.size():
				var wave: float = sin(turn * i)
				clip.samples[i] += (wave + 0.18 * wave * wave * wave) * loud * (0.62 + 0.38 * sin(swell * i + shift))
