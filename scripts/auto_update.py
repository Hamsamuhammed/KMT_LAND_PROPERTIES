import os

def auto_update():
    os.system("git pull && pip install -r requirements.txt")
    return "تم التحديث تلقائيًا"

if __name__ == "__main__":
    print(auto_update())
