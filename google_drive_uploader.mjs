import 'dotenv/config';
import { google } from "googleapis";
import fs from "fs";
import path from "path";

// Configuration constants
const MAX_FILE_SIZE = 100 * 1024 * 1024; // 100MB limit
const MAX_RETRIES = 3;
const RETRY_DELAY = 2000; // 2 seconds

// Validate required environment variables
const CLIENT_ID = process.env.GOOGLE_DRIVE_CLIENT_ID;
const CLIENT_SECRET = process.env.GOOGLE_DRIVE_CLIENT_SECRET;
const REFRESH_TOKEN = process.env.GOOGLE_DRIVE_REFRESH_TOKEN;

if (!CLIENT_ID || !CLIENT_SECRET || !REFRESH_TOKEN) {
    console.error("❌ Missing required environment variables:");
    if (!CLIENT_ID) console.error("  - GOOGLE_DRIVE_CLIENT_ID");
    if (!CLIENT_SECRET) console.error("  - GOOGLE_DRIVE_CLIENT_SECRET");
    if (!REFRESH_TOKEN) console.error("  - GOOGLE_DRIVE_REFRESH_TOKEN");
    process.exit(1);
}

const redirect_uri = "https://developers.google.com/oauthplayground";

const oauth2Client = new google.auth.OAuth2(
    CLIENT_ID,
    CLIENT_SECRET,
    redirect_uri
);

oauth2Client.setCredentials({ refresh_token: REFRESH_TOKEN });

const drive = google.drive({ version: "v3", auth: oauth2Client });

/**
 * Validate file before upload
 * @param {string} filePath - Path to the file
 * @returns {Object} Validation result
 */
function validateFile(filePath) {
    try {
        // Check if file exists
        if (!fs.existsSync(filePath)) {
            return { valid: false, error: `File not found: ${filePath}` };
        }

        // Check if it's a file (not directory)
        const stats = fs.statSync(filePath);
        if (!stats.isFile()) {
            return { valid: false, error: `Path is not a file: ${filePath}` };
        }

        // Check file size
        if (stats.size > MAX_FILE_SIZE) {
            const sizeMB = (stats.size / (1024 * 1024)).toFixed(2);
            return { 
                valid: false, 
                error: `File too large: ${sizeMB}MB (max: ${MAX_FILE_SIZE / (1024 * 1024)}MB)` 
            };
        }

        // Check if file is readable
        try {
            fs.accessSync(filePath, fs.constants.R_OK);
        } catch (accessError) {
            return { valid: false, error: `File not readable: ${filePath}` };
        }

        return { valid: true, size: stats.size };
    } catch (error) {
        return { valid: false, error: `File validation error: ${error.message}` };
    }
}

/**
 * Sleep for specified milliseconds
 * @param {number} ms - Milliseconds to sleep
 */
function sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
}

/**
 * Upload file to Google Drive with retry mechanism
 * @param {string} filePath - Path to the file
 * @param {string} folderId - Optional folder ID
 * @returns {Promise<Object>} Upload result
 */
