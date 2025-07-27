import 'dotenv/config';
import { GoogleSpreadsheet } from 'google-spreadsheet';

const doc = new GoogleSpreadsheet(process.env.GOOGLE_SHEET_ID);

async function appendRow(data) {
  await doc.useApiKey(process.env.GOOGLE_API_KEY); // أو useServiceAccountAuth
  await doc.loadInfo();
  await doc.sheetsByIndex[0].addRow(data);
  console.log("✅ تمت الإضافة لجوجل شيت:", data);
}

const name = process.argv[2] || "عميل جديد";
const phone = process.argv[3] || "0100xxxxxxx";
appendRow({ name, phone });
