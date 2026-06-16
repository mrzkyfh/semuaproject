"""
Scraper Cafe Bekasi dari Google Maps
Output: cafe_bekasi.csv (Nama, Alamat, Telepon, Rating, Total Review)
Requirements:
pip install playwright pandas
playwright install chromium
"""
import asyncio
import pandas as pd
import re
import time
from playwright.async_api import async_playwright
from fpdf import FPDF

def clean_text(text):
    return ''.join(c for c in str(text) if ord(c) < 128)
KEYWORDS = [
"cafe bekasi",
"coffee shop bekasi",
"kafe bekasi",
"kedai kopi bekasi",
"cafe di bekasi",
"kopi bekasi",
"warung kopi bekasi",
"restoran bekasi",
"coffee near bekasi",
"cafe near bekasi",
"kopi di bekasi",
"coffee bekasi jawa barat",
"cafe grand galaxy bekasi",
"cafe summarecon bekasi",
"cafe pekanbaru bekasi",
"cafe cibubur bekasi",
"cafe jati asih bekasi",
"cafe rawalumbu bekasi",
]
MAX_PER_KEYWORD = 50 # Ganti sesuai kebutuhan
async def scrape_google_maps(keyword: str, max_results: int):
    results = []
    async with async_playwright() as p:
        browser = await p.chromium.launch(headless=True)
        page = await browser.new_page()
        url = f"https://www.google.com/maps/search/{keyword.replace(' ', '+')}/"
        await page.goto(url, wait_until="domcontentloaded", timeout=60000)
        await page.wait_for_timeout(3000)
        # Scroll sidebar untuk load lebih banyak hasil
        for _ in range(20):
            await page.keyboard.press("End")
            await page.wait_for_timeout(1500)
        # Ambil semua listing
        listings = await page.query_selector_all('a[href*="/maps/place/"]')
        unique_links = []
        seen = set()
        for listing in listings:
            href = await listing.get_attribute("href")
            if href and href not in seen:
                seen.add(href)
                unique_links.append(href)
            if len(unique_links) >= max_results:
                break
        print(f"[{keyword}] Ditemukan {len(unique_links)} listing")
        for i, link in enumerate(unique_links):
            try:
                detail_page = await browser.new_page()
                await detail_page.goto(link, wait_until="domcontentloaded", timeout=60000)
                await detail_page.wait_for_timeout(2000)
                # Nama
                name = ""
                name_el = await detail_page.query_selector('h1[class*="DUwDvf"]')
                if name_el:
                    name = (await name_el.inner_text()).strip()
                # Alamat
                address = ""
                addr_el = await detail_page.query_selector(
                    'button[data-item-id="address"]'
                )
                if addr_el:
                    address = (await addr_el.inner_text()).strip()
                # Telepon
                phone = ""
                phone_el = await detail_page.query_selector(
                    'button[data-item-id*="phone"]'
                )
                if phone_el:
                    phone = (await phone_el.inner_text()).strip()
                    phone = re.sub(r"[^\d+\-() ]", "", phone).strip()
                # Rating
                rating = ""
                rating_el = await detail_page.query_selector(
                    'div[class*="F7nice"] span[aria-hidden="true"]'
                )
                if rating_el:
                    rating = (await rating_el.inner_text()).strip()
                # Total review
                reviews = ""
                review_el = await detail_page.query_selector(
                    'div[class*="F7nice"] span[aria-label*="ulasan"],'
                    'div[class*="F7nice"] span[aria-label*="review"]'
                )
                if review_el:
                    reviews = (await review_el.inner_text()).strip()
                    reviews = re.sub(r"[^\d]", "", reviews)
                if name:
                    results.append(
                        {
                            "Nama Cafe": name,
                            "Alamat": address,
                            "Telepon": phone,
                            "Rating": rating,
                            "Jumlah Review": reviews,
                            "Link Google Maps": link,
                        }
                    )
                print(f" [{i+1}] {name} | {phone} | Rating: {rating}")
                await detail_page.close()
                await asyncio.sleep(1) # Jeda biar ga ke-block
            except Exception as e:
                print(f" [ERROR] {link[:60]}... → {e}")
                await detail_page.close()
        await browser.close()
    return results
async def main():
    all_results = []
    for keyword in KEYWORDS:
        print(f"\n Scraping: '{keyword}'")
        data = await scrape_google_maps(keyword, MAX_PER_KEYWORD)
        all_results.extend(data)
    # Hapus duplikat berdasarkan nama + alamat
    df = pd.DataFrame(all_results)
    df.drop_duplicates(subset=["Nama Cafe", "Alamat"], inplace=True)
    df.reset_index(drop=True, inplace=True)
    
    # Generate PDF
    pdf = FPDF()
    pdf.add_page()
    pdf.set_font("Arial", size=12)
    pdf.cell(200, 10, txt="Daftar Cafe Bekasi", ln=True, align='C')
    pdf.ln(10)
    
    # Header
    pdf.set_font("Arial", 'B', 10)
    pdf.cell(50, 10, 'Nama Cafe', 1)
    pdf.cell(70, 10, 'Alamat', 1)
    pdf.cell(30, 10, 'Telepon', 1)
    pdf.cell(20, 10, 'Rating', 1)
    pdf.cell(20, 10, 'Jumlah Review', 1)
    pdf.ln()
    
    # Data
    pdf.set_font("Arial", size=8)
    for index, row in df.iterrows():
        pdf.cell(50, 10, clean_text(row['Nama Cafe'])[:20], 1)  # Potong jika terlalu panjang
        pdf.multi_cell(70, 10, clean_text(row['Alamat']), 1)
        pdf.cell(30, 10, clean_text(row['Telepon']), 1)
        pdf.cell(20, 10, clean_text(row['Rating']), 1)
        pdf.cell(20, 10, clean_text(row['Jumlah Review']), 1)
        pdf.ln()
    
    output_file = "cafe_bekasi.pdf"
    pdf.output(output_file)
    print(f"\n Selesai! Total: {len(df)} cafe unik")
    print(f" Tersimpan di: {output_file}")
if __name__ == "__main__":
    asyncio.run(main())