@extends('layouts.app')
@section('content')
<div class="pos-page">
<div class="terminal-heading">
  <div><span class="eyebrow">KONTER CHANIA / SALES TERMINAL</span><h1>Terminal kasir</h1><p>Masukkan barang, periksa total, lalu selesaikan pembayaran.</p></div>
  <div class="terminal-meta"><span class="terminal-indicator"><i></i> WEB SESSION</span><span id="network-state" class="terminal-indicator">MEMERIKSA JARINGAN</span><span class="terminal-code">POS-01</span></div>
</div>
<div class="terminal-strip" aria-label="Status terminal">
  <span><b>INPUT BARANG</b> Scanner HID / Keyboard</span>
  <span><b>PEMBAYARAN</b> Tunai</span>
  <span><b>WAKTU</b> <time id="terminal-clock">{{ now()->format('H:i:s') }}</time></span>
</div>
<div class="pos-workspace"><div class="pos-search"><span class="eyebrow">01 / INPUT PRODUK · F2</span><h2>Tambah barang</h2><label for="product-search">Cari produk atau scan barcode</label><input id="product-search" class="pos-input" autocomplete="off" role="combobox" aria-expanded="false" aria-controls="search-results" aria-autocomplete="list" placeholder="Ketik nama / kode lalu Enter…" autofocus><div id="search-results" class="search-results" role="listbox"></div><div class="shortcut-row"><kbd>↑↓</kbd> pilih <kbd>Enter</kbd> tambah <kbd>F8</kbd> pembayaran <kbd>F9</kbd> bayar</div></div>
<div class="cart-panel" aria-label="Keranjang"><div class="cart-head"><div><span class="eyebrow">02 / LIVE TICKET</span><h2>Rincian transaksi</h2></div><button class="btn btn-ghost btn-small" id="clear-cart">Kosongkan</button></div><div id="cart-items" class="cart-items"><p class="empty">Belum ada barang. Cari produk untuk memulai.</p></div><div class="cart-pay"><div class="total-line"><span>Total</span><strong id="cart-total">Rp 0</strong></div><label for="paid">Uang diterima</label><input id="paid" class="money-input" type="number" inputmode="numeric" min="0" placeholder="0"><div class="quick-money"><button data-money="0">Uang Pas</button><button data-money="50000">50 rb</button><button data-money="100000">100 rb</button></div><div class="change-line"><span id="change-label">Kembalian</span><strong id="change">Rp 0</strong></div><button class="btn btn-primary btn-pay" id="pay"><span>[ F9 ]</span> SELESAIKAN PEMBAYARAN <span>↗</span></button></div></div>
<div id="success-screen" class="success-screen" hidden><div class="receipt-success"><span class="eyebrow">TRANSAKSI BERHASIL</span><h1>Terima kasih</h1><p id="success-invoice" class="mono"></p><div class="success-total"><small>Total</small><strong id="success-total-value"></strong></div><div class="success-change"><small>Kembalian</small><strong id="success-change-value"></strong></div><button class="btn btn-primary btn-xl" id="new-sale">Transaksi Baru</button></div></div>
</div>
<script>
document.addEventListener('DOMContentLoaded',()=>{
 const network=document.getElementById('network-state');
 const updateNetwork=()=>{if(!network)return;network.innerHTML=navigator.onLine?'<i></i> JARINGAN ONLINE':'<i class="is-offline"></i> JARINGAN OFFLINE';network.classList.toggle('offline',!navigator.onLine)};
 updateNetwork();window.addEventListener('online',updateNetwork);window.addEventListener('offline',updateNetwork);
 const clock=document.getElementById('terminal-clock');
 if(clock){const tick=()=>clock.textContent=new Intl.DateTimeFormat('id-ID',{hour:'2-digit',minute:'2-digit',second:'2-digit',hour12:false}).format(new Date());tick();setInterval(tick,1000);}
});
</script>
@endsection
