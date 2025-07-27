import { create } from '@open-wa/wa-automate';

create().then(client => {
  client.onMessage(async message => {
    if (message.body === 'ping') {
      await client.sendText(message.from, 'pong');
    }
    // ضيف أكواد الاستعلام عن العقارات أو العملاء
  });
});
