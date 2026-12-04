-- UniCashier — 05_login.sql: kata sandi akun demo untuk database LAMA (hash bcrypt). Database baru: sudah ada di 03_demo_data.sql.
-- Hanya mengganti penanda lama '!demo-tanpa-login'; kata sandi yang sudah Anda ubah tidak ditimpa.
USE unicashier;
UPDATE pengguna SET kata_sandi='$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C' WHERE email='owner@unicashier.test' AND kata_sandi='!demo-tanpa-login';
UPDATE pengguna SET kata_sandi='$2y$10$KsKK2qUz.2q5QulN7sciyeiL.whxuiaw7mqRiNlOU2UXuBYEP3pWK' WHERE email='admin@unicashier.test' AND kata_sandi='!demo-tanpa-login';
UPDATE pengguna SET kata_sandi='$2y$10$Ig5T6t6G9N1dk1kxEF3VaO9ggoKXx.z6nZcjaI/tM.Fc4hKR4cEiq' WHERE email='dina@unicashier.test' AND kata_sandi='!demo-tanpa-login';
UPDATE pengguna SET kata_sandi='$2y$10$Y5iK1YvrTEPCPCBkfzTTh.et/I.UoE0gQCnCkoJy01uEivTLofoce' WHERE email='raka@unicashier.test' AND kata_sandi='!demo-tanpa-login';
