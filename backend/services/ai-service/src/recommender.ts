import express from 'express';
const app = express();
app.use(express.json());

app.post('/recommend', (req, res) => {
  // من هنا تكتب خوارزمية الترشيحات الذكية
  res.json({ recommended: [/* ...property ids */] });
});

app.listen(4003, () => console.log('AI Service running on 4003'));
