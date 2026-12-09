class_name GameTextures
extends RefCounted

## Texturas procedurais do Cyber Dash (geradas em código, sem arquivos):
## asfalto da pista, fachada com janelas acesas, caixa de obstáculo
## e faixa de perigo. Mantém o jogo autocontido.

static var _asphalt: ImageTexture = null
static var _windows: ImageTexture = null
static var _crate: ImageTexture = null
static var _hazard: ImageTexture = null

static func asphalt() -> ImageTexture:
	if _asphalt != null:
		return _asphalt
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.045, 0.065, 0.13))
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	for i in 5000:
		var x := rng.randi_range(0, 255)
		var y := rng.randi_range(0, 255)
		var v := rng.randf_range(0.02, 0.11)
		img.set_pixel(x, y, Color(v, v * 1.25, v * 1.9))
	# Linhas de desgaste horizontais, bem sutis.
	for y in range(0, 256, 32):
		for x in range(256):
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c.r * 0.8, c.g * 0.8, c.b * 0.8))
	_asphalt = ImageTexture.create_from_image(img)
	return _asphalt

static func windows() -> ImageTexture:
	if _windows != null:
		return _windows
	var img := Image.create(128, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.07, 0.09, 0.18))
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	# Grade de janelas 8 x 16; ~40% acesas (ciano ou âmbar).
	for row in range(16):
		for col in range(8):
			var x0 := 6 + col * 15
			var y0 := 6 + row * 15
			var roll := rng.randf()
			var c := Color(0.03, 0.04, 0.08)
			if roll < 0.28:
				c = Color(0.20, 0.90, 1.0)
			elif roll < 0.42:
				c = Color(1.0, 0.80, 0.40)
			for y in range(y0, y0 + 10):
				for x in range(x0, x0 + 10):
					img.set_pixel(x, y, c)
	_windows = ImageTexture.create_from_image(img)
	return _windows

static func crate() -> ImageTexture:
	if _crate != null:
		return _crate
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.55, 0.12, 0.28))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	# Tábuas horizontais + rebites.
	for y in range(0, 128, 16):
		for x in range(128):
			img.set_pixel(x, y, Color(0.35, 0.07, 0.18))
	for i in 800:
		var x := rng.randi_range(0, 127)
		var y := rng.randi_range(0, 127)
		var v := rng.randf_range(0.4, 0.7)
		img.set_pixel(x, y, Color(v, v * 0.25, v * 0.45))
	# Borda neon.
	var edge := Color(1.0, 0.25, 0.55)
	for x in range(128):
		for y in [0, 1, 126, 127]:
			img.set_pixel(x, y, edge)
	for y in range(128):
		for x in [0, 1, 126, 127]:
			img.set_pixel(x, y, edge)
	_crate = ImageTexture.create_from_image(img)
	return _crate

static func hazard() -> ImageTexture:
	if _hazard != null:
		return _hazard
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var band := ((x + y) / 16) % 2
			if band == 0:
				img.set_pixel(x, y, Color(0.95, 0.75, 0.10))
			else:
				img.set_pixel(x, y, Color(0.08, 0.08, 0.10))
	_hazard = ImageTexture.create_from_image(img)
	return _hazard
