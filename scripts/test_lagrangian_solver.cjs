// Run with: node --test scripts/test_lagrangian_solver.cjs
const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const html = fs.readFileSync(path.join(__dirname, '../interactive/lagrangian_solver.html'), 'utf8');
const source = html.match(/<script>([\s\S]*?)<\/script>/)[1].split('\n(function () {')[0];
const context = vm.createContext({});
vm.runInContext(source, context);
const LS = context.LS;

const ALGOS = ['cfr+', 'omwu'];
const OPT = 2 / 3, EPS = 0.01;
const close = (x, y, tol = 1e-12) => assert(Math.abs(x - y) <= tol, x + ' vs ' + y);
const solved = (a, b) => { const m = LS.metrics(a, b); return m.sale >= OPT - EPS && m.gain <= EPS; };
const lambdaGame = lambda => ({kind: 'lambda', lambda});

// First iteration from which the average strategy stays within EPS of the optimal equilibrium.
function firstHit(game, algo, steps) {
  let s = LS.createSolver(game, algo), lastMiss = 0;
  for (let t = 1; t <= steps; t++) { s = LS.step(s); if (!solved(s.avgA, s.avgB)) lastMiss = t; }
  return lastMiss + 1;
}

test('car-sale utilities match the lecture example', () => {
  close(LS.uM(1, 0.5), OPT);
  close(Math.max(...LS.gains(1, 1)), 1 / 3);
  close(Math.max(...LS.gains(1, 0.5)), 0);
  assert.deepEqual(Array.from(LS.DEVIATIONS, d => d.id), ['obey', 'never', 'always', 'flip']);
  close(LS.gains(0.3, 0.8)[0], 0);
});

test('both Lagrangians have the documented payoff vectors', () => {
  const direct = LS.payoffs(1, 1, lambdaGame(2));
  close(direct[0], 1); close(direct[1], 1 - 2 / 3);
  const search = LS.payoffs(1, 0.5, {kind: 'tau', tau: 0.5});
  close(search[0], OPT - 0.5); close(search[1], 0);
});

test('a fresh solver starts from the uniform strategy', () => {
  for (const algo of ALGOS) {
    const s = LS.createSolver(lambdaGame(2), algo);
    assert.equal(s.t, 0); assert.equal(s.a, 0.5); assert.equal(s.b, 0.5);
    assert.deepEqual(Array.from(s.y), [0.25, 0.25, 0.25, 0.25]);
  }
});

test('step returns a new state and leaves its input unchanged', () => {
  const s = LS.createSolver(lambdaGame(2), 'cfr+'), copy = JSON.stringify(s);
  const next = LS.step(s);
  assert.notEqual(next, s); assert.equal(next.t, 1); assert.equal(JSON.stringify(s), copy);
  assert.equal(LS.run(s, 25).t, 25);
});

test('a multiplier below the threshold converges to a non-equilibrium', () => {
  for (const algo of ALGOS) {
    const s = LS.run(LS.createSolver(lambdaGame(0.5), algo), 5000);
    assert(Math.abs(s.avgA - 1) <= 0.02 && Math.abs(s.avgB - 1) <= 0.02, algo + ': ' + s.avgA + ', ' + s.avgB);
    assert(LS.metrics(s.avgA, s.avgB).gain > 0.3);
  }
});

test('multipliers above the threshold recover the optimal equilibrium', () => {
  for (const algo of ALGOS) for (const lambda of [2, 10, 100]) {
    const s = LS.run(LS.createSolver(lambdaGame(lambda), algo), 20000);
    assert(solved(s.avgA, s.avgB), algo + ' at ' + lambda + ': ' + JSON.stringify(LS.metrics(s.avgA, s.avgB)));
  }
});

test('optimistic multiplicative weights slows down as the multiplier grows', () => {
  const hits = [2, 10, 100].map(lambda => firstHit(lambdaGame(lambda), 'omwu', 20000));
  assert(hits[0] < hits[1] && hits[1] < hits[2], hits.join(', '));
  assert(hits[2] < 20000);
});

test('large multipliers keep every solver quantity finite', () => {
  for (const algo of ALGOS) {
    let s = LS.createSolver(lambdaGame(100), algo);
    for (let t = 0; t < 20000; t++) {
      s = LS.step(s);
      for (const v of [s.a, s.b, s.avgA, s.avgB, ...s.y, ...s.avgY]) assert(Number.isFinite(v) && v >= 0 && v <= 1, algo + ' t=' + t);
    }
    close(s.y.reduce((p, q) => p + q, 0), 1, 1e-9);
  }
});

