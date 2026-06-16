import json
import subprocess
import time

BASE_URL = "https://omzetai-backend.mrzkyfh.workers.dev"
USER_ID = "60787942-b7cb-4a75-b83c-4db585917c56"

def call_api(method, path, data=None):
    cmd = ["curl", "-s", "-X", method, f"{BASE_URL}{path}"]
    if data:
        cmd += ["-H", "Content-Type: application/json", "-d", json.dumps(data)]
    
    result = subprocess.run(cmd, capture_output=True, text=True)
    try:
        return json.loads(result.stdout)
    except:
        return result.stdout

def get_product(product_id):
    resp = call_api("GET", "/api/products")
    products = resp.get('products', []) if isinstance(resp, dict) else []
    for p in products:
        if p['id'] == product_id:
            return p
    return None

def logic_audit():
    print("🕵️ MEMULAI AUDIT LOGIKA SISTEM 🕵️")
    print("====================================")

    # Pilih produk untuk testing: bala (bb9530dd-8227-4cbc-8050-1cbb9c617ac4)
    # Harga: 10.000, Stok saat ini kemungkinan 6 (setelah test sebelumnya)
    prod_id = "bb9530dd-8227-4cbc-8050-1cbb9c617ac4"
    
    # --- TEST 1: DOUBLE VOID (Vulnerability Check) ---
    print("\n[TEST 1] Double Void Vulnerability...")
    # Buat transaksi baru
    payload = {
        "items": [{"id": prod_id, "qty": 1, "harga": 10000}],
        "total": 10000,
        "metode_bayar": "tunai",
        "user_id": USER_ID
    }
    resp = call_api("POST", "/api/checkout", payload)
    trans_id = resp['transaction']['id']
    
    stok_after_checkout = get_product(prod_id)['stok']
    print(f"Stok setelah checkout: {stok_after_checkout}")
    
    # Void pertama
    print("Melakukan Void pertama...")
    call_api("PATCH", f"/api/transactions/{trans_id}/void")
    stok_after_void1 = get_product(prod_id)['stok']
    print(f"Stok setelah void 1: {stok_after_void1}")
    
    # Void kedua (harusnya tidak menambah stok lagi)
    print("Melakukan Void kedua...")
    call_api("PATCH", f"/api/transactions/{trans_id}/void")
    stok_after_void2 = get_product(prod_id)['stok']
    print(f"Stok setelah void 2: {stok_after_void2}")
    
    if stok_after_void2 > stok_after_void1:
        print("🚨 BUG DITEMUKAN: Double Void menambah stok berulang kali!")
    else:
        print("✅ LOGIKA VOID AMAN: Tidak ada penambahan stok ganda.")

    # --- TEST 2: CHECKOUT DENGAN STOK HABIS ---
    print("\n[TEST 2] Checkout melebihi stok yang ada...")
    current_stok = get_product(prod_id)['stok']
    print(f"Stok saat ini: {current_stok}")
    
    over_payload = {
        "items": [{"id": prod_id, "qty": current_stok + 100, "harga": 10000}],
        "total": (current_stok + 100) * 10000,
        "metode_bayar": "tunai",
        "user_id": USER_ID
    }
    resp = call_api("POST", "/api/checkout", over_payload)
    
    if 'error' in resp:
        print(f"✅ SISTEM MENOLAK: {resp['error']}")
    else:
        print("🚨 LOGIKA LEMAH: Sistem mengizinkan checkout melebihi stok!")
        # Bersihkan (void) jika berhasil
        tx_id = resp.get('transaction', {}).get('id')
        if tx_id: call_api("PATCH", f"/api/transactions/{tx_id}/void")

    # --- TEST 3: INTEGRITAS TOTAL HARGA ---
    print("\n[TEST 3] Integritas Total Harga (Frontend vs Backend)...")
    # Mencoba mengirim total yang salah (manipulasi)
    manipulated_payload = {
        "items": [{"id": prod_id, "qty": 1, "harga": 10000}],
        "total": 5000, # Harusnya 10.000
        "metode_bayar": "tunai",
        "user_id": USER_ID
    }
    resp = call_api("POST", "/api/checkout", manipulated_payload)
    
    # Cek apakah backend menerima total 5000 tanpa validasi ulang
    received_total = resp.get('transaction', {}).get('total')
    if received_total == 5000:
        print("🚨 LOGIKA LEMAH: Backend menerima total harga yang dimanipulasi tanpa validasi ulang!")
    else:
        print("✅ BACKEND VALIDASI: Total harga dikoreksi atau ditolak.")
    
    if 'transaction' in resp:
        call_api("PATCH", f"/api/transactions/{resp['transaction']['id']}/void")

    print("\nAudit Selesai.")

if __name__ == "__main__":
    logic_audit()
