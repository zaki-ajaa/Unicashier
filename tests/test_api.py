import json, urllib.request, urllib.error, threading, subprocess, sys, time
B = "http://127.0.0.1:8080/api/"
ok = fail = 0
import http.cookiejar
CRED = {"Admin": ("admin@unicashier.test", "kasir123"), "Owner": ("owner@unicashier.test", "owner123")}
_ops = {}
def _opener(role):
    """Satu sesi login (cookie) per peran; login pertama dilakukan otomatis lewat auth.php."""
    role = role or "Admin"
    if role not in _ops:
        o = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
        rq = urllib.request.Request(B + "auth.php", data=json.dumps({"action": "login", "email": CRED[role][0], "password": CRED[role][1]}).encode(), headers={"Content-Type": "application/json"}, method="POST")
        o.open(rq).read(); _ops[role] = o
    return _ops[role]
def call(path, body=None, role=None, method=None, anon=False):
    h = {"Content-Type": "application/json"}
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(B + path, data=data, headers=h, method=method or ("POST" if body is not None else "GET"))
    op = urllib.request.build_opener() if anon else _opener(role)
    try:
        with op.open(req) as r: return r.status, json.loads(r.read())
    except urllib.error.HTTPError as e: return e.code, json.loads(e.read())
def sql(q):
    return subprocess.check_output(["mysql", "-N", "unicashier", "-e", q]).decode().strip()
def check(name, cond, info=""):
    global ok, fail
    if cond: ok += 1; print("  OK   ", name)
    else: fail += 1; print("  GAGAL", name, info)
def stock(pid): return float(sql(f"select jumlah_stok from stok_cabang where id_produk={pid}"))
def create(items, **kw):
    b = {"items": [{"id_produk": p, "jumlah": q} for p, q in items]}; b.update(kw)
    return call("transactions.php", b)

print("== 1. Shift")
s, r = create([(1, 1)]); check("buat pesanan tanpa shift ditolak 409", s == 409 and r["error"]["code"] == "SHIFT_BELUM_DIBUKA")
s, r = call("shifts.php", {"action": "buka", "kas_awal": 500000}); check("buka shift", s == 201 and r["shift"]["opening"] == 500000)
s, r = call("shifts.php", {"action": "buka", "kas_awal": 1}); check("buka shift kedua ditolak", s == 409)
s, r = call("shifts.php", {"action": "buka", "kas_awal": 1}, role="Owner"); check("Owner tidak boleh buka shift (403)", s == 403)

print("== 2. Pembuatan pesanan (Menunggu) + stok")
s, r = create([(1, 2), (3, 1)], diskon={"tipe": "persen", "nilai": 10}, metode_rencana="QRIS", kunci_idempotensi="kunci-uji-0001")
t1 = r.get("data", {})
check("pesanan dibuat 201 status Menunggu", s == 201 and t1.get("status") == "Menunggu", r)
check("subtotal 58000, diskon 5800, total 52200", (t1.get("sub"), t1.get("disc"), t1.get("total")) == (58000, 5800, 52200), t1)
check("format nomor TRX-YYMMDD-0001", t1.get("id", "").startswith("TRX-") and t1["id"].endswith("-0001"), t1.get("id"))
check("stok langsung berkurang (kopi 30, croissant 11)", stock(1) == 30 and stock(3) == 11)
check("belum ada pembayaran tercatat", t1.get("pay") == [] and sql("select count(*) from pembayaran") == "0")
s, r = create([(1, 2), (3, 1)], kunci_idempotensi="kunci-uji-0001")
check("submit ulang kunci sama -> duplikat, tanpa transaksi baru", s == 200 and r["data"]["id"] == t1["id"] and sql("select count(*) from transaksi") == "1" and stock(1) == 30)