test('regret matching falls back to uniform when no regret is positive', () => {
  assert.equal(LS.matchBinary([0, 0]), 0.5);
  assert.deepEqual(Array.from(LS.matchSimplex([0, 0, 0, 0])), [0.25, 0.25, 0.25, 0.25]);
  assert.equal(LS.matchBinary([3, 1]), 0.75);
  assert.deepEqual(Array.from(LS.matchSimplex([1, 0, 3, 0])), [0.25, 0, 0.75, 0]);
});

test('certificates bracket the closed-form value of the target game', () => {
  // Without the redundant obey action the target game has value 1/3 - tau/2: positive below 2/3, negative above.
  for (const algo of ALGOS) for (const tau of [0.25, 0.5, 0.9]) {
    const s = LS.run(LS.createSolver({kind: 'tau', tau}, algo), 5000), c = LS.certificate(s), value = 1 / 3 - tau / 2;
    assert(c.mediatorValue <= value + 1e-9 && value <= c.deviatorBound + 1e-9, algo + ' ' + tau + ': ' + JSON.stringify(c));
    assert(value - c.mediatorValue <= 0.01 && c.deviatorBound - value <= 0.01, algo + ' ' + tau + ': ' + JSON.stringify(c));
    let best = -Infinity;
    for (let i = 0; i <= 20; i++) for (let j = 0; j <= 20; j++) {
      const p = LS.payoffs(i / 20, j / 20, s.game);
      best = Math.max(best, p.reduce((sum, v, k) => sum + v * s.avgY[k], 0));
    }
    assert(c.deviatorBound >= best - 1e-12);
  }
});

test('a finished round keeps the solver state that decided it', () => {
  let s = LS.createSearch({algo: 'cfr+'});
  while (s.history.length === 0) s = LS.searchStep(s, 1);
  assert.equal(s.ended.t, s.history[0].iterations);
  assert.equal(s.ended.avgA, s.history[0].a); assert.equal(s.ended.avgB, s.history[0].b);
  assert.equal(s.solver.t, 0);
});

test('binary search returns an approximate equilibrium of near-optimal value', () => {
  for (const algo of ALGOS) {
    const r = LS.runSearch({algo});
    assert(r.done); assert.equal(r.history.length, 7);
    const m = LS.metrics(r.result.a, r.result.b);
    assert(m.gain <= EPS, algo + ' gain ' + m.gain);
    assert(m.sale >= OPT - EPS, algo + ' sale ' + m.sale);
    assert(r.lo >= OPT - EPS && r.hi <= OPT + 2 * EPS + 1 / 128, algo + ': [' + r.lo + ', ' + r.hi + ']');
    assert.equal(r.history[0].tau, 0.5); assert.equal(r.history[0].branch, 'high');
    assert.equal(r.history[1].tau, 0.75); assert.equal(r.history[1].branch, 'low');
    for (const row of r.history) assert(row.iterations >= 1 && row.iterations <= 20000);
  }
});

test('binary search advances in bounded chunks and stops when finished', () => {
  let s = LS.createSearch({algo: 'cfr+'}), calls = 0;
  assert.equal(s.tau, 0.5); assert.equal(s.round, 0); assert.equal(s.done, false);
  while (!s.done && calls++ < 100000) { const next = LS.searchStep(s, 50); assert(next.solver.t - (next.round === s.round ? s.solver.t : 0) <= 50); s = next; }
  assert(s.done);
  const copy = JSON.stringify(s);
  assert.equal(LS.searchStep(s, 100), s);
  assert.equal(JSON.stringify(s), copy);
  assert.equal(JSON.stringify(LS.runSearch({algo: 'cfr+'})), copy);
});

test('the page registers itself and embeds its assets', () => {
  const config = JSON.parse(fs.readFileSync(path.join(__dirname, '../html-export.json'), 'utf8'));
  assert.equal(config.interactive_pages['lagrangian-solver'], 'interactive/lagrangian_solver.html');
  assert(!/<script[^>]+src=|<link[^>]+href=|https?:\/\//.test(html.replace("'http://www.w3.org/2000/svg'", '')));
});
