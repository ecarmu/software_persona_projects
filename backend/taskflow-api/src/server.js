import { createApp } from './app.js';

const PORT = Number.parseInt(process.env.PORT || '3000', 10);
const app = createApp();

app.listen(PORT, () => {
  console.log(`TaskFlow API sunucusu http://localhost:${PORT} adresinde çalışıyor.`);
});
