def get_theme(user_type="client"):
    """إرجاع إعدادات الثيم حسب نوع المستخدم"""
    if user_type == "admin":
        return {
            "color": "#004e92",
            "background": "#fff",
            "accent": "#00c6fb",
            "font": "Tajawal, Arial, sans-serif",
            "rtl": True
        }
    else:
        return {
            "color": "#000428",
            "background": "#f9f9f9",
            "accent": "#01b3d1",
            "font": "Cairo, Arial, sans-serif",
            "rtl": True
        }
