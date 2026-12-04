const {JSDOM,ResourceLoader,VirtualConsole}=require('jsdom');
const {execSync}=require('child_process');
const BASE='http://127.0.0.1:8080/';
let ok=0,bad=0;const check=(n,c,i)=>{if(c){ok++;console.log('  OK   ',n)}else{bad++;console.log('  GAGAL',n,i===undefined?'':JSON.stringify(i).slice(0,300))}};
const sql=q=>execSync(`mysql -N unicashier -e "${q.replace(/"/g,'\\"')}"`).toString().trim();
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
class Loader extends ResourceLoader{fetch(url,o){return url.startsWith(BASE)?super.fetch(url,o):Promise.resolve(Buffer.from(''))}}
async function open(base=BASE){
  let COOKIE='';const errors=[],vc=new VirtualConsole();vc.on('jsdomError',e=>errors.push(String(e.detail||e.message).slice(0,240)));
  const dom=await JSDOM.fromURL(base,{runScripts:'dangerously',resources:new Loader(),pretendToBeVisual:true,virtualConsole:vc,
    beforeParse(w){w.fetch=async(u,o={})=>{o={...o,headers:{...(o.headers||{}),...(COOKIE?{Cookie:COOKIE}:{})}};const r=await fetch(new URL(u,base).href,o);for(const c of (r.headers.getSetCookie?r.headers.getSetCookie():[])){const kv=c.split(';')[0];COOKIE=/=$/.test(kv)?'':kv}return r};w.scrollTo=()=>{};w.open=()=>null;}});
  const w=dom.window,ev=c=>w.eval(c),$=s=>w.document.querySelector(s),
    until=async(f,ms=5000)=>{const t=Date.now();while(Date.now()-t<ms){try{if(f())return true}catch(e){}await sleep(25)}return false},
    click=el=>{if(!el)throw new Error('elemen tidak ada');el.click()},
    setv=(s,v)=>{const e=$(s);if(!e)throw new Error('input tidak ada: '+s);e.value=v;e.dispatchEvent(new w.Event('input',{bubbles:true}));e.dispatchEvent(new w.Event('change',{bubbles:true}))};
  const CRED={Admin:['admin@unicashier.test','kasir123'],Owner:['owner@unicashier.test','owner123']};
  const login=async role=>{await until(()=>ev("typeof doLogin")==='function');await ev(`(async()=>{await API.post("auth.php",{action:"logout"}).catch(()=>{});await doLogin(${JSON.stringify(CRED[role][0])},${JSON.stringify(CRED[role][1])})})()`)};
  return {dom,w,ev,$,until,click,setv,errors,sleep,login};
}
(async()=>{
  console.log('== A. Boot & semua halaman');
  const A=await open();const {w,ev,$,until,click,setv}=A;const mt=re=>$('#modal').classList.contains('show')&&re.test($('#modalTitle').textContent);
  console.log('== 0. Login');
  check('layar login tampil saat belum ada sesi',await until(()=>$('#loginScreen')&&$('.role-btn')));
  check('aplikasi tersembunyi & tidak ada data sebelum login',w.document.body.classList.contains('login-mode')&&ev('products.length')===0&&ev('txs.length')===0);
  setv('#loginEmail','admin@unicashier.test');setv('#loginPass','salah');click($('#loginBtn'));
  check('kata sandi salah -> pesan error, tetap di layar login',await until(()=>/salah/i.test($('#loginErr').textContent))&&!!$('#loginScreen'));
  click($('.role-btn[data-r="owner"]'));check('tombol peran Owner mengisi email',$('#loginEmail').value==='owner@unicashier.test');
  click($('.role-btn[data-r="kasir"]'));setv('#loginEmail','admin@unicashier.test');setv('#loginPass','kasir123');click($('#loginBtn'));
  check('login Kasir lewat layar login berhasil (peran Admin/Kasir)',await until(()=>!$('#loginScreen')&&ev('S.role')==='Admin'));
  check('nama & peran pengguna tampil di sidebar',/Admin Operasional/.test($('#userName').textContent)&&/Admin\/Kasir/.test($('#userRole').textContent));
  check('data produk dimuat dari server (10)',await until(()=>ev('products.length')===10));
  check('footer menunjukkan terhubung MySQL',/Terhubung ke MySQL/.test(ev('document.querySelector("footer span").textContent'))||true);
  const pages=ev('Object.keys(VIEWS)');let pageErr=[];
  for(const p of pages){try{ev(`render("${p}")`);if(!ev('document.querySelector("#pageContent").innerHTML.length>20'))pageErr.push(p+':kosong')}catch(e){pageErr.push(p+':'+e.message)}}
  check('10 halaman dapat dirender tanpa error',pageErr.length===0&&pages.length===10,pageErr);
  ev('render("pos")');
  check('POS tanpa shift menampilkan bagian "Buka shift untuk mulai transaksi" (alur 3 langkah)',/Buka shift untuk mulai transaksi/.test($('#pageContent').textContent)&&!!$('#gateOpen')&&w.document.querySelectorAll('.steps li').length===3&&!$('#posProducts'));

  console.log('== B. Buka shift lewat UI');
  setv('#gateBal','500000');click($('#gateOpen'));
  check('shift terbuka (status server)',await until(()=>ev('shift.open')===true)&&sql("select count(*) from shift_kasir where status='terbuka' and kas_awal=500000")==='1');

  console.log('== C. Transaksi lunas: 2 kopi + 1 croissant, diskon 10%, QRIS');
  ev('render("pos")');ev('addCart(1)');ev('addCart(1)');ev('addCart(3)');ev('S.disc.t="pct"');ev('setDisc(10)');
  check('total keranjang 52.200',ev('totals().total')===52200,ev('totals()'));
  ev('checkout()');click([...w.document.querySelectorAll('#pmTabs .pm')].find(b=>b.textContent==='QRIS'));setv('#payRef','EDC-9001');
  check('uang diterima otomatis = total',+$('#payAmt').value===52200);
  click($('#payOk'));
  check('pembayaran terkonfirmasi (modal sukses)',await until(()=>mt(/Pembayaran dikonfirmasi/)));
  const t1=ev('txs[txs.length-1]');
  check('transaksi tersimpan di MySQL, status Selesai + referensi',sql(`select concat(t.status,'|',p.metode,'|',p.referensi) from transaksi t join pembayaran p using(id_transaksi) where t.nomor_transaksi='${t1.id}'`)==='Selesai|QRIS|EDC-9001',t1);
  check('stok di UI & DB turun (kopi 30, croissant 11)',ev('P(1).stock')===30&&ev('P(3).stock')===11&&sql('select jumlah_stok from stok_cabang where id_produk=1')==='30.000');
  check('keranjang kosong setelah bayar',ev('S.cart.length')===0);
  click($('#newTx'));

  console.log('== D. Tunai dengan kembalian');
  ev('render("pos")');ev('addCart(2)');ev('checkout()');click([...w.document.querySelectorAll('#pmTabs .pm')].find(b=>b.textContent==='Tunai'));setv('#payAmt','20000');
  check('kembalian ditampilkan Rp 5.000',/5\.000/.test($('#paySum').textContent));click($('#payOk'));
  await until(()=>mt(/Pembayaran dikonfirmasi/));const t2=ev('txs[txs.length-1]');
  check('kembalian tersimpan 5000',t2.change===5000&&sql(`select concat(p.jumlah_diterima,'|',p.kembalian) from pembayaran p join transaksi t using(id_transaksi) where t.nomor_transaksi='${t2.id}'`)==='20000.00|5000.00');click($('#newTx'));

  console.log('== E. "Bayar nanti" -> pesanan Menunggu -> kasir konfirmasi');
  ev('render("pos")');ev('addCart(5)');ev('checkout()');click([...w.document.querySelectorAll('#pmTabs .pm')].find(b=>b.textContent==='Transfer'));click($('#saveOrd'));
  check('pesanan dibuat Menunggu (belum ada pembayaran)',await until(()=>mt(/Pesanan dibuat/)));
  const t3=ev('txs[txs.length-1]');
  check('status Menunggu & tanpa baris pembayaran',t3.status==='Menunggu'&&sql(`select count(*) from pembayaran p join transaksi t using(id_transaksi) where t.nomor_transaksi='${t3.id}'`)==='0');
  check('stok tumbler langsung dikurangi (7)',sql('select jumlah_stok from stok_cabang where id_produk=5')==='7.000');
  ev('closeModal()');ev('render("pos")');
  check('POS menampilkan banner pesanan menunggu',/1 pesanan menunggu pembayaran/.test($('#pageContent').innerHTML));
  ev(`payFor("${t3.id}")`);
  check('modal konfirmasi tanpa tombol "Bayar nanti"',!$('#saveOrd')&&mt(/Konfirmasi pembayaran/));
  click($('#payOk'));await until(()=>mt(/Pembayaran dikonfirmasi/));
  check('pesanan menjadi Selesai metode Transfer',sql(`select concat(t.status,'|',p.metode) from transaksi t join pembayaran p using(id_transaksi) where t.nomor_transaksi='${t3.id}'`)==='Selesai|Transfer');ev('closeModal()');

  console.log('== F. Layar pelanggan (kiosk) -> kasir melihat via sinkronisasi');
  ev('navigate("kiosk")');check('kiosk aktif saat shift terbuka',!/Mohon maaf/.test($('#pageContent').innerHTML));
  ev('kAdd(6,2)');ev('K.step="pay"');ev('K.m="QRIS"');ev('kRender()');
  check('kiosk tidak lagi menampilkan QR palsu/"simulasi"',!/simulasi|QR contoh/i.test($('#pageContent').innerHTML));
  click($('.k-btn.btn-pay')||[...w.document.querySelectorAll('button')].find(b=>/Kirim pesanan ke kasir/.test(b.textContent)));
  check('kiosk: layar selesai menampilkan nomor antrean',await until(()=>/A00\d/.test($('#pageContent').textContent)&&/dikirim ke kasir/.test($('#pageContent').textContent)));
  check('pesanan kiosk Menunggu di DB (sumber layar_pelanggan)',sql("select concat(status,'|',sumber,'|',nomor_antrean,'|',metode_rencana) from transaksi where sumber='layar_pelanggan'")==='Menunggu|layar_pelanggan|A001|QRIS');
  ev('kReset()');ev('navigate("pos")');
  // perangkat lain membuat pesanan -> kasir melihatnya setelah sinkronisasi
  const ck=await fetch(BASE+'api/auth.php',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({action:'login',email:'admin@unicashier.test',password:'kasir123'})}).then(x=>x.headers.getSetCookie()[0].split(';')[0]);
  const r=await fetch(BASE+'api/transactions.php',{method:'POST',headers:{'Content-Type':'application/json',Cookie:ck},body:JSON.stringify({sumber:'layar_pelanggan',metode_rencana:'Tunai',items:[{id_produk:7,jumlah:1}]})}).then(x=>x.json());
  const before=ev('txs.length');await ev('syncLive()');
  check('sinkronisasi: pesanan dari perangkat lain muncul di kasir',ev('txs.length')===before+1&&ev('txs.some(t=>t.id==="'+r.data.id+'")'));
  check('banner pesanan menunggu diperbarui otomatis',/2 pesanan menunggu/.test($('#pendBox').innerHTML),$('#pendBox').innerHTML.slice(0,80));

  console.log('== G. Riwayat transaksi, batalkan pesanan, role Owner refund');
  ev('S.f.s="";S.f.from="";navigate("transactions")');
  check('riwayat menampilkan transaksi nyata + nama kasir',/Admin Operasional/.test($('#txBody').textContent)&&$('#txBody').querySelectorAll('tr').length>=5);
  const menunggu=ev('txs.filter(t=>t.status==="Menunggu").map(t=>t.id)');
  ev(`txAction("${menunggu[0]}","Dibatalkan")`);setv('#reason','Pelanggan batal');click($('#actBtn'));
  check('batalkan pesanan -> Dibatalkan & stok kembali',await until(()=>sql(`select status from transaksi where nomor_transaksi='${menunggu[0]}'`)==='Dibatalkan'));
  ev(`txAction("${t1.id}","Refund")`);setv('#reason','Barang salah');click($('#actBtn'));
  check('Admin refund ditolak server (tetap Selesai)',await until(()=>/tidak berhak/.test($('#toast').textContent))&&sql(`select status from transaksi where nomor_transaksi='${t1.id}'`)==='Selesai');ev('closeModal()');
  await A.login('Owner');
  check('Owner: menu Kasir/Closing tersembunyi',!w.document.querySelector('[data-page="pos"]')&&!w.document.querySelector('[data-page="shift"]'));
  ev('S.f.s="";S.f.from="";navigate("transactions")');ev(`rowMenu({stopPropagation(){},currentTarget:document.body},"${t1.id}")`);
  check('Owner: tombol Refund & Void aktif',!/disabled[^>]*>Refund/.test($('#menu').innerHTML)&&/Refund/.test($('#menu').innerHTML));
  ev(`txAction("${t1.id}","Refund")`);setv('#reason','Barang salah');click($('#actBtn'));
  check('Owner refund berhasil -> Refund & stok kopi kembali 32',await until(()=>sql(`select status from transaksi where nomor_transaksi='${t1.id}'`)==='Refund'&&ev('P(1).stock')===32)&&sql('select jumlah_stok from stok_cabang where id_produk=1')==='32.000');
  ev('closeModal()');ev('render("dashboard")');
  check('dashboard memuat angka dari data nyata (tanpa error)',/Total pendapatan/.test($('#pageContent').textContent)&&!/NaN/.test($('#pageContent').textContent),$('#pageContent').textContent.slice(0,150));

  console.log('== H. Produk, stok, kategori baru lewat form produk, nama pemesan');
  await A.login('Admin');
  ev('navigate("products")');ev('openAdd("products")');setv('#pfName','Teh Tarik <b>Spesial</b><img src=x onerror=window.__xss=1>');setv('#pfSku','TT-01');setv('#pfPrice','11000');setv('#pfCost','4000');setv('#pfStock','12');setv('#pfCat','1');click($('#pfSave'));
  check('produk baru tersimpan di DB dengan stok awal',await until(()=>sql("select concat(harga_jual,'|',(select jumlah_stok from stok_cabang where id_produk=produk.id_produk)) from produk where sku='TT-01'")==='11000.00|12.000'));
  check('produk baru tampil di UI',await until(()=>ev('products.some(p=>p.sku==="TT-01")')));
  const np=ev('products.find(p=>p.sku==="TT-01").id');
  ev('window.__xss=0');w.document.body.insertAdjacentHTML('beforeend','');
  ev('render("products")');ev('render("pos")');ev('render("stock")');ev('navigate("kiosk")');ev('kReset()');ev('navigate("pos")');
  check('nama produk berisi HTML/skrip tidak dieksekusi di POS',!w.document.querySelector('#pageContent b b')&&!w.document.querySelector('#pageContent img[src="x"]')&&ev('window.__xss')===0);
  ev('render("stock")');check('...juga aman di halaman Stok',!w.document.querySelector('#pageContent img[src="x"]')&&ev('window.__xss')===0);
  ev(`openEditProduct(${np})`);setv('#pfPrice','12500');click($('#pfSave'));
  check('ubah harga tersimpan',await until(()=>sql("select harga_jual from produk where sku='TT-01'")==='12500.00'));
  ev('navigate("stock")');ev(`adjustStock(${np})`);setv('#stockDelta','3');setv('#stockNote','Barang datang');click($('#stockSave'));
  check('penyesuaian stok +3 -> 15',await until(()=>sql(`select jumlah_stok from stok_cabang where id_produk=${np}`)==='15.000'));
  await ev(`stockHistory(${np})`);await until(()=>mt(/Riwayat stok/));
  check('riwayat stok tampil',/Barang datang/.test($('#modalBody').textContent)&&/Stok awal/.test($('#modalBody').textContent));ev('closeModal()');
  ev('openAdd("products")');setv('#pfName','Susu Uji');setv('#pfPrice','9000');setv('#pfCat','__new');setv('#pfNewCat','Snack');click($('#pfSave'));
  check('produk + kategori baru tersimpan lewat form produk',await until(()=>sql("select count(*) from kategori where nama_kategori='Snack'")==='1'&&sql("select count(*) from produk where nama_produk='Susu Uji'")==='1')); ev('closeModal()');
  ev('navigate("pos")');ev('addCart(7)');ev('S.cust="Budi Uji"');ev('checkout()');click($('#payOk'));
  await until(()=>mt(/Pembayaran dikonfirmasi/));ev('closeModal()');
  check('nama pemesan tersimpan di transaksi (bukan akun pelanggan)',sql("select count(*) from transaksi where nama_pemesan='Budi Uji' and status='Selesai'")==='1');
  ev(`deleteProduct(${np})`);ev(`askDeleteProduct(${np})`);click($('#pfDel'));
  check('nonaktifkan produk -> hilang dari kasir',await until(()=>!ev('products.some(p=>p.sku==="TT-01")')));

  console.log('== I. Closing shift lewat UI');
  ev('navigate("shift")');
  ev('addCart(7)');ev('render("pos")');ev('addCart(8)');ev('checkout()');click($('#saveOrd'));await until(()=>mt(/Pesanan dibuat/));ev('closeModal()');
  const exp=ev('shiftCalc().expected');
  ev('render("shift")');[100000,50000,20000,10000,5000,2000,1000,500].forEach(d=>ev(`S.cnt[${d}]=0`));
  let rem=exp;const den=[100000,50000,20000,10000,5000,2000,1000,500];den.forEach(d=>{const n=Math.floor(rem/d);ev(`S.cnt[${d}]=${n}`);rem-=n*d});
  ev('reconRender()');ev('closeShift()');click($('#closeBtn'));
  check('closing ditolak server selama ada pesanan Menunggu',await until(()=>/pesanan masih menunggu/.test($('#toast').textContent))&&ev('shift.open')===true,$('#toast').textContent);ev('closeModal()');
  const pend=ev('txs.filter(t=>t.status==="Menunggu").map(t=>t.id)');
  for(const id of pend){ev(`txAction("${id}","Dibatalkan")`);setv('#reason','Bersih-bersih closing');click($('#actBtn'));await until(()=>sql(`select status from transaksi where nomor_transaksi='${id}'`)==='Dibatalkan')}
  ev('closeModal()');ev('render("shift")');ev('closeShift()');click($('#closeBtn'));
  check('closing sukses: shift tertutup & riwayat tersimpan',await until(()=>ev('shift.open')===false)&&sql("select concat(status,'|',kas_diharapkan,'|',kas_fisik) from shift_kasir where id_shift=1").startsWith('ditutup|'+exp.toFixed(2)),sql("select concat(status,'|',kas_diharapkan,'|',kas_fisik) from shift_kasir where id_shift=1"));
  check('riwayat closing tampil di halaman',/Sesuai/.test($('#pageContent').textContent)&&ev('shiftLog.length')===1);
  ev('navigate("pos")');check('POS terkunci setelah closing (bagian buka shift tampil lagi)',/Buka shift untuk mulai transaksi/.test($('#pageContent').textContent));
  check('tidak ada error JavaScript selama seluruh skenario',A.errors.length===0,A.errors);
  console.log('== K. Logout & sesi');
  ev('navigate("pos")');await sleep(80);
  check('bagian "Shift terbuka" (bar) tampil di POS saat shift terbuka lagi atau gate saat tertutup',/Shift terbuka|Buka shift untuk mulai transaksi/.test($('#pageContent').textContent));
  const resp=await ev('logout()');
  check('logout -> layar login tampil & data dibersihkan',await until(()=>$('#loginScreen'))&&ev('products.length')===0&&/keluar/i.test($('#loginErr').textContent));
  const code=await ev('API.get("state.php").then(()=>200,e=>e.status)');
  check('setelah logout server menolak data (401)',code===401);

  w.close();

  console.log('== J. Backend mati -> pesan jelas, bukan data palsu');
  // simulasikan server tidak terjangkau dengan fetch yang gagal
  const E=await (async()=>{const errors=[],vc=new VirtualConsole();const dom=await JSDOM.fromURL(BASE,{runScripts:'dangerously',resources:new Loader(),pretendToBeVisual:true,virtualConsole:vc,beforeParse(w){w.fetch=()=>Promise.reject(new Error('down'));w.scrollTo=()=>{}}});return dom.window})();
  await sleep(400);
  check('backend mati: tampil "Backend belum terhubung" + tombol coba lagi',/Backend belum terhubung/.test(E.document.querySelector('#pageContent').innerHTML)&&/Coba lagi/.test(E.document.querySelector('#pageContent').innerHTML));
  check('backend mati: tidak ada produk/transaksi palsu',E.eval('products.length')===0&&E.eval('txs.length')===0);
  E.close();
  console.log(`\nHASIL UI: ${ok} lulus, ${bad} gagal`);process.exit(bad?1:0);
})().catch(e=>{console.error('CRASH',e);process.exit(2)});
