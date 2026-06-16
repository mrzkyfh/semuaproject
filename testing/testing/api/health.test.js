/**
 * API Tests: Health Check
 * Verifies the API server is reachable and responding correctly.
 */

const { expect } = require('chai');
const request = require('../utils/request');

describe('Health Check', () => {
  it('GET / should return 200', async () => {
    const res = await request.get('/');

    expect(res.status).to.equal(200);
  });

  it('GET / should return status "ok"', async () => {
    const res = await request.get('/');

    expect(res.data).to.have.property('status');
    expect(res.data.status).to.equal('ok');
  });

  it('GET / should return message and version', async () => {
    const res = await request.get('/');

    expect(res.data).to.have.property('message');
    expect(res.data).to.have.property('version');
    expect(res.data.message).to.include('OmzetAi');
  });
});
