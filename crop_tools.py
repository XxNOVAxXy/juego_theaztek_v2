import os
from PIL import Image

image_dir = "assets/images"
button_files = [
    "boton_verde.png",
    "boton-azul.png",
    "boton_morado.png",
    "boton-rojo.png"
]

# Calculate the union bounding box
left = 189
upper = 91
right = 558
lower = 218
union_box = (left, upper, right, lower)

for filename in button_files:
    filepath = os.path.join(image_dir, filename)
    try:
        img = Image.open(filepath).convert('RGBA')
        cropped_img = img.crop(union_box)
        cropped_img.save(filepath)
        print(f"Successfully cropped {filename} to {union_box}")
    except Exception as e:
        print(f"Error processing {filename}: {e}")
