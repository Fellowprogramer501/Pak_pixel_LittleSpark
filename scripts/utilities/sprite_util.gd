class_name SpriteUtil
extends RefCounted
## Texture loading helper. Sprites themselves are nodes in the scenes now; this is only used
## when a script swaps a texture at runtime (lamp on/off, bed empty, gate open, ...).


static func tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	push_warning("Missing art: " + path)
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 0, 1, 1))
	return ImageTexture.create_from_image(img)
