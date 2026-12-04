/* UniCashier — halaman Produk (form), Stok, Pengguna, Pengaturan. Dimuat SETELAH api-client.js dan SEBELUM app.js. */
function table(heads,rows){return `<div class="card table-card"><div class="table-wrap"><table><thead><tr>${heads.map(h=>`<th>${h}</th>`).join("")}</tr></thead><tbody>${rows.length?rows.map(r=>`<tr>${r.map(c=>`<td>${c}</td>`).join("")}</tr>`).join(""):`<tr><td colspan="${heads.length}" class="empty">Belum ada data.</td></tr>`}</tbody></table></div></div>`}
const pill2=(s,cls)=>`<span class="pill ${cls||""}">${s}</span>`;
/* ----- Produk (kartu bento ada di app.js) ----- */
function openAdd(kind){if(kind==="products")productForm(null)}
function openEditProduct(id){const p=P(id);if(p)productForm(p)}
function productForm(p){const o=(v,l,sel)=>`<option value="${v}" ${sel?"selected":""}>${esc(l)}</option>`;
 showModal(p?"Ubah produk":"Tambah produk",`<div class="form-grid">
 <label class="span2">Nama produk<input class="field" id="pfName" maxlength="150" value="${p?esc(p.name):""}"></label>
 <label>SKU<input class="field" id="pfSku" maxlength="60" value="${p?esc(p.sku||""):""}"></label><label>Barcode<input class="field" id="pfBarcode" maxlength="60" value="${p?esc(p.barcode||""):""}"></label>
 <label class="span2">Kategori<select class="field" id="pfCat" onchange="$('#pfNewCat').style.display=this.value==='__new'?'':'none'">${CATS.map(c=>o(c.id,c.name,p&&p.catId===c.id)).join("")}${o("__new","+ Kategori baru…")}</select><input class="field" id="pfNewCat" maxlength="100" placeholder="Nama kategori baru" style="display:none;margin-top:8px"></label>
 <label>Harga jual (Rp)<input class="field" id="pfPrice" type="number" min="0" value="${p?p.price:""}"></label><label>Harga modal (Rp)<input class="field" id="pfCost" type="number" min="0" value="${p?p.cost:0}"></label>
 <label>Satuan<input class="field" id="pfUnit" maxlength="20" value="${p?esc(p.unit||"pcs"):"pcs"}"></label><label>Stok minimum<input class="field" id="pfMin" type="number" min="0" value="${p?p.min:0}"></label>
 ${p?"":`<label>Stok awal<input class="field" id="pfStock" type="number" min="0" value="0"></label>`}
 <label class="chk span2"><input type="checkbox" id="pfTrack" ${!p||p.track?"checked":""}> Lacak stok produk ini</label></div>
 <div class="modal-actions">${p?`<button class="btn btn-outline" onclick="askDeleteProduct(${p.id})">Nonaktifkan</button>`:""}<button class="btn btn-outline" onclick="closeModal()">Batal</button><button class="btn btn-primary" id="pfSave" onclick="saveProduct(this,${p?p.id:0})">Simpan</button></div>`)}
async function saveProduct(btn,id){const g=s=>$(s).value.trim(),name=g("#pfName");if(!name)return toast("Nama produk wajib diisi","err");if(g("#pfPrice")===""||+g("#pfPrice")<0)return toast("Harga jual tidak valid","err");
 await act(btn,async()=>{let cat=$("#pfCat").value;if(cat==="__new"){const nn=g("#pfNewCat");if(!nn)throw new Error("Isi nama kategori baru");const rc=await API.post("categories.php",{nama_kategori:nn});cat=rc.id_kategori||rc.id;await refreshCategories()}
  const body={nama_produk:name,sku:g("#pfSku")||undefined,barcode:g("#pfBarcode")||undefined,harga_jual:+g("#pfPrice"),harga_modal:+g("#pfCost")||0,satuan:g("#pfUnit")||"pcs",stok_minimum:+g("#pfMin")||0,pakai_stok:$("#pfTrack").checked?1:0,id_kategori:cat?+cat:undefined};
  if(id){body.id_produk=id;await API.put("products.php",body)}else{body.stok_awal=+(($("#pfStock")||{}).value)||0;await API.post("products.php",body)}
  await refreshProducts();closeModal();render();toast(id?"Produk diperbarui":"Produk ditambahkan","ok")})}
