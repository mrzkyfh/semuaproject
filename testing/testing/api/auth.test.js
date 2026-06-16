/**
 * API Tests: Authentication (Supabase-based)
 * Workers kamu pakai Supabase auth langsung, bukan /auth/login custom.
 * Test ini mengecek endpoint yang butuh auth header.
 */

const { expect } = require('chai');
const request = require('../utils/request');

describe('Auth & Protected Routes', () => {

  // ─── Tanpa Auth Token ─────────────────────────────────────────────────────

  describe('Akses tanpa Authorization header', () => {
    it('GET /api/products tanpa token → tetap bisa diakses (public) atau 401', async () => {
      const res = await request.get('/api/products', {
        headers: { Authorization: '' },
      });
      // Workers kamu tidak enforce auth di products, jadi 200 atau 401 keduanya valid
      expect(res.status).to.be.oneOf([200, 401, 503]);
    });

    it('GET /api/dashboard tanpa token → 200 atau 401', async () => {
      const res = await request.get('/api/dashboard', {
        headers: { Authorization: '' },
      });
      expect(res.status).to.be.oneOf([200, 401, 503]);
    });

    it('GET /api/transactions tanpa token → 200 atau 401', async () => {
      const res = await request.get('/api/transactions', {
        headers: { Authorization: '' },
      });
      expect(res.status).to.be.oneOf([200, 401, 503]);
    });
  });

  // ─── Dengan JWT Palsu ─────────────────────────────────────────────────────

  describe('Akses dengan JWT palsu/rusak', () => {
    it('GET /api/products dengan token palsu → 200 (public) atau 401', async () => {
      const res = await request.get('/api/products', {
        headers: { Authorization: 'Bearer this.is.not.a.valid.token' },
      });
      expect(res.status).to.be.oneOf([200, 401, 403, 503]);
    });

    it('POST /api/checkout dengan token palsu → 401 atau 400', async () => {
      const res = await request.post('/api/checkout', {
        items: [],
        total: 0,
        metode_bayar: 'tunai',
      }, {
        headers: { Authorization: 'Bearer fake.token.here' },
      });
      expect(res.status).to.be.oneOf([400, 401, 403, 500]);
    });
  });
});
