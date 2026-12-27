class_name SoundClip
extends RefCounted

## A short recording that is mixed from soft layers: filtered noise, gliding tones,
## ringing modes of wood or metal, and small grains such as gravel or crumbs.
## Times are in seconds. "decay" is the time after which a layer has lost two thirds.

enum Pass { LOW, BAND, HIGH }

const RATE: int = 32000
const FILTER_STEP: int = 16

var samples: PackedFloat32Array = PackedFloat32Array()
var rate: int = RATE

var _rng: RandomNumberGenerator = null
var _looped: bool = false


func _init(duration: float, rng: RandomNumberGenerator, looped: bool = false, own_rate: int = RATE) -> void:
	rate = own_rate
	samples.resize(int(duration * rate))
	_rng = rng
	_looped = looped


## Noise through a gliding filter. Low resonance sounds like air, high resonance whistles.
func noise(at: float, length: float, from: float, to: float, gain: float, attack: float, decay: float, kind: Pass = Pass.LOW, resonance: float = 0.7) -> SoundClip:
	# Narrow filters let less noise through, this evens it out.
	var level: float = gain * clampf(sqrt(3000.0 / from), 0.8, 4.0)
	var total: int = int(length * rate)
	var first: float = 0.0
	var second: float = 0.0
	var damping: float = 1.0 / resonance
	var a1: float = 0.0
	var a2: float = 0.0
	var a3: float = 0.0
	for i: int in total:
		if i % FILTER_STEP == 0:
			var share: float = float(i) / total
			var bend: float = tan(PI * minf(from * pow(to / from, share), rate * 0.45) / rate)
			a1 = 1.0 / (1.0 + bend * (bend + damping))
			a2 = bend * a1
			a3 = bend * a2
		var raw: float = _rng.randf_range(-1.0, 1.0)
		var rest: float = raw - second
		var band: float = a1 * first + a2 * rest
		var low: float = second + a2 * first + a3 * rest
		first = 2.0 * band - first
		second = 2.0 * low - second
		var value: float = low
		if kind == Pass.BAND:
			value = band
		elif kind == Pass.HIGH:
			value = raw - damping * band - low
		_put(at, i, value * level * _envelope(i, total, attack, decay))
	return self


func tone(at: float, length: float, from: float, to: float, gain: float, attack: float, decay: float) -> SoundClip:
	var total: int = int(length * rate)
	var phase: float = 0.0
	for i: int in total:
		phase += TAU * (to + (from - to) * exp(-5.0 * i / total)) / rate
		_put(at, i, sin(phase) * gain * _envelope(i, total, attack, decay))
	return self


## Struck object. Each mode is [frequency, gain, decay].
func ring(at: float, modes: Array, gain: float, attack: float = 0.002) -> SoundClip:
	for mode: Array in modes:
		var length: float = float(mode[2]) * 5.0
		tone(at, length, mode[0], mode[0], gain * float(mode[1]), attack, mode[2])
	return self


## Sustained tone of a blown or bowed instrument. The table holds one full wave.
func hold(at: float, length: float, pitch: float, table: PackedFloat32Array, gain: float, rise: float, fall: float, vibrato: float) -> SoundClip:
	var total: int = int((length + fall) * rate)
	var held: float = length * rate
	var step: float = pitch * table.size() / rate
	var position: float = 0.0
	var swing: float = TAU * 5.2 / rate
	for i: int in total:
		position += step * (1.0 + vibrato * sin(swing * i))
		var loud: float = minf(1.0, i / (rise * rate))
		if i > held:
			loud *= 1.0 - (i - held) / (fall * rate)
		_put(at, i, table[int(position) % table.size()] * gain * loud)
	return self


func seconds() -> float:
	return float(samples.size()) / rate


## Many tiny filtered ticks: gravel, crumbs, leaves, sparks.
func grains(at: float, length: float, count: int, low: float, high: float, gain: float, size: float = 0.006) -> SoundClip:
	for i: int in count:
		var spot: float = at + length * pow(_rng.randf(), 1.4)
		var pitch: float = _rng.randf_range(low, high)
		noise(spot, size * 5.0, pitch, pitch * 0.7, gain * _rng.randf_range(0.3, 1.0), size * 0.25, size, Pass.BAND, 1.6)
	return self


## Takes harsh edges off, sets the loudness and closes the end without a click.
func finish(peak: float) -> SoundClip:
	var highest: float = 0.0001
	for i: int in samples.size():
		samples[i] = tanh(samples[i])
		highest = maxf(highest, absf(samples[i]))
	var tail: int = mini(samples.size(), int(0.02 * rate))
	for i: int in samples.size():
		var close: float = 1.0 if _looped else minf(1.0, float(samples.size() - i) / tail)
		samples[i] *= peak / highest * close
	return self


func stream() -> AudioStreamWAV:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i: int in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var out: AudioStreamWAV = AudioStreamWAV.new()
	out.format = AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate = rate
	out.data = bytes
	if _looped:
		out.loop_mode = AudioStreamWAV.LOOP_FORWARD
		out.loop_end = samples.size()
	return out


func _envelope(i: int, total: int, attack: float, decay: float) -> float:
	var time: float = float(i) / rate
	var rise: float = 1.0
	if time < attack:
		rise = 0.5 - 0.5 * cos(PI * time / attack)
	var close: float = minf(1.0, float(total - i) / (0.004 * rate))
	return rise * close * exp(-maxf(0.0, time - attack) / decay)


func _put(at: float, offset: int, value: float) -> void:
	var index: int = int(at * rate) + offset
	if _looped:
		samples[index % samples.size()] += value
	elif index < samples.size():
		samples[index] += value
