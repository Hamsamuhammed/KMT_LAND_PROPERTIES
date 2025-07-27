def broadcast_to_all_socials(message, creds):
    post_to_facebook(creds['fb_page'], message, creds['fb_token'])
    send_telegram_message(creds['tg_token'], creds['tg_chat'], message)
    # Add more as needed!
    return True
