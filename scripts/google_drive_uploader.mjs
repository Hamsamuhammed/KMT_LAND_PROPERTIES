import 'dotenv/config';
import { google } from "googleapis";
import fs from "fs";

const CLIENT_ID = process.env.GOOGLE_DRIVE_CLIENT_ID;
const CLIENT_SECRET = process.env.GOOGLE_DRIVE_CLIENT_SECRET;
const REFRESH_TOKEN = process.env.GOOGLE_DRIVE_REFRESH_TOKEN;
const redirect_uri = "https://developers.google.com/oauthplayground";

const oauth2Client = new google.auth.OAuth2(
  CLIENT_ID,
  CLIENT_SECRET,
  redirect_uri
);
oauth2Client.setCredentials({ refresh_token: REFRESH_TOKEN });

const drive = google.drive({ version: "v3", auth: oauth2Client });

async function uploadFile(filePath, folderId = null) {
  const fileMetadata = { name: filePath.split("/").pop() };
  if (folderId) fileMetadata.parents = [folderId];
  const media = { body: fs.createReadStream(filePath) };
  const file = await drive.files.create({
    resource: fileMetadata,
    media: media,
    fields: "id",
  });
  console.log("File uploaded:", file.data.id);
  return file.data.id;
}

if (process.argv[2] === "upload") {
  const filePath = process.argv[3];
  const folderId = process.argv[4] || null;
  uploadFile(filePath, folderId);
}
