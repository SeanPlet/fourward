class_name SceneryTextures
extends RefCounted
## The generated detail textures of the corridor scenery (09: "texture atlases, trim sheets ...
## emissive textures for distant windows"). They are drawn here, at build time, from fixed
## patterns and no random source, so every run gets the same pixels; no file is written
## (docs/ASSET_LICENSES.md). Each texture is small and has mipmaps; its colour is white where
## the instance colour of a MultiMesh shows through. TEMPORARY prototype content.

const FACADE_SIZE: int = 64
const BANNER_SIZE: Vector2i = Vector2i(64, 32)
const CROWD_CARD_SIZE: Vector2i = Vector2i(128, 32)
## One facade tile holds two window columns and two storeys; the material repeats it every
## `FACADE_TILE_M` metres across and `FACADE_STOREY_M` * 2 metres up.
const FACADE_TILE_M: float = 7.0
const FACADE_STOREY_M: float = 3.5
const WALL: Color = Color(1.0, 1.0, 1.0)
const GLASS: Color = Color(0.2, 0.24, 0.36)
const LIT: Color = Color(1.0, 0.86, 0.58)
const FRAME: Color = Color(0.82, 0.8, 0.84)
## Which of the four windows of a tile are lit, by column and storey.
const LIT_WINDOWS: Array[Vector2i] = [Vector2i(1, 0)]
const CROWD_SHIRTS: PackedColorArray = [
	Color(0.94, 0.27, 0.27), Color(0.66, 0.33, 0.97), Color(0.98, 0.8, 0.08),
	Color(0.22, 0.74, 0.97), Color(0.95, 0.95, 0.95), Color(0.98, 0.45, 0.7),
]
const SKIN: Color = Color(0.86, 0.68, 0.55)

var _cache: Dictionary[String, Texture2D] = {}


## The window grid of a facade: wall in white (the instance colour shows), glass, and lit panes.
func facade_albedo() -> Texture2D:
	return _cached("facade_albedo", _draw_facade(false))


## The same grid with only the lit panes, for the emission of the facade.
func facade_emission() -> Texture2D:
	return _cached("facade_emission", _draw_facade(true))


## Diagonal stripes and a band on white, for banners and flags; the instance colour tints it.
func banner() -> Texture2D:
	if _cache.has("banner"):
		return _cache["banner"]
	var image: Image = Image.create_empty(BANNER_SIZE.x, BANNER_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(WALL)
	var shade: Color = Color(0.62, 0.62, 0.66)
	for y: int in BANNER_SIZE.y:
		for x: int in BANNER_SIZE.x:
			if posmod(x + y, 16) < 5:
				image.set_pixel(x, y, shade)
	image.fill_rect(Rect2i(0, 12, BANNER_SIZE.x, 8), Color(0.98, 0.98, 0.98))
	image.fill_rect(Rect2i(26, 9, 12, 14), Color(0.16, 0.12, 0.22))
	return _cached("banner", image)


## A card of a distant crowd: three rows of small figures, each with a shirt colour and a head,
## on a transparent ground (alpha-tested).
func crowd_card() -> Texture2D:
	if _cache.has("crowd_card"):
		return _cache["crowd_card"]
	var image: Image = Image.create_empty(
			CROWD_CARD_SIZE.x, CROWD_CARD_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	for row: int in 3:
		var base_y: int = CROWD_CARD_SIZE.y - 1 - row * 10
		for column: int in 21:
			var x: int = column * 6 + (row % 2) * 3
			if x + 4 > CROWD_CARD_SIZE.x:
				continue
			var shirt: Color = CROWD_SHIRTS[posmod(column * 5 + row * 3, CROWD_SHIRTS.size())]
			image.fill_rect(Rect2i(x, base_y - 6, 4, 6), shirt)
			image.fill_rect(Rect2i(x + 1, base_y - 9, 2, 3), SKIN)
	return _cached("crowd_card", image)


## Bytes of the generated images at full size (without mipmaps), for the record.
func generated_bytes() -> int:
	var total: int = 0
	for key: String in _cache:
		var texture: Texture2D = _cache[key]
		total += texture.get_width() * texture.get_height() * 4
	return total


func generated_names() -> PackedStringArray:
	return PackedStringArray(_cache.keys())


func _draw_facade(emission_only: bool) -> Image:
	var size: int = FACADE_SIZE
	var image: Image = Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color.BLACK if emission_only else WALL)
	@warning_ignore("integer_division")
	var cell: int = size / 2
	for storey: int in 2:
		for column: int in 2:
			var lit: bool = LIT_WINDOWS.has(Vector2i(column, storey))
			var pane: Rect2i = Rect2i(column * cell + 6, storey * cell + 7, cell - 12, cell - 12)
			if emission_only:
				if lit:
					image.fill_rect(pane, LIT)
				continue
			image.fill_rect(pane.grow(2), FRAME)
			image.fill_rect(pane, LIT if lit else GLASS)
			# A mullion down the middle of the pane.
			@warning_ignore("integer_division")
			var middle: int = pane.position.x + pane.size.x / 2
			image.fill_rect(Rect2i(middle - 1, pane.position.y, 2, pane.size.y), FRAME)
	return image


func _cached(key: String, image: Image) -> Texture2D:
	if not _cache.has(key):
		image.generate_mipmaps()
		_cache[key] = ImageTexture.create_from_image(image)
	return _cache[key]
