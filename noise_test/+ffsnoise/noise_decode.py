import os
from PIL import Image, ImageOps
try:
    import pillow_avif
except ImportError:
    pass
with Image.open(os.environ['NOISE_SOURCE']) as im:
    ImageOps.exif_transpose(im).convert('RGBA').save(os.environ['NOISE_OUT'])