print("== 3. Validasi & stok kurang")
s, r = create([(1, 999)]); check("stok kurang ditolak 409", s == 409 and "Stok" in r["message"], r)
check("stok tak berubah & tak ada transaksi nyangkut", stock(1) == 30 and sql("select count(*) from transaksi") == "1")
s, r = create([]); check("keranjang kosong 422", s == 422)
s, r = create([(1, -1)]); check("jumlah negatif 422", s == 422)
s, r = create([(9999, 1)]); check("produk tak ada 422", s == 422)
s, r = create([(1, 1)], diskon={"tipe": "persen", "nilai": 150}); check("diskon persen >100 ditolak", s == 422)
s, r = create([(1, 1)], diskon={"tipe": "nominal", "nilai": 99999999}); check("diskon nominal > subtotal -> total 0 ditolak", s == 422 and r["error"]["code"] == "TOTAL_TIDAK_VALID", r)
s, r = create([(1, 1)], metode_rencana="Bitcoin"); check("metode tak dikenal ditolak", s == 422)
s, r = create([(1, 1)], role="Owner") if False else call("transactions.php", {"items": [{"id_produk": 1, "jumlah": 1}]}, role="Owner"); check("Owner tidak boleh membuat pesanan kasir (403)", s == 403)

print("== 4. Konfirmasi pembayaran manual")
n1 = t1["id"]
s, r = call("transactions.php", {"action": "konfirmasi", "nomor": n1, "pembayaran": [{"metode": "QRIS", "jumlah": 50000}]}); check("pembayaran kurang ditolak 422", s == 422 and r["error"]["code"] == "PEMBAYARAN_TIDAK_SESUAI")
s, r = call("transactions.php", {"action": "konfirmasi", "nomor": n1, "pembayaran": [{"metode": "QRIS", "jumlah": 60000}]}); check("pembayaran lebih (non-tunai) ditolak 422", s == 422)
check("status masih Menunggu setelah konfirmasi gagal", sql(f"select status from transaksi where nomor_transaksi='{n1}'") == "Menunggu")
s, r = call("transactions.php", {"action": "konfirmasi", "nomor": n1, "pembayaran": [{"metode": "QRIS", "jumlah": 52200, "referensi": "EDC-778812"}]})
check("konfirmasi QRIS -> Selesai", s == 200 and r["data"]["status"] == "Selesai" and r["data"]["method"] == "QRIS", r)
check("pembayaran tercatat dgn referensi & shift", sql("select concat(metode,'|',referensi,'|',id_shift,'|',status) from pembayaran") == "QRIS|EDC-778812|1|berhasil")
s, r = call("transactions.php", {"action": "konfirmasi", "nomor": n1, "pembayaran": [{"metode": "QRIS", "jumlah": 52200}]}); check("konfirmasi dua kali ditolak 409", s == 409)
check("riwayat status mencatat siapa yang mengonfirmasi", sql(f"select count(*) from riwayat_status_transaksi r join transaksi t using(id_transaksi) where t.nomor_transaksi='{n1}' and r.status_baru='Selesai' and r.id_pengguna=2") == "1")

print("== 5. Tunai dengan kembalian & split")
s, r = create([(2, 1)]); n2 = r["data"]["id"]
s, r = call("transactions.php", {"action": "konfirmasi", "nomor": n2, "pembayaran": [{"metode": "Tunai", "jumlah": 15000, "diterima": 20000}]})
check("tunai Rp20.000 untuk Rp15.000 -> kembalian 5000", s == 200 and r["data"]["change"] == 5000, r)
s, r = create([(5, 1)], konfirmasi={"pembayaran": [{"metode": "Tunai", "jumlah": 40000, "diterima": 50000}, {"metode": "QRIS", "jumlah": 25000}]}); n3 = r["data"]["id"]
check("buat+konfirmasi sekaligus (split) -> Selesai, metode Split, kembalian 10000", s == 201 and r["data"]["status"] == "Selesai" and r["data"]["method"] == "Split" and r["data"]["change"] == 10000, r)

