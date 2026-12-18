extends Node

var players: Array[AudioStreamPlayer] = []
var next_idx: int = 0
var streams: Dictionary = {}

var bgm_player: AudioStreamPlayer
var bgm_layer: AudioStreamPlayer
var bgm_started: bool = false

func _ready() -> void:
    for i in range(10):
        var p := AudioStreamPlayer.new()
        p.bus = "Master"
        p.volume_db = -5.0
        add_child(p)
        players.append(p)
    _build_all()

func _make_wav(samples: PackedFloat32Array, rate: int = 22050, looped: bool = false) -> AudioStreamWAV:
    var data := PackedByteArray()
    data.resize(samples.size() * 2)
    for i in range(samples.size()):
        var v: float = clampf(samples[i], -1.0, 1.0)
        var s: int = int(v * 32767.0)
        data.encode_s16(i * 2, s)
    var wav := AudioStreamWAV.new()
    wav.format = AudioStreamWAV.FORMAT_16_BITS
    wav.mix_rate = rate
    wav.stereo = false
    wav.data = data
    if looped:
        wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
        wav.loop_begin = 0
        wav.loop_end = samples.size()
    return wav

func _build_all() -> void:
    streams["punch"] = _gen_punch()
    streams["kick"] = _gen_kick()
    streams["hit"] = _gen_hit()
    streams["resonate"] = _gen_resonate()
    streams["overdrive"] = _gen_overdrive()
    streams["pulse_0"] = _gen_pulse(220.0, 440.0, 0.32)
    streams["pulse_1"] = _gen_pulse(360.0, 720.0, 0.36)
    streams["pulse_2"] = _gen_pulse(520.0, 1100.0, 0.30)
    streams["boss"] = _gen_boss()
    streams["bgm_base"] = _gen_bgm_base()
    streams["bgm_over"] = _gen_bgm_over()

func _gen_punch() -> AudioStreamWAV:
    var n := 2400
    var arr := PackedFloat32Array()
    arr.resize(n)
    var phase := 0.0
    for i in range(n):
        var t: float = float(i) / 22050.0
        var env: float = exp(-t * 34.0)
        var freq: float = lerpf(260.0, 75.0, minf(1.0, t * 14.0))
        phase += TAU * freq / 22050.0
        var noise: float = randf_range(-1.0, 1.0) * 0.35
        arr[i] = (sin(phase) * 0.75 + noise) * env
    return _make_wav(arr)

func _gen_kick() -> AudioStreamWAV:
    var n := 3800
    var arr := PackedFloat32Array()
    arr.resize(n)
    var phase := 0.0
    for i in range(n):
        var t: float = float(i) / 22050.0
        var env: float = exp(-t * 22.0)
        var freq: float = lerpf(180.0, 42.0, minf(1.0, t * 10.0))
        phase += TAU * freq / 22050.0
        var noise: float = randf_range(-1.0, 1.0) * 0.45 * exp(-t * 45.0)
        arr[i] = (sin(phase) * 0.85 + noise) * env
    return _make_wav(arr)

func _gen_hit() -> AudioStreamWAV:
    var n := 3000
    var arr := PackedFloat32Array()
    arr.resize(n)
    for i in range(n):
        var t: float = float(i) / 22050.0
        var env: float = exp(-t * 28.0)
        var sq: float = 1.0 if sin(TAU * 110.0 * t) >= 0.0 else -1.0
        var noise: float = randf_range(-1.0, 1.0)
        arr[i] = (sq * 0.35 + noise * 0.55) * env
    return _make_wav(arr)

func _gen_pulse(f0: float, f1: float, dur: float) -> AudioStreamWAV:
    var n: int = int(22050.0 * dur)
    var arr := PackedFloat32Array()
    arr.resize(n)
    var phase := 0.0
    for i in range(n):
        var t: float = float(i) / 22050.0
        var k: float = t / dur
        var freq: float = lerpf(f0, f1, k)
        phase += TAU * freq / 22050.0
        var env: float = sin(PI * clampf(k, 0.0, 1.0))
        arr[i] = (sin(phase) * 0.7 + sin(phase * 2.0) * 0.2) * env
    return _make_wav(arr)

func _gen_resonate() -> AudioStreamWAV:
    var dur: float = 0.52
    var n: int = int(22050.0 * dur)
    var arr := PackedFloat32Array()
    arr.resize(n)
    var p1 := 0.0
    var p2 := 0.0
    for i in range(n):
        var t: float = float(i) / 22050.0
        var k: float = t / dur
        var freq: float = lerpf(300.0, 900.0, k)
        p1 += TAU * freq / 22050.0
        p2 += TAU * (freq * 1.5) / 22050.0
        var env: float = sin(PI * clampf(k, 0.0, 1.0))
        arr[i] = (sin(p1) * 0.55 + sin(p2) * 0.35) * env
    return _make_wav(arr)

func _gen_overdrive() -> AudioStreamWAV:
    var dur: float = 0.95
    var n: int = int(22050.0 * dur)
    var arr := PackedFloat32Array()
    arr.resize(n)
    var phase := 0.0
    for i in range(n):
        var t: float = float(i) / 22050.0
        var k: float = t / dur
        var freq: float = lerpf(700.0, 55.0, k) + sin(t * 60.0) * 25.0
        phase += TAU * freq / 22050.0
        var env: float = exp(-k * 2.2) * minf(1.0, t * 30.0)
        var noise: float = randf_range(-1.0, 1.0) * 0.3 * exp(-k * 5.0)
        arr[i] = (sin(phase) * 0.75 + noise) * env
    return _make_wav(arr)

