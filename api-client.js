/* UniCashier — klien API & sinkronisasi data server -> antarmuka.
   Dimuat SEBELUM pages-extra.js dan app.js. Tidak ada data simulasi: semua data berasal dari backend PHP + MySQL. */
const API={
  base:"api/",role:"Admin",session:null,userId:"",
  async req(path,method,body){
    let res;
    try{res=await fetch(this.base+path,{method:method||"GET",headers:{"Content-Type":"application/json","X-Demo-Role":this.role},body:body?JSON.stringify(body):undefined,cache:"no-store",credentials:"same-origin"})}
    catch(e){const er=new Error("Tidak dapat menghubungi server. Pastikan Apache dan MySQL di XAMPP sudah berjalan.");er.network=true;throw er}
    let data=null;try{data=await res.json()}catch(e){}
    if(!res.ok||!data||data.ok===false){
      const er=new Error(data&&data.message?data.message:"Server membalas kode "+res.status+" (bukan JSON). Periksa konfigurasi PHP/Apache.");
      er.status=res.status;er.code=data&&data.error?data.error.code:"";er.details=data&&data.error?data.error.details:{};
      if(res.status===401&&!/^auth\.php/.test(path)&&typeof showLogin==="function")showLogin(er.message);
      throw er}
    return data},
  get(p){return this.req(p,"GET")},post(p,b){return this.req(p,"POST",b)},put(p,b){return this.req(p,"PUT",b)},del(p,b){return this.req(p,"DELETE",b)}
};
const uid=()=>window.crypto&&crypto.randomUUID?crypto.randomUUID():"k"+Date.now().toString(36)+Math.random().toString(36).slice(2,12);
const jq=s=>JSON.stringify(String(s)).replace(/&/g,"&amp;").replace(/"/g,"&quot;").replace(/</g,"&lt;");
const lowStock=p=>p.track&&p.min>0&&p.stock<p.min,avail=p=>!p.track||p.stock>0;
const USERLIST=[];
function setList(arr,list){arr.splice(0,arr.length,...list)}
function applyShift(s){shift=s||{open:false,id:0,cashier:"",at:0,opening:0}}
function applyClosings(list){setList(shiftLog,(list||[]).map(h=>({date:fmtD(h.ts),cashier:h.cashier,expected:h.expected,counted:h.counted,variance:h.variance,note:h.note})))}
function applySession(s){API.session=s;API.userId=s.userId}
function applyUsers(users){setList(USERLIST,users);Object.keys(USERS).forEach(k=>delete USERS[k]);users.forEach(u=>USERS[u.id]=u.name);setList(CASH,users.filter(u=>u.role==="Admin").map(u=>[u.id,u.name]))}
function applyState(st){
  setList(products,st.products);setList(CATS,st.categories);applyUsers(st.users);
  txs=st.transactions.slice().sort((a,b)=>a.ts-b.ts);applyShift(st.shift);applyClosings(st.closings);applySession(st.session);
  const w=document.querySelector(".workspace .lbl");if(w){w.querySelector("b").textContent=st.session.usaha;w.querySelector("small").textContent=st.session.cabang}}
function mergeTx(list){const m=new Map(txs.map((t,i)=>[t.id,i]));list.forEach(t=>{if(m.has(t.id))txs[m.get(t.id)]=t;else{txs.push(t);m.set(t.id,txs.length-1)}})}
const upsertTx=t=>mergeTx([t]);
/* Samakan keranjang dengan katalog terbaru: buang produk yang sudah nonaktif, perbarui harga & stok. */
function pruneCarts(){const fit=a=>a.filter(c=>P(c.id)).map(c=>{const p=P(c.id);return Object.assign(c,{name:p.name,price:p.price,cost:p.cost,stock:p.stock,track:p.track,icon:p.icon})});S.cart=fit(S.cart);K.cart=K.cart.filter(c=>P(c.id))}
async function refreshProducts(){setList(products,(await API.get("products.php")).data);pruneCarts()}
async function refreshCategories(){setList(CATS,(await API.get("categories.php")).data)}

/* Jalankan aksi async pada tombol: cegah klik ganda, tampilkan error server apa adanya. */
async function act(btn,fn,after){
  if(btn){if(btn.disabled)return;btn.classList.add("loading");btn.disabled=true}
  try{await fn()}catch(e){toast(e.message||"Terjadi kesalahan. Coba lagi.","err")}
  finally{if(btn&&btn.isConnected){btn.classList.remove("loading");btn.disabled=false;if(after)after()}}}

/* Sinkronisasi berkala: pesanan dari layar pelanggan/perangkat lain, perubahan stok & shift. */
let liveBusy=false,liveOk=true;
const liveSig=()=>(shift.id||0)+"|"+(shift.open?1:0)+"|"+products.map(p=>p.id+":"+p.stock).join()+"|"+txs.filter(t=>t.ts>Date.now()-864e5).map(t=>t.id+t.status).join();
function setConn(ok){if(ok===liveOk)return;liveOk=ok;const f=document.querySelector("footer span");if(f)f.textContent=ok?FOOT_OK:"Koneksi ke server terputus — mencoba menyambung lagi…";if(!ok)toast("Koneksi ke server terputus","err")}
const FOOT_OK="Terhubung ke MySQL • Mode demo tanpa login (peran dipilih dari menu akun)";
function liveRefreshUI(){if(document.querySelector("#modal.show"))return;const p=S.page;
  if(p==="pos"){refreshCart();const b=$("#pendBox");if(b)b.innerHTML=pendBanner()}
  else if(p==="transactions")txRender();
  else if(["dashboard","stock","products","shift","users"].includes(p))render()}
async function syncLive(){
  if(liveBusy||document.hidden)return;liveBusy=true;
  try{const before=liveSig(),r=await API.get("live.php"),seen=new Set(txs.filter(t=>t.status==="Menunggu").map(t=>t.id));setList(products,r.products);pruneCarts();applyShift(r.shift);mergeTx(r.transactions);applySession(r.session);
    const fresh=txs.filter(t=>t.status==="Menunggu"&&t.src==="layar_pelanggan"&&!seen.has(t.id));if(fresh.length&&typeof onNewOrders==="function")onNewOrders(fresh);
    setConn(true);updShift();if(liveSig()!==before)liveRefreshUI()}
  catch(e){setConn(false)}finally{liveBusy=false}}
let liveH=null,liveVis=false;
function startLive(){clearInterval(liveH);liveH=setInterval(syncLive,6000);if(!liveVis){liveVis=true;document.addEventListener("visibilitychange",()=>{if(!document.hidden&&liveH)syncLive()})}}
function stopLive(){clearInterval(liveH);liveH=null}

function bootError(e){
  document.body.classList.remove("pos-page","kiosk-mode");
  $("#pageTitle").textContent="Tidak dapat memuat data";$("#pageDesc").textContent="UniCashier memerlukan backend PHP + MySQL.";$("#crumb").textContent="Koneksi";
  $("#pageContent").innerHTML=`<div class="card narrow"><div class="card-head"><div><h3>Backend belum terhubung</h3><p>${esc(e.message)}</p></div></div>
  <p class="muted">Periksa: (1) Apache dan MySQL aktif di XAMPP; (2) folder ini ada di htdocs dan dibuka lewat <b>http://localhost/…</b>, bukan file://; (3) database dari folder database/ sudah diimpor; (4) api/config.php sesuai pengaturan MySQL Anda.</p>
  <button class="btn btn-primary" style="margin-top:14px" onclick="location.reload()">Coba lagi</button></div>`}
