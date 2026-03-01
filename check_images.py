import sys
from PIL import Image
files = [
    'assets/images/boton_verde.png', 
    'assets/images/boton-azul.png', 
    'assets/images/boton_morado.png', 
    'assets/images/boton-rojo.png'
]
with open('img_out.txt', 'w', encoding='utf-8') as f:
    for file in files:
        img = Image.open(file).convert('RGBA')
        f.write(f"{file}: size={img.size}, bbox={img.getbbox()}\n")