async function uploadFile(filePath, folderId = null) {
    // Validate file first
    const validation = validateFile(filePath);
    if (!validation.valid) {
        throw new Error(validation.error);
    }

    let lastError;
    
    for (let attempt = 1; attempt <= MAX_RETRIES; attempt++) {
        try {
            console.log(`📤 Upload attempt ${attempt}/${MAX_RETRIES} for: ${path.basename(filePath)}`);
            
            const fileMetadata = { 
                name: path.basename(filePath),
                description: `Uploaded via script on ${new Date().toISOString()}`
            };
            
            if (folderId) {
                fileMetadata.parents = [folderId];
            }

            const media = { 
                body: fs.createReadStream(filePath),
                mimeType: getMimeType(filePath)
            };

            const file = await drive.files.create({
                resource: fileMetadata,
                media: media,
                fields: "id,name,size,webViewLink",
                supportsAllDrives: true
            });

            const fileSize = (validation.size / (1024 * 1024)).toFixed(2);
            console.log(`✅ File uploaded successfully!`);
            console.log(`   📁 Name: ${file.data.name}`);
            console.log(`   🆔 ID: ${file.data.id}`);
            console.log(`   📏 Size: ${fileSize}MB`);
            console.log(`   🔗 View: ${file.data.webViewLink}`);

            return {
                success: true,
                fileId: file.data.id,
                fileName: file.data.name,
                fileSize: validation.size,
                webViewLink: file.data.webViewLink
            };

        } catch (error) {
            lastError = error;
            console.error(`❌ Upload attempt ${attempt} failed: ${error.message}`);
            
            if (attempt < MAX_RETRIES) {
                console.log(`⏳ Retrying in ${RETRY_DELAY / 1000} seconds...`);
                await sleep(RETRY_DELAY);
            }
        }
    }

    // All retries failed
    throw new Error(`Upload failed after ${MAX_RETRIES} attempts. Last error: ${lastError.message}`);
}

/**
 * Get MIME type based on file extension
 * @param {string} filePath - Path to the file
 * @returns {string} MIME type
 */
function getMimeType(filePath) {
    const ext = path.extname(filePath).toLowerCase();
    const mimeTypes = {
        '.pdf': 'application/pdf',
        '.doc': 'application/msword',
        '.docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        '.xls': 'application/vnd.ms-excel',
        '.xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        '.ppt': 'application/vnd.ms-powerpoint',
        '.pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
        '.txt': 'text/plain',
        '.jpg': 'image/jpeg',
        '.jpeg': 'image/jpeg',
        '.png': 'image/png',
        '.gif': 'image/gif',
        '.mp4': 'video/mp4',
        '.avi': 'video/x-msvideo',
        '.zip': 'application/zip',
        '.rar': 'application/x-rar-compressed',
        '.db': 'application/x-sqlite3',
        '.sqlite': 'application/x-sqlite3'
    };
    
    return mimeTypes[ext] || 'application/octet-stream';
}

/**
 * Main function to handle command line arguments
 */
async function main() {
    try {
        const command = process.argv[2];
        
        if (command === "upload") {
            const filePath = process.argv[3];
            const folderId = process.argv[4] || null;
            
            if (!filePath) {
                console.error("❌ Please provide a file path: node google_drive_uploader.mjs upload <file_path> [folder_id]");
                process.exit(1);
            }
            
            const result = await uploadFile(filePath, folderId);
            console.log("🎉 Upload completed successfully!");
            return result;
            
        } else if (command === "validate") {
            const filePath = process.argv[3];
            if (!filePath) {
                console.error("❌ Please provide a file path: node google_drive_uploader.mjs validate <file_path>");
                process.exit(1);
            }
            
            const validation = validateFile(filePath);
            if (validation.valid) {
                const sizeMB = (validation.size / (1024 * 1024)).toFixed(2);
                console.log(`✅ File is valid: ${filePath} (${sizeMB}MB)`);
            } else {
                console.error(`❌ File validation failed: ${validation.error}`);
                process.exit(1);
            }
            
        } else {
            console.log("📚 Google Drive Uploader Usage:");
            console.log("  node google_drive_uploader.mjs upload <file_path> [folder_id]");
            console.log("  node google_drive_uploader.mjs validate <file_path>");
            console.log("");
            console.log("Examples:");
            console.log("  node google_drive_uploader.mjs upload backup.db");
            console.log("  node google_drive_uploader.mjs upload data.zip 1ABC123DEF456");
            console.log("  node google_drive_uploader.mjs validate important.pdf");
        }
        
    } catch (error) {
        console.error(`💥 Fatal error: ${error.message}`);
        process.exit(1);
    }
}

// Run main function if this file is executed directly
if (process.argv[1] === new URL(import.meta.url).pathname) {
    main().catch(error => {
        console.error(`💥 Unhandled error: ${error.message}`);
        process.exit(1);
    });
}

export { uploadFile, validateFile, getMimeType };