print("== 6. Batal / void / refund + pengembalian stok")
k0, a0 = stock(1), stock(2)
s, r = create([(1, 3)]); n4 = r["data"]["id"]; check("stok kopi turun 3", stock(1) == k0 - 3)
s, r = call("transactions.php", {"action": "batal", "nomor": n4, "alasan": "x"}); check("alasan terlalu pendek ditolak", s == 422)
s, r = call("transactions.php", {"action": "batal", "nomor": n4, "alasan": "Pelanggan berubah pikiran"}); check("batalkan pesanan Menunggu -> Dibatalkan", s == 200 and r["data"]["status"] == "Dibatalkan")
check("stok kembali setelah batal", stock(1) == k0)
s, r = call("transactions.php", {"action": "batal", "nomor": n4, "alasan": "ulang batal"}); check("batal dua kali ditolak (tak ada pengembalian ganda)", s == 409 and stock(1) == k0)
s, r = call("transactions.php", {"action": "refund", "nomor": n2, "alasan": "Barang salah"}); check("Admin tidak boleh refund (403)", s == 403)
s, r = call("transactions.php", {"action": "void", "nomor": n2, "alasan": "Salah input"}); check("Admin tidak boleh void (403)", s == 403)
s, r = call("transactions.php", {"action": "batal", "nomor": n2, "alasan": "Coba batal yang sudah selesai"}); check("batal pada transaksi Selesai ditolak", s == 409)
s, r = call("transactions.php", {"action": "refund", "nomor": n2, "alasan": "Barang salah"}, role="Owner")
check("Owner refund -> Refund, stok americano kembali", s == 200 and r["data"]["status"] == "Refund" and stock(2) == a0 + 1, r)
check("pembayaran ditandai dikembalikan", sql(f"select group_concat(p.status) from pembayaran p join transaksi t using(id_transaksi) where t.nomor_transaksi='{n2}'") == "dikembalikan")
s, r = call("transactions.php", {"action": "void", "nomor": n2, "alasan": "void setelah refund"}, role="Owner"); check("void setelah refund ditolak (anti pengembalian stok ganda)", s == 409 and stock(2) == a0 + 1)
s, r = call("transactions.php", {"action": "void", "nomor": n3, "alasan": "Salah pesanan"}, role="Owner"); check("Owner void transaksi Selesai", s == 200 and r["data"]["status"] == "Dibatalkan")

print("== 7. Layar pelanggan (kiosk)")
s, r = create([(6, 2)], sumber="layar_pelanggan", metode_rencana="Tunai"); tk = r["data"]
check("pesanan kiosk: Menunggu, nomor antrean A001, tanpa kasir login", s == 201 and tk["status"] == "Menunggu" and tk["queue"] == "A001" and tk["src"] == "layar_pelanggan", r)
s, r = call("transactions.php", {"action": "konfirmasi", "nomor": tk["id"], "pembayaran": [{"metode": "Tunai", "jumlah": 14000, "diterima": 14000}]}); check("kasir mengonfirmasi pesanan kiosk", s == 200 and r["data"]["status"] == "Selesai")
s, r = call("transactions.php", {"action": "konfirmasi", "nomor": tk["id"], "pembayaran": []}, role="Owner"); check("Owner tanpa shift tidak bisa konfirmasi (409/403)", s in (403, 409))

print("== 8. Persaingan serentak (concurrency)")
call("stock.php", {"id_produk": 8, "perubahan": 0}) # no-op tolak
res = []
def w(i):
    s, r = create([(8, 1)]); res.append((s, r))
th = [threading.Thread(target=w, args=(i,)) for i in range(14)]
[t.start() for t in th]; [t.join() for t in th]
good = [x for x in res if x[0] == 201]; bad = [x for x in res if x[0] == 409]
check("14 pesanan serentak untuk stok 9 -> tepat 9 berhasil, 5 ditolak", len(good) == 9 and len(bad) == 5, (len(good), len(bad), [x[1].get('message') for x in res if x[0] not in (201, 409)][:2]))
check("stok akhir 0, tidak pernah negatif", stock(8) == 0.0)
nums = [x[1]["data"]["id"] for x in good]; check("nomor transaksi unik semua", len(set(nums)) == len(nums))
res.clear()
def w2(i):
    s, r = create([(10, 1)], kunci_idempotensi="kunci-balapan-0001"); res.append((s, r))