func _gen_boss() -> AudioStreamWAV:
    var dur: float = 0.8
    var n: int = int(22050.0 * dur)
    var arr := PackedFloat32Array()
    arr.resize(n)
    var phase := 0.0
    for i in range(n):
        var t: float = float(i) / 22050.0
        var k: float = t / dur
        var freq: float = lerpf(95.0, 55.0, k) + sin(t * 25.0) * 8.0
        phase += TAU * freq / 22050.0
        var env: float = sin(PI * clampf(k, 0.0, 1.0))
        var saw: float = fmod(phase, TAU) / PI - 1.0
        arr[i] = (saw * 0.6 + sin(phase) * 0.4) * env
    return _make_wav(arr)

# BGM industrial 120 BPM: 4 beats = 2.0s exactos (16 corcheas/semicorcheas)
func _gen_bgm_base() -> AudioStreamWAV:
    var rate: int = 22050
    var dur: float = 2.0
    var n: int = int(float(rate) * dur)
    var arr := PackedFloat32Array()
    arr.resize(n)
    var step_len: float = dur / 16.0
    var bass_notes: Array[float] = [55.0, 55.0, 65.41, 55.0, 49.0, 49.0, 58.27, 49.0]
    for i in range(n):
        var t: float = float(i) / float(rate)
        var step: int = int(t / step_len) % 16
        var t_in_step: float = fmod(t, step_len)
        var v: float = 0.0

        # Kick en negras (steps 0, 4, 8, 12)
        if step % 4 == 0:
            var tk: float = t_in_step
            var envk: float = exp(-tk * 18.0)
            var fk: float = lerpf(140.0, 42.0, minf(1.0, tk * 26.0))
            v += sin(TAU * fk * tk) * 0.55 * envk

        # Hi-hat metalico en semicorcheas impares
        if step % 2 == 1:
            var th: float = t_in_step
            var envh: float = exp(-th * 65.0)
            var nz: float = randf_range(-1.0, 1.0)
            v += nz * 0.14 * envh

        # Sub-bajo / pulso industrial
        if step % 2 == 0 or step == 3 or step == 7 or step == 11 or step == 15:
            var note_idx: int = (step / 2) % bass_notes.size()
            var bf: float = bass_notes[note_idx]
            var tb: float = t_in_step
            var envb: float = exp(-tb * 7.5) * 0.8
            var saw: float = fmod(TAU * bf * t, TAU) / PI - 1.0
            v += (sin(TAU * bf * t) * 0.35 + saw * 0.12) * envb

        # Ruido de maquinaria de fondo (muy leve)
        v += sin(TAU * 30.0 * t) * 0.04

        arr[i] = v * 0.75
    return _make_wav(arr, rate, true)

func _gen_bgm_over() -> AudioStreamWAV:
    var rate: int = 22050
    var dur: float = 2.0
    var n: int = int(float(rate) * dur)
    var arr := PackedFloat32Array()
    arr.resize(n)
    var step_len: float = dur / 16.0
    var arp_notes: Array[float] = [220.0, 261.63, 329.63, 440.0, 329.63, 293.66, 349.23, 440.0]
    for i in range(n):
        var t: float = float(i) / float(rate)
        var step: int = int(t / step_len) % 16
        var t_in_step: float = fmod(t, step_len)
        var v: float = 0.0
        if step % 2 == 0:
            var af: float = arp_notes[(step / 2) % arp_notes.size()]
            var enva: float = exp(-t_in_step * 14.0)
            var sq: float = 1.0 if sin(TAU * af * t) >= 0.0 else -1.0
            v += (sq * 0.12 + sin(TAU * af * t) * 0.18) * enva
        arr[i] = v * 0.8
    return _make_wav(arr, rate, true)

func start_bgm() -> void:
    if bgm_started:
        return
    if not streams.has("bgm_base"):
        return
    bgm_started = true

    bgm_player = AudioStreamPlayer.new()
    bgm_player.bus = "Master"
    bgm_player.volume_db = -15.0
    bgm_player.stream = streams["bgm_base"]
    add_child(bgm_player)
    bgm_player.play()

    bgm_layer = AudioStreamPlayer.new()
    bgm_layer.bus = "Master"
    bgm_layer.volume_db = -50.0
    bgm_layer.stream = streams["bgm_over"]
    add_child(bgm_layer)
    bgm_layer.play()

func set_bgm_intensity(ratio: float, berserk: bool) -> void:
    if not bgm_started or bgm_player == null or not is_instance_valid(bgm_player):
        return
    var r: float = clampf(ratio, 0.0, 1.0)
    bgm_player.pitch_scale = lerpf(0.96, 1.05, r)
    bgm_player.volume_db = lerpf(-16.0, -10.0, r)
    if bgm_layer != null and is_instance_valid(bgm_layer):
        if berserk:
            bgm_layer.volume_db = -7.0
        elif r > 0.5:
            bgm_layer.volume_db = lerpf(-32.0, -12.0, (r - 0.5) * 2.0)
        else:
            bgm_layer.volume_db = -50.0

func play(sfx_name: String, pitch: float = 1.0) -> void:
    if not streams.has(sfx_name):
        return
    if players.is_empty():
        return
    var p: AudioStreamPlayer = players[next_idx]
    next_idx = (next_idx + 1) % players.size()
    p.stream = streams[sfx_name]
    p.pitch_scale = pitch
    p.play()

func play_pulse(freq: int) -> void:
    var key: String = "pulse_%d" % clampi(freq, 0, 2)
    play(key, 1.0)