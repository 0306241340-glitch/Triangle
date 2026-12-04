# FastAPI backend

Backend duy nhất cho dữ liệu ứng dụng. PostgreSQL/SQLAlchemy lưu hồ sơ,
chủ đề, bộ câu hỏi, lịch sử thi, bạn bè, vật phẩm, báo cáo và PvP.
Firebase Auth xác thực người dùng. Firestore chỉ phát trạng thái PvP realtime.

## Chạy local

```powershell
cd fastapi
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Tạo `fastapi/.env` từ `.env.example` nếu cần kết nối PostgreSQL:

```text
DATABASE_URL=postgresql+psycopg://user:password@host:5432/database
FIREBASE_SERVICE_ACCOUNT={"type":"service_account",...}
```

Nếu không đặt `DATABASE_URL`, ứng dụng dùng SQLite `fastapi/quiz.db`.
Không commit `.env`, khóa Firebase hoặc cơ sở dữ liệu local.

## Dữ liệu mẫu

```powershell
python -m app.seed seed-data-3-chu-de.json
python test_smoke.py
python test_fk.py
```

Chạy seed nhiều lần không tạo dữ liệu trùng.

## API

Swagger UI có tại `http://localhost:8000/docs`.

Các nhóm chính:

- `/me`, `/topics`, `/quiz-sets`, `/quiz/*`
- `/friends/*`, `/favorites`, `/store/*`
- `/pvp/*`, `/leaderboard`
- `/admin/*`
