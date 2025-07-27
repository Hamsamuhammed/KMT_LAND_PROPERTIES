import os, time

def watch_and_repair():
    while True:
        with open("logs/security.log") as log:
            lines = log.readlines()
            if lines and ("BLOCK" in lines[-1] or "ERROR" in lines[-1]):
                os.system("systemctl restart KMT_LAND_PROPERTIES_realestate")  # عدل حسب سيرفر التشغيل لديك
        time.sleep(30)

if __name__ == "__main__":
    watch_and_repair()
