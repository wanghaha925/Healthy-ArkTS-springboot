# Local MySQL setup

1. Create DB and tables with `mysql-server/sql/init.sql`.
2. Copy `.env.example` to `.env` and update connection credentials.
3. Run:
   - `cd mysql-server`
   - `npm install`
   - `npm start`
4. Keep API listening on `http://127.0.0.1:3000`.

If you run on a real device (not emulator/previewer), set `BASE_URL` in `entry/src/main/ets/common/utils/ApiConfig.ets` to your PC LAN IP, e.g. `http://192.168.1.10:3000/api`.

Implemented API groups:

- `GET/POST/DELETE /api/users`
- `GET/POST/DELETE /api/healthy-news`
- `GET/POST/DELETE /api/healthy`
- `GET/POST/DELETE /api/sports`
