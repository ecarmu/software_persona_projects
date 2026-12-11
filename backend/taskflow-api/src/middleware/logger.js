import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const DEFAULT_LOG_FILE = path.resolve(__dirname, '../../logs/api.log');

/**
 * Tum API isteklerini method, endpoint, durum kodu ve zaman damgasi ile
 * konsola ve log dosyasina kaydeden temel Logger middleware'i.
 */
export function createLoggerMiddleware(options = {}) {
  const logFilePath = options.logFilePath || DEFAULT_LOG_FILE;
  const silentConsole = Boolean(options.silentConsole);

  fs.mkdirSync(path.dirname(logFilePath), { recursive: true });

  return function requestLogger(req, res, next) {
    const startTime = Date.now();
    const timestamp = new Date().toISOString();

    res.on('finish', () => {
      const durationMs = Date.now() - startTime;
      const line = `[${timestamp}] ${req.method} ${req.originalUrl} -> ${res.statusCode} (${durationMs}ms)`;

      if (!silentConsole) {
        console.log(line);
      }

      fs.appendFile(logFilePath, `${line}\n`, (err) => {
        if (err && !silentConsole) {
          console.error('Log dosyasına yazılamadı:', err.message);
        }
      });
    });

    next();
  };
}
