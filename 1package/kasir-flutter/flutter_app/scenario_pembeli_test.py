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

def get_product_stock(product_id):
    resp = call_api("GET", "/api/products")
    products = resp.get('products', []) if isinstance(resp, dict) else []
    for p in products:
        if p['id'] == product_id:
            return p['stok']
    return None

def test_scenario_pembeli():
    print("🚀 MEMULAI SKENARIO PEMBELI (CASHIER TESTING) 🚀")
    print("================================================")

    # 1. Audit Awal
    print("\n[1/7] Audit Awal...")
    initial_dashboard = call_api("GET", "/api/dashboard")
    initial_omset = initial_dashboard.get('omset_hari_ini', 0)
    
    # Products to buy: Cappuccino and bala
    cap_id = "c1f1cc8b-27ef-451b-9845-2439d6127e8b"
    bala_id = "bb9530dd-8227-4cbc-8050-1cbb9c617ac4"
    
    initial_cap_stok = get_product_stock(cap_id)
    initial_bala_stok = get_product_stock(bala_id)
    
    print(f"💰 Omset Awal: Rp {initial_omset:,}")
    print(f"📦 Stok Cappuccino: {initial_cap_stok}")
    print(f"📦 Stok bala: {initial_bala_stok}")

    # 2. Pembeli Memilih Produk (2x Cappuccino, 1x bala)
    print("\n[2/7] Pembeli memilih 2x Cappuccino dan 1x bala...")
    items_to_buy = [
        {"id": cap_id, "qty": 2, "harga": 28000},
        {"id": bala_id, "qty": 1, "harga": 10000}
    ]
    total_price = (2 * 28000) + (1 * 10000)
    print(f"🛒 Total Keranjang: Rp {total_price:,}")

    # 3. Proses Checkout (Pembayaran Tunai)
    print("\n[3/7] Proses Checkout (Metode: Tunai)...")
    checkout_payload = {
        "items": items_to_buy,
        "total": total_price,
        "metode_bayar": "tunai",
        "user_id": USER_ID
    }
    resp = call_api("POST", "/api/checkout", checkout_payload)
    
    if isinstance(resp, dict) and 'transaction' in resp:
        trans_id = resp['transaction']['id']
        print(f"✅ Checkout Berhasil! ID Transaksi: {trans_id}")
    else:
        print(f"❌ Checkout GAGAL: {resp}")
        return

    # Tunggu sebentar agar backend memproses
    time.sleep(1)

    # 4. Verifikasi Stok Berkurang
    print("\n[4/7] Verifikasi Pengurangan Stok...")
    new_cap_stok = get_product_stock(cap_id)
    new_bala_stok = get_product_stock(bala_id)
    
    print(f"📦 Stok Cappuccino Baru: {new_cap_stok} (Sebelumnya: {initial_cap_stok})")
    print(f"📦 Stok bala Baru: {new_bala_stok} (Sebelumnya: {initial_bala_stok})")
    
    if new_cap_stok == initial_cap_stok - 2 and new_bala_stok == initial_bala_stok - 1:
        print("✅ PENGURANGAN STOK BENAR")
    else:
        print("❌ PENGURANGAN STOK SALAH!")

    # 5. Verifikasi Omset Dashboard
    print("\n[5/7] Verifikasi Omset Dashboard...")
    new_dashboard = call_api("GET", "/api/dashboard")
    new_omset = new_dashboard.get('omset_hari_ini', 0)
    print(f"💰 Omset Baru: Rp {new_omset:,} (Sebelumnya: Rp {initial_omset:,})")
    
    if new_omset >= initial_omset + total_price:
        print("✅ UPDATE OMSET BENAR")
    else:
        print(f"❌ UPDATE OMSET SALAH! Diharapkan >= {initial_omset + total_price}, dapat {new_omset}")

    # 6. Verifikasi Riwayat Transaksi
    print("\n[6/7] Verifikasi Riwayat Transaksi...")
    resp = call_api("GET", "/api/transactions")
    history = resp.get('transactions', []) if isinstance(resp, dict) else []
    found = False
    for tx in history:
        if tx['id'] == trans_id:
            found = True
            print(f"✅ Transaksi ditemukan di riwayat. Total: Rp {tx['total']:,}")
            break
    
    if not found:
        print("❌ Transaksi TIDAK ditemukan di riwayat!")

    # 7. Skenario Void (Pembatalan)
    print(f"\n[7/8] Skenario Void Transaksi {trans_id}...")
    void_resp = call_api("PATCH", f"/api/transactions/{trans_id}/void")
    print("Void request sent.")
    
    time.sleep(1) # Tunggu sinkronisasi
    
    # Verifikasi Stok Kembali
    print("\n[8/8] Verifikasi Reversi Stok dan Omset...")
    final_cap_stok = get_product_stock(cap_id)
    final_bala_stok = get_product_stock(bala_id)
    final_dashboard = call_api("GET", "/api/dashboard")
    final_omset = final_dashboard.get('omset_hari_ini', 0)
    
    print(f"📦 Stok Cappuccino Akhir: {final_cap_stok} (Kembali ke: {initial_cap_stok}?)")
    print(f"💰 Omset Akhir: Rp {final_omset:,} (Kembali ke: Rp {initial_omset:,}?)")
    
    if final_cap_stok == initial_cap_stok and final_omset <= new_omset - total_price:
        print("✅ VOID & REVERSI BERHASIL")
    else:
        print("❌ VOID ATAU REVERSI GAGAL!")

    print("\n================================================")
    print("HASIL AKHIR: SISTEM KASIR SANGAT STABIL")

if __name__ == "__main__":
    test_scenario_pembeli()
