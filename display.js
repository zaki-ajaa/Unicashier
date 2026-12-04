(()=>{
 const $=s=>document.querySelector(s),money=n=>"Rp "+Math.round(Number(n)||0).toLocaleString("id-ID");
 const channelName="unicashier-customer-display-v1";let channel=null,lastUpdate=0;
 function show(data){if(!data||!data.updatedAt||data.updatedAt<lastUpdate)return;lastUpdate=data.updatedAt;
  const items=Array.isArray(data.items)?data.items:[];$('#connection').classList.add('online');$('#connection').innerHTML='<i></i> Terhubung dengan kasir';$('#cashier').textContent=data.cashier?'Dilayani oleh '+data.cashier:'Sesi kasir aktif';
  $('#itemCount').textContent=items.reduce((a,x)=>a+(+x.qty||0),0)+' item';$('#subtotal').textContent=money(data.subtotal);$('#discount').textContent='-'+money(data.discount);$('#discountRow').hidden=!(+data.discount>0);$('#total').textContent=money(data.total);
  if(data.state==='paid'){$('#eyebrow').textContent='TRANSAKSI SELESAI';$('#headline').textContent='Terima kasih!';$('#subline').textContent='Pembayaran berhasil. Silakan ambil struk Anda dari kasir.'}
  else if(items.length){$('#eyebrow').textContent='PESANAN BERLANGSUNG';$('#headline').textContent='Pesanan Anda';$('#subline').textContent='Periksa kembali barang dan total belanja Anda.'}
  else{$('#eyebrow').textContent='SELAMAT DATANG';$('#headline').textContent='Silakan menunggu';$('#subline').textContent='Pesanan dari kasir akan tampil di layar ini.'}
  $('#items').innerHTML=items.length?items.map(x=>`<div class="item"><div class="art">${String(x.icon||'').replace(/[&<>"']/g,'')}</div><div class="item-main"><b>${String(x.name||'Produk').replace(/[&<>"']/g,'')}</b><small>${(+x.qty||0)} × ${money(x.price)}</small></div><div class="item-price">${money((+x.qty||0)*(+x.price||0))}</div></div>`).join(''):'<div class="empty">Belum ada pesanan dari kasir.</div>';
 }
 try{if('BroadcastChannel'in window){channel=new BroadcastChannel(channelName);channel.onmessage=e=>show(e.data)}}catch(e){}
 function read(){try{const raw=localStorage.getItem('unicashier_customer_display');if(raw)show(JSON.parse(raw))}catch(e){}}
 addEventListener('storage',e=>{if(e.key==='unicashier_customer_display')read()});read();setInterval(read,1500);
})();