th = [threading.Thread(target=w2, args=(i,)) for i in range(10)]
[t.start() for t in th]; [t.join() for t in th]
check("10 submit serentak kunci sama -> hanya 1 transaksi & stok -1", all(x[0] in (200, 201) for x in res) and sql("select count(*) from transaksi where kunci_idempotensi='kunci-balapan-0001'") == "1" and stock(10) == 19.0, [x[0] for x in res])

print("== 9. Penyesuaian stok")
s, r = call("stock.php", {"id_produk": 4, "perubahan": -9999, "catatan": "uji negatif"}); check("stok negatif ditolak", s == 409)
s, r = call("stock.php", {"id_produk": 4, "perubahan": 5, "catatan": "Barang datang"}); check("tambah stok +5", s == 200 and stock(4) == 23.0)
s, r = call("stock.php", {"id_produk": 4, "perubahan": 5, "catatan": ""}); check("alasan wajib", s == 422)
s, r = call("stock.php?id_produk=4"); check("riwayat stok terbaca", s == 200 and r["data"][0]["tipe"] == "penyesuaian" and r["data"][0]["sesudah"] == 23)

print("== 10. Produk dan kategori")
s, r = call("products.php", {"nama_produk": "Teh Tarik", "sku": "T-100", "harga_jual": 10000, "harga_modal": 4000, "pakai_stok": True, "stok_awal": 7, "id_kategori": 1})
pid = r.get("id_produk"); check("produk baru + stok awal", s == 201 and stock(pid) == 7.0, r)
s, r = call("products.php", {"nama_produk": "Teh Tarik 2", "sku": "T-100", "harga_jual": 10000}); check("SKU ganda ditolak 409", s == 409)
s, r = call("products.php", {"nama_produk": "Teh Tarik", "harga_jual": -5}); check("harga negatif ditolak", s == 422)
s, r = call("products.php", {"id_produk": pid, "nama_produk": "Teh Tarik Special", "sku": "T-100", "harga_jual": 12000, "harga_modal": 4000, "pakai_stok": True, "id_kategori": 1}, method="PUT"); check("ubah produk", s == 200 and r["data"]["price"] == 12000)
check("perubahan harga masuk audit log", sql("select count(*) from log_aktivitas where aktivitas='produk.ubah_harga'") == "1")
s, r = call("products.php", {"id_produk": pid}, method="DELETE"); check("nonaktifkan produk", s == 200)
s, r = create([(pid, 1)]); check("produk nonaktif tidak bisa dijual", s == 422)
s, r = call("categories.php", {"nama_kategori": "Snack"}); check("tambah kategori", s == 201)
s, r = call("categories.php", {"nama_kategori": "Snack"}); check("kategori ganda ditolak", s == 409)
s, r = create([(7, 1)], nama_pemesan="Rina"); npm = r["data"]["id"] if s == 201 else ""
check("nama pemesan tersimpan dan tampil sebagai cust/orderName", s == 201 and r["data"]["cust"] == "Rina" and r["data"]["orderName"] == "Rina")
call("transactions.php", {"action": "batal", "nomor": npm, "alasan": "uji nama pemesan"})
s, r = create([(7, 1)], nama_pemesan="x" * 61); check("nama pemesan lebih dari 60 karakter ditolak 422", s == 422)

