from fpdf import FPDF

def generate_property_report(property_data, filename="property_report.pdf"):
    pdf = FPDF()
    pdf.add_page()
    pdf.set_font("Arial", size=12)
    pdf.cell(200, 10, txt="KMT Land Properties – تقرير عقار", ln=1, align="C")
    pdf.cell(200, 10, txt=f"عنوان: {property_data.get('address', '')}", ln=2)
    pdf.cell(200, 10, txt=f"سعر: {property_data.get('price', '')} جنيه", ln=3)
    pdf.cell(200, 10, txt=f"مميزات: {property_data.get('features', '')}", ln=4)
    pdf.output(filename)
    return filename
