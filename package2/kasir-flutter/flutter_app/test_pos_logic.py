import json
import subprocess

BASE_URL = "https://omzetai-backend.mrzkyfh.workers.dev"

def call_api(method, path, data=None):
    cmd = ["curl", "-s", "-X", method, f"{BASE_URL}{path}"]
    if data:
        cmd += ["-H", "Content-Type: application/json", "-d", json.dumps(data)]
    
    result = subprocess.run(cmd, capture_output=True, text=True)
    try:
        return json.loads(result.stdout)
    except:
        return result.stdout

def test_pos_flow():
    print("--- TESTING POS FLOW ---")
    
    # 1. Get initial dashboard
    print("1. Fetching initial dashboard...")
    initial_data = call_api("GET", "/api/dashboard")
    initial_omset = initial_data.get('omset_hari_ini', 0)
    print(f"Initial Omset: {initial_omset}")

    # 2. Perform Checkout
    print("\n2. Performing checkout...")
    checkout_payload = {
        "items": [
            {"id": "f5755dd3-99cd-4b7a-bc20-57827c656b52", "qty": 1, "harga": 25000}
        ],
        "total": 25000,
        "metode_bayar": "tunai",
        "user_id": "60787942-b7cb-4a75-b83c-4db585917c56"
    }
    resp = call_api("POST", "/api/checkout", checkout_payload)
    if isinstance(resp, str) or 'transaction' not in resp:
        print(f"Checkout FAILED: {resp}")
        return
    transaction = resp.get('transaction', {})
    trans_id = transaction.get('id')
    print(f"Checkout SUCCESS. Trans ID: {trans_id}")

    # 3. Verify Dashboard Omset
    print("\n3. Verifying dashboard omset...")
    data = call_api("GET", "/api/dashboard")
    new_omset = data.get('omset_hari_ini', 0)
    print(f"New Omset: {new_omset}")
    
    # Note: If business_summary is a view, it should update.
    if new_omset >= initial_omset + 25000:
        print("OMSET CALCULATION CORRECT")
    else:
        print(f"OMSET CALCULATION DELAYED OR WRONG! Expected >= {initial_omset + 25000}, got {new_omset}")

    # 4. Add Expense
    print("\n4. Adding expense...")
    expense_payload = {
        "id": "test-exp-" + trans_id[:8],
        "user_id": "60787942-b7cb-4a75-b83c-4db585917c56",
        "kategori": "Operasional",
        "deskripsi": "Test Expense",
        "jumlah": 2000,
        "tanggal": "2026-05-06T00:00:00.000Z"
    }
    resp = call_api("POST", "/api/expenses", expense_payload)
    print("Expense added.")

    # 5. Verify Dashboard Net Profit
    print("\n5. Verifying net profit...")
    data = call_api("GET", "/api/dashboard")
    total_exp = data.get('total_pengeluaran', 0)
    omset_bersih = data.get('omset_bersih', 0)
    print(f"Total Expenses: {total_exp}")
    print(f"Omset Bersih: {omset_bersih}")
    
    # Check logic: Bersih = Omset - Pengeluaran
    expected_bersih = data.get('omset_hari_ini', 0) - total_exp
    if abs(omset_bersih - expected_bersih) < 1:
        print("NET PROFIT CALCULATION CORRECT")
    else:
        print(f"NET PROFIT CALCULATION WRONG! Expected {expected_bersih}, got {omset_bersih}")

    # 6. Void Transaction
    print(f"\n6. Voiding transaction {trans_id}...")
    resp = call_api("PATCH", f"/api/transactions/{trans_id}/void")
    print("Void request sent.")

    # 7. Final Dashboard Check
    print("\n7. Final dashboard check...")
    final_data = call_api("GET", "/api/dashboard")
    final_omset = final_data.get('omset_hari_ini', 0)
    print(f"Final Omset: {final_omset}")
    
    if final_omset <= new_omset - 25000:
        print("VOID LOGIC CORRECT (Omset decreased)")
    else:
        print(f"VOID LOGIC DELAYED OR WRONG! New: {new_omset}, Final: {final_omset}")

if __name__ == "__main__":
    test_pos_flow()
