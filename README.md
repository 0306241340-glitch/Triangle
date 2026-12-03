# do_vui_ai_thuong

Ứng dụng ôn luyện trắc nghiệm Flutter, sử dụng FastAPI và PostgreSQL làm nguồn dữ liệu.

## Chạy ứng dụng

```powershell
cd fastapi
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

Sau đó chạy Flutter:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

FastAPI trong `fastapi/` là backend duy nhất. PostgreSQL lưu tài khoản, câu hỏi,
điểm, vật phẩm và PvP; Firebase Auth xác thực người dùng; Firestore chỉ phát
trạng thái PvP realtime.

Xem [fastapi/README.md](./fastapi/README.md) để cấu hình cơ sở dữ liệu, Firebase
và triển khai.
