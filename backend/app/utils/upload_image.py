from PIL import Image
import io, os
from datetime import datetime

def save_and_optimize_image(file, save_dir="static/images/"):
    dt = datetime.now().strftime("%Y%m%d_%H%M%S")
    img = Image.open(file.file)
    img = img.convert("RGB")
    filename = f"KMT_{dt}.jpg"
    filepath = os.path.join(save_dir, filename)
    img.save(filepath, optimize=True, quality=80)
    # إضافة علامة مائية للملكية
    # (يمكنك إضافة علامة نصية بالبايثون)
    return filepath
