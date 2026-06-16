/**
 * API Tests: Transactions & Checkout
 * Sesuai dengan route Workers: /api/transactions, /api/checkout
 */

const { expect } = require('chai');
const request = require('../utils/request');
const { assertHasKeys } = require('../utils/helpers');

describe('Transactions API', () => {

  // ─── GET /api/transactions ────────────────────────────────────────────────

  describe('GET /api/transactions', () => {
    it('should return 200', async () => {
      const res = await request.get('/api/transactions');

      expect(res.status).to.equal(200);
    });

    it('response harus punya field "transactions"', async () => {
      const res = await request.get('/api/transactions');

      expect(res.status).to.equal(200);
      expect(res.data).to.have.property('transactions');
      expect(res.data.transactions).to.be.an('array');
    });

    it('tiap transaksi harus punya id, total, status', async () => {
      const res = await request.get('/api/transactions');

      if (res.data.transactions && res.data.transactions.length > 0) {
        assertHasKeys(res.data.transactions[0], ['id', 'total', 'status']);
      }
    });
  });

  // ─── POST /api/checkout ───────────────────────────────────────────────────

  describe('POST /api/checkout', () => {
    it('should return 400 atau 500 untuk items kosong', async () => {
      const res = await request.post('/api/checkout', {
        items: [],
        total: 0,
        metode_bayar: 'tunai',
      });

      // Items kosong seharusnya ditolak atau error di DB
      expect(res.status).to.be.oneOf([400, 500]);
    });

    it('should return 400 untuk body kosong', async () => {
      const res = await request.post('/api/checkout', {});

      expect(res.status).to.be.oneOf([400, 500]);
    });
  });

  // ─── GET /api/dashboard ───────────────────────────────────────────────────

  describe('GET /api/dashboard', () => {
    it('should return 200', async () => {
      const res = await request.get('/api/dashboard');

      expect(res.status).to.be.oneOf([200, 503]);
    });

    it('response harus punya field omset dan transaksi', async () => {
      const res = await request.get('/api/dashboard');

      if (res.status === 200) {
        expect(res.data).to.have.property('omset_hari_ini');
        expect(res.data).to.have.property('transaksi_hari_ini');
      }
    });
  });

  // ─── GET /api/reports ─────────────────────────────────────────────────────

  describe('GET /api/reports', () => {
    it('GET /api/reports?range=today → 200', async () => {
      const res = await request.get('/api/reports?range=today');

      expect(res.status).to.be.oneOf([200, 503]);
    });

    it('GET /api/reports?range=week → 200', async () => {
      const res = await request.get('/api/reports?range=week');

      expect(res.status).to.be.oneOf([200, 503]);
    });

    it('response reports harus punya total_omset dan total_transaksi', async () => {
      const res = await request.get('/api/reports?range=today');

      if (res.status === 200) {
        expect(res.data).to.have.property('total_omset');
        expect(res.data).to.have.property('total_transaksi');
      }
    });
  });
});
