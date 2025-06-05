import http from 'k6/http';
import { check, sleep } from 'k6';
import { SharedArray } from 'k6/data';
import { Counter, Rate, Trend } from 'k6/metrics';

// Метрики
const authRequests = new Counter('vault_auth_requests');
const authSuccesses = new Counter('vault_auth_successes');
const authFailures = new Counter('vault_auth_failures');
const authRate = new Rate('vault_auth_success_rate');
const authDuration = new Trend('vault_auth_duration');
const secretDuration = new Trend('vault_secret_duration');

// Конфигурация
const VAULT_ADDR = __ENV.VAULT_ADDR || 'https://vault.example.com';
const ROLE_READ = __ENV.VAULT_ROLE_READ || 'erp1-role-jwt-kep-prro-read';
const ROLE_WRITE = __ENV.VAULT_ROLE_WRITE || 'erp1-role-jwt-kep-prro-create-delete';

const MODE = __ENV.MODE || 'pos-read'; // pos-read | 1c-write | combined
const REQUESTS_TOTAL = parseInt(__ENV.REQUESTS_TOTAL || '1000');
const SECRET_WRITE_PREFIX = __ENV.SECRET_WRITE_PREFIX || '/v1/kv2/data/prro-kep/mod-secret-';
const SECRET_WRITE_COUNT = parseInt(__ENV.SECRET_WRITE_COUNT || '100');
const NUM_SECRETS = parseInt(__ENV.NUM_SECRETS || '1000');
const PRINT_SECRETS = __ENV.PRINT_SECRETS === 'true';

// JWT токены
const jwtTokensPOS = new SharedArray('jwt_tokens_pos', () =>
  open('./jwt_tokens.txt').split('\n').filter((t) => t.trim() !== '')
);

const jwtTokens1C = new SharedArray('jwt_tokens_1c', () => {
  try {
    return open('./jwt_tokens2.txt').split('\n').filter((t) => t.trim() !== '');
  } catch (err) {
    console.error('Ошибка загрузки jwt_token2.txt для 1C-MOD:', err);
    return [];
  }
});

export const options = {
  vus: 1,
  duration: '1m',
  thresholds: {
    http_req_duration: ['p(95)<2000'],
    vault_auth_success_rate: ['rate>0.95'],
    vault_secret_duration: ['p(90)<1000'],
  },
};

function getVaultToken(jwt, role) {
  const payload = { role, jwt };
  const params = { headers: { 'Content-Type': 'application/json' }, timeout: '30s' };

  authRequests.add(1);
  const start = Date.now();

  try {
    const res = http.post(`${VAULT_ADDR}/v1/auth/adfs-jwt/login`, JSON.stringify(payload), params);
    authDuration.add(Date.now() - start);

    const ok = check(res, {
      'auth 200': (r) => r.status === 200,
      'auth has token': (r) => {
        try {
          return JSON.parse(r.body)?.auth?.client_token;
        } catch { return false; }
      },
    });

    if (ok) {
      authSuccesses.add(1);
      authRate.add(true);
      return JSON.parse(res.body).auth.client_token;
    } else {
      authFailures.add(1);
      authRate.add(false);
      console.error(`Auth failed: ${res.status} ${res.body}`);
      return null;
    }
  } catch (e) {
    authFailures.add(1);
    authRate.add(false);
    console.error(`Auth error: ${e}`);
    return null;
  }
}

function readSecret(token, path) {
  const params = { headers: { 'X-Vault-Token': token }, timeout: '30s' };
  const start = Date.now();

  try {
    const res = http.get(`${VAULT_ADDR}${path}`, params);
    secretDuration.add(Date.now() - start);

    const ok = check(res, {
      'read 200': (r) => r.status === 200,
      'read has data': (r) => {
        try {
          return JSON.parse(r.body)?.data?.data;
        } catch { return false; }
      },
    });

    if (ok && PRINT_SECRETS) {
      try {
        const secret = JSON.parse(res.body).data.data;
        console.log(`Secret from ${path}:`, JSON.stringify(secret));
      } catch (e) {
        console.error(`Read parse error: ${e}`);
      }
    }

    return ok;
  } catch (e) {
    console.error(`Read error: ${e}`);
    return false;
  }
}

function writeSecret(token, path, payload) {
  const params = {
    headers: {
      'X-Vault-Token': token,
      'Content-Type': 'application/json'
    },
    timeout: '30s',
  };

  try {
    const res = http.post(`${VAULT_ADDR}${path}`, JSON.stringify({ data: payload }), params);

    console.log(`Secret writted`);

    return check(res, { 'write 200/204': (r) => [200, 204].includes(r.status) });
  } catch (e) {
    console.error(`Write error: ${e}`);
    return false;
  }
}

export default function () {
  const vuId = __VU;

  if (MODE === 'pos-read' || MODE === 'combined') {
    const jwtPOS = jwtTokensPOS[vuId % jwtTokensPOS.length];
    const tokenPOS = getVaultToken(jwtPOS, ROLE_READ);
    if (!tokenPOS) return;

    for (let i = 0; i < REQUESTS_TOTAL / __VU; i++) {
      const path = `/v1/kv2/data/prro-kep/thread-key-${Math.floor(Math.random() * NUM_SECRETS) + 1}`;
      readSecret(tokenPOS, path);
    }
  }

  if (MODE === '1c-write' || MODE === 'combined') {
    const jwt1C = jwtTokens1C[vuId % jwtTokens1C.length];
    const token1C = getVaultToken(jwt1C, ROLE_WRITE);
    if (!token1C) return;

    for (let i = 0; i < SECRET_WRITE_COUNT / __VU; i++) {
      const path = `${SECRET_WRITE_PREFIX}${vuId}-${i}`;
      const payload = { key: `val-${vuId}-${i}` };
      writeSecret(token1C, path, payload);
    }
  }
}

export function handleSummary(data) {
  const reqs = data.metrics.vault_auth_requests?.values?.count || 0;
  const ok = data.metrics.vault_auth_successes?.values?.count || 0;
  const fail = data.metrics.vault_auth_failures?.values?.count || 0;

  console.log('\n=== VAULT LOAD TEST SUMMARY ===');
  console.log(`Auth Requests: ${reqs}`);
  console.log(`Auth OK: ${ok}, Fail: ${fail}, Success Rate: ${reqs > 0 ? (ok / reqs * 100).toFixed(2) : 0}%`);

  if (data.metrics.vault_auth_duration?.values) {
    console.log(`Auth Avg: ${data.metrics.vault_auth_duration.values.avg.toFixed(2)} ms`);
    console.log(`Auth P95: ${data.metrics.vault_auth_duration.values['p(95)'].toFixed(2)} ms`);
  }

  if (data.metrics.vault_secret_duration?.values) {
    console.log(`Secret Avg: ${data.metrics.vault_secret_duration.values.avg.toFixed(2)} ms`);
    console.log(`Secret P95: ${data.metrics.vault_secret_duration.values['p(95)'].toFixed(2)} ms`);
  }

  return { 'vault-load-test-summary.json': JSON.stringify(data, null, 2) };
}
