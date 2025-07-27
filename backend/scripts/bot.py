# bot.py (مثال)
import subprocess
from telegram import Update
from telegram.ext import Application, CommandHandler, ContextTypes

async def run_maintenance(update: Update, context: ContextTypes.DEFAULT_TYPE):
    process = subprocess.Popen(["bash", "backend/scripts/super_maintenance.sh"], stdout=subprocess.PIPE)
    out, _ = process.communicate()
    await update.message.reply_text("نتيجة الصيانة:\n" + out.decode())

application = Application.builder().token("TOKEN").build()
application.add_handler(CommandHandler("maintain", run_maintenance))
application.run_polling()
