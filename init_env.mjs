import fs from 'fs';
import readline from 'readline';

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
});

const envFile = '.env';

function setEnv(key, value) {
  let envData = '';
  if (fs.existsSync(envFile)) {
    envData = fs.readFileSync(envFile, 'utf-8');
    const regex = new RegExp(`^${key}=.*$`, 'm');
    if (envData.match(regex)) {
      envData = envData.replace(regex, `${key}=${value}`);
    } else {
      envData += `\n${key}=${value}`;
    }
  } else {
    envData = `${key}=${value}`;
  }
  fs.writeFileSync(envFile, envData.trim() + '\n');
  console.log(`✅ تم حفظ المتغير: ${key} = ${value}`);
}

rl.question('اكتب اسم المتغير (مثال: OPENAI_API_KEY): ', (key) => {
  rl.question('اكتب القيمة: ', (value) => {
    setEnv(key, value);
    rl.close();
  });
});