print("== 11. Closing shift")
s, r = create([(9, 1)]); np_ = r["data"]["id"]
s, r = call("shifts.php", {"action": "tutup", "kas_fisik": 1}); check("tutup shift diblokir pesanan Menunggu", s == 409 and r["error"]["code"] == "ADA_PESANAN_MENUNGGU" and np_ in r["error"]["details"]["pesanan"], r)
s, lst = call("transactions.php?status=Menunggu")
for t in lst["data"]: call("transactions.php", {"action": "batal", "nomor": t["id"], "alasan": "Dibersihkan sebelum closing"})
check("semua pesanan menggantung dibatalkan & stok kembali utuh", call("transactions.php?status=Menunggu")[1]["data"] == [] and stock(8) == 9.0 and stock(10) == 20.0, (stock(8), stock(10)))
exp = float(sql("select 500000 + coalesce(sum(p.jumlah_dialokasikan),0) from pembayaran p join transaksi t using(id_transaksi) where p.metode='Tunai' and p.status='berhasil' and t.status='Selesai' and p.id_shift=1"))
print("      kas diharapkan (hitung independen):", exp)
s, r = call("shifts.php", {"action": "tutup", "kas_fisik": exp - 5000}); check("selisih tanpa catatan ditolak", s == 422 and r["error"]["code"] == "CATATAN_WAJIB")
s, r = call("shifts.php", {"action": "tutup", "kas_fisik": exp, "pecahan": {"100000": 1}}); check("pecahan tak cocok ditolak", s == 422)
pec = {"100000": int(exp // 100000)}; rem = exp - 100000 * pec["100000"]
pec["50000"] = int(rem // 50000); rem -= 50000 * pec["50000"]
pec["5000"] = int(rem // 5000); rem -= 5000 * pec["5000"]
s, r = call("shifts.php", {"action": "tutup", "kas_fisik": exp - rem, "catatan": "Kembalian kurang", "pecahan": pec}) if rem else call("shifts.php", {"action": "tutup", "kas_fisik": exp, "pecahan": pec})
check("tutup shift sukses, selisih tercatat", s == 200 and r["closing"]["expected"] == exp, r)
check("detail pecahan tersimpan", int(sql("select count(*) from detail_closing")) >= 1)
s, r = create([(1, 1)]); check("setelah closing tak bisa buat pesanan", s == 409)
s, r = call("shifts.php"); check("riwayat closing terbaca", len(r["riwayat"]) == 1 and r["shift"] is None)

print("== 12. State awal & konsistensi")
t0 = time.time(); s, r = call("state.php"); dt = time.time() - t0
check("state.php lengkap", s == 200 and all(k in r for k in ["products", "categories", "users", "transactions", "shift", "closings", "session"]) and len(r["transactions"]) >= 5, list(r.keys()))
print("      waktu muat state: %.0f ms, %d transaksi" % (dt * 1000, len(r["transactions"])))
inv = sql("select count(*) from transaksi t where t.status='Selesai' and abs(t.total_akhir-(select coalesce(sum(jumlah_dialokasikan),0) from pembayaran where id_transaksi=t.id_transaksi and status='berhasil'))>0.001")
check("INVARIAN: tiap transaksi Selesai punya pembayaran = total", inv == "0")
inv = sql("select count(*) from stok_cabang where jumlah_stok<0"); check("INVARIAN: tidak ada stok negatif", inv == "0")
inv = sql("select count(*) from stok_cabang s where s.jumlah_stok <> (select coalesce(sum(jumlah_perubahan),0) from riwayat_stok r where r.id_cabang=s.id_cabang and r.id_produk=s.id_produk)")
check("INVARIAN: stok = jumlah seluruh riwayat stok (tak ada perubahan tanpa jejak)", inv == "0", inv)
inv = sql("select count(*) from transaksi t where t.total_akhir<>t.subtotal-t.total_diskon or t.subtotal<>(select sum(total_baris) from detail_transaksi where id_transaksi=t.id_transaksi)")
check("INVARIAN: subtotal = jumlah baris, total = subtotal - diskon", inv == "0")
print("== 13. Login, sesi, dan peran")
s, r = call("auth.php", anon=True); check("tanpa sesi: authenticated=false", s == 200 and r["authenticated"] is False)
for ep in ["state.php", "live.php", "products.php", "shifts.php", "transactions.php", "stock.php", "users.php", "categories.php"]:
    s, r = call(ep, anon=True); check(f"{ep} tanpa login ditolak 401", s == 401 and r["error"]["code"] == "BELUM_LOGIN", (s, r))
s, r = call("auth.php", {"action": "login", "email": "admin@unicashier.test", "password": "salah"}, anon=True); check("kata sandi salah -> 401 pesan generik", s == 401 and r["error"]["code"] == "LOGIN_GAGAL" and "salah" in r["message"])
s, r = call("auth.php", {"action": "login", "email": "tidakada@x.test", "password": "kasir123"}, anon=True); check("email tak dikenal -> pesan sama (tidak membocorkan akun)", s == 401 and r["error"]["code"] == "LOGIN_GAGAL")
s, r = call("auth.php", {"action": "login", "email": "", "password": ""}, anon=True); check("kolom kosong -> 422", s == 422)
s, r = call("auth.php"); check("sesi Admin: authenticated + role Admin", s == 200 and r["authenticated"] and r["session"]["role"] == "Admin", r)
s, r = call("auth.php", role="Owner"); check("sesi Owner: role Owner", s == 200 and r["session"]["role"] == "Owner", r)
s, r = call("state.php", role="Owner"); check("state mengikuti peran sesi (Owner)", s == 200 and r["session"]["role"] == "Owner")
s, r = call("shifts.php", {"action": "buka", "kas_awal": 1}, role="Owner"); check("Owner tetap tak boleh buka shift (peran dari sesi, bukan header)", s == 403)
op = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
rq = urllib.request.Request(B + "auth.php", data=json.dumps({"action": "login", "email": "dina@unicashier.test", "password": "kasir123"}).encode(), headers={"Content-Type": "application/json", "X-Demo-Role": "Owner"}, method="POST")
r = json.loads(op.open(rq).read()); check("login kasir (dina) berperan Admin", r["session"]["role"] == "Admin" and r["session"]["userName"] == "Dina Putri")
rq = urllib.request.Request(B + "state.php", headers={"X-Demo-Role": "Owner"}); r = json.loads(op.open(rq).read()); check("header X-Demo-Role diabaikan pada mode login", r["session"]["role"] == "Admin")
check("hash kata sandi bcrypt di database", sql("select count(*) from pengguna where kata_sandi like '$2y$%'") == "4")
check("terakhir_login tercatat", sql("select count(*) from pengguna where email='dina@unicashier.test' and terakhir_login is not null") == "1")
rq = urllib.request.Request(B + "auth.php", data=json.dumps({"action": "logout"}).encode(), headers={"Content-Type": "application/json"}, method="POST"); op.open(rq).read()
try: op.open(urllib.request.Request(B + "state.php")); st = 200
except urllib.error.HTTPError as e: st = e.code
check("setelah logout sesi tidak berlaku (401)", st == 401)
op2 = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar())); code = 0
for i in range(6):
    try: op2.open(urllib.request.Request(B + "auth.php", data=json.dumps({"action": "login", "email": "admin@unicashier.test", "password": "x"}).encode(), headers={"Content-Type": "application/json"}, method="POST"))
    except urllib.error.HTTPError as e: code = e.code
check("5x gagal -> dikunci sementara (429)", code == 429)
sql("update pengguna set status='nonaktif' where email='raka@unicashier.test'")
s, r = call("auth.php", {"action": "login", "email": "raka@unicashier.test", "password": "kasir123"}, anon=True); check("akun nonaktif tidak bisa login", s == 401)
sql("update pengguna set status='aktif' where email='raka@unicashier.test'")
print(f"\nHASIL: {ok} lulus, {fail} gagal")
sys.exit(1 if fail else 0)
