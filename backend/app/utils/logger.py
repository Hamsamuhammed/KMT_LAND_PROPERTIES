import logging

logging.basicConfig(
    filename="./backups/activity.log",
    format="%(asctime)s %(levelname)s %(message)s",
    level=logging.INFO
)

def log_event(event, level="info"):
    if level == "error":
        logging.error(event)
    else:
        logging.info(event)
