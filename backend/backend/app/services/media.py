import os

def save_media(file, target_folder="backend/app/static/media/"):
    os.makedirs(target_folder, exist_ok=True)
    file_path = os.path.join(target_folder, file.filename)
    with open(file_path, "wb") as f:
        f.write(file.file.read())
    return file_path

def list_media(target_folder="backend/app/static/media/"):
    return os.listdir(target_folder)
