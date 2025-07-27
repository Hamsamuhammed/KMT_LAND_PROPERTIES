from fpdf import FPDF

def generate_property_pdf(property_data, file_path="backend/exports/property_report.pdf"):
    pdf = FPDF()
    pdf.add_page()
    pdf.set_font("Arial", size=12)
    pdf.cell(200, 10, txt=f"تقرير عقار: {property_data['name']}", ln=True)
    for key, val in property_data.items():
        pdf.cell(200, 8, txt=f"{key}: {val}", ln=True)
    pdf.output(file_path)
    return file_path