function askDeleteProduct(id){const p=P(id);showModal("Nonaktifkan produk?",`<p>${esc(p.name)} tidak akan tampil di Kasir dan Mode pelanggan. Riwayat transaksi tetap tersimpan.</p><div class="modal-actions"><button class="btn btn-outline" onclick="closeModal()">Batal</button><button class="btn btn-danger" id="pfDel" onclick="doDeleteProduct(this,${id})">Nonaktifkan</button></div>`)}
const deleteProduct=askDeleteProduct;
async function doDeleteProduct(btn,id){await act(btn,async()=>{await API.del("products.php",{id_produk:id});await refreshProducts();closeModal();render();toast("Produk dinonaktifkan","ok")})}
/* ----- Stok ----- */
function vStock(){const rows=products.slice().sort((a,b)=>a.name.localeCompare(b.name)).map(p=>{const s=!p.track?pill2("Tanpa stok","refund"):p.stock<=0?pill2("Habis","cancel"):lowStock(p)?pill2("Menipis","pending"):pill2("Aman");
  return [`<b>${esc(p.name)}</b>`,esc(p.cat),p.track?p.stock+" "+esc(p.unit||""):"—",s,`<button class="btn btn-outline sm" ${p.track?"":"disabled"} onclick="adjustStock(${p.id})">Sesuaikan</button> <button class="btn btn-outline sm" ${p.track?"":"disabled"} onclick="stockHistory(${p.id})">Riwayat</button>`]});
 return table(["Produk","Kategori","Stok","Status",""],rows)}
function adjustStock(id){const p=P(id);showModal("Sesuaikan stok",`<p><b>${esc(p.name)}</b> · stok saat ini ${p.stock} ${esc(p.unit||"")}</p><label class="lbl">Perubahan (+ tambah, − kurang)<input class="field big" id="stockDelta" type="number" step="1" placeholder="mis. 10 atau -3"></label><label class="lbl">Catatan (wajib)<input class="field" id="stockNote" maxlength="255" placeholder="Mis. barang masuk / selisih opname"></label><div class="modal-actions"><button class="btn btn-outline" onclick="closeModal()">Batal</button><button class="btn btn-primary" id="stockSave" onclick="saveStock(this,${id})">Simpan</button></div>`)}
async function saveStock(btn,id){const d=+$("#stockDelta").value,n=$("#stockNote").value.trim();if(!d||!Number.isFinite(d))return toast("Isi perubahan stok (bukan 0)","err");if(n.length<3)return toast("Catatan wajib diisi","err");
 await act(btn,async()=>{await API.post("stock.php",{id_produk:id,perubahan:d,catatan:n});await refreshProducts();closeModal();render();toast("Stok diperbarui","ok")})}
async function stockHistory(id){const p=P(id);try{const r=await API.get("stock.php?id_produk="+id);
 showModal("Riwayat stok — "+p.name,table(["Waktu","Perubahan","Stok akhir","Keterangan"],(r.data||[]).map(m=>[fmtD(m.ts||m.waktu),(m.change>0?"+":"")+(m.change??m.perubahan),m.after??m.stok_sesudah??"",esc(m.note||m.catatan||m.type||m.tipe||"")]))+`<div class="modal-actions"><button class="btn btn-primary" onclick="closeModal()">Tutup</button></div>`)}catch(e){toast(e.message,"err")}}
/* ----- Pengguna & Pengaturan (informasi) ----- */
function vUsers(){return table(["Nama","Email","Peran","Status"],USERLIST.map(u=>[`<b>${esc(u.name)}</b>`,esc(u.email||"—"),esc(u.role==="Admin"?"Admin/Kasir":u.role),pill2(esc(u.status||"aktif"),u.status&&u.status!=="aktif"?"cancel":"")]))+`<p class="muted" style="margin-top:12px">Mode demo tanpa login: peran dipilih dari menu akun. Akun dikelola langsung di database.</p>`}
function vSettings(){const s=API.session||{};return `<div class="grid two-col"><div class="card"><div class="card-head"><div><h3>Profil usaha</h3><p>Dari database</p></div></div><div class="total-row"><span>Usaha</span><b>${esc(s.usaha||"-")}</b></div><div class="total-row"><span>Cabang</span><b>${esc(s.cabang||"-")}</b></div></div>
 <div class="card"><div class="card-head"><div><h3>Struk</h3><p>Ukuran kertas printer thermal</p></div></div>${paperSel()}<p class="muted" style="margin-top:12px">Matikan "headers and footers" di dialog cetak. Untuk cetak tanpa dialog jalankan Chrome dengan <code>--kiosk-printing</code>.</p></div></div>
 <div class="card" style="margin-top:16px"><div class="card-head"><div><h3>Metode pembayaran</h3><p>Tunai, QRIS, Transfer, Kartu — dicatat manual oleh kasir saat konfirmasi</p></div></div></div>`}
