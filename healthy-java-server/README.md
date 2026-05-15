# Healthy Java Server

Spring Boot 3 backend for HarmonyOS northbound frontend.

## Tech stack

- Java 17
- Spring Boot 3.2.x
- MyBatis Plus
- MySQL 8+

## Run

1. Create database and tables:
   - Execute `src/main/resources/init.sql`, or use `src/main/resources/schema.sql` + `data.sql`.
2. Update DB config in `src/main/resources/application.yml`.
3. Start:

```bash
mvn spring-boot:run
```

Service default URL: `http://127.0.0.1:8080`

## Prerequisites check

Spring Boot 3 requires Java 17+.

```bash
java -version
mvn -v
```

Both commands should show Java 17 or above.

## API base

`/api`

- `GET /health`
- `GET/POST/DELETE /users`
- `GET/POST/DELETE /healthy-news`
- `GET/POST/DELETE /healthy`
- `GET/POST/DELETE /sports`

## Quick verify

After startup:

```bash
curl http://127.0.0.1:8080/api/health
curl http://127.0.0.1:8080/api/users
curl http://127.0.0.1:8080/api/healthy-news
curl http://127.0.0.1:8080/api/healthy
curl http://127.0.0.1:8080/api/sports
```

## Frontend integration

Set HarmonyOS frontend `BASE_URL` to:

`http://<PC_LAN_IP>:8080/api`
