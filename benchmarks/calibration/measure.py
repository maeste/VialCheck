#!/usr/bin/env python3
import argparse, json, math, os, re, subprocess, sys, time

def nearest_rank_p95(values):
    if not values:
        return None
    s = sorted(values)
    k = math.ceil(0.95 * len(s))
    k = max(1, min(k, len(s)))
    return s[k - 1]

def parse_seconds(out):
    m = re.findall(r'([0-9]+(?:\.[0-9]+)?)\s*(ms|us|s)\b', out)
    if not m:
        return None
    v, unit = m[-1]
    v = float(v)
    if unit == 'ms': v /= 1000.0
    elif unit == 'us': v /= 1e6
    return v

def valid_repetitions(value):
    # bool is instance of int; reject explicitly
    if isinstance(value, bool):
        return None
    if isinstance(value, int) and value > 0:
        return value
    return None

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--workloads', default='benchmarks/calibration/workloads.json')
    ap.add_argument('--output', required=True)
    args = ap.parse_args()
    with open(args.workloads) as f:
        spec = json.load(f)
    results = []
    for w in spec['workloads']:
        name = w['name']
        kind = w.get('kind')
        # explicit unavailable workload
        if w.get('unavailable') or w.get('status') == 'unavailable':
            reason = w.get('reason') or w.get('unavailable_reason') or 'unavailable'
            results.append({'name': name, 'kind': kind, 'status': 'unavailable',
                            'reason': reason, 'n': 0, 'repetitions': None,
                            'p95_seconds': None, 'samples_seconds': [], 'errors': []})
            print(f'{name}: status=unavailable reason={reason}')
            continue
        reps_raw = w.get('repetitions', spec.get('repetitions', 5))
        reps = valid_repetitions(reps_raw)
        if reps is None:
            results.append({'name': name, 'kind': kind, 'status': 'invalid',
                            'reason': 'repetitions must be a positive integer',
                            'n': 0, 'repetitions': reps_raw if not isinstance(reps_raw, bool) else str(reps_raw),
                            'p95_seconds': None, 'samples_seconds': [], 'errors': []})
            print(f'{name}: status=invalid')
            continue
        samples = []
        errors = []
        for i in range(reps):
            t0 = time.perf_counter()
            try:
                r = subprocess.run(['bash', '-c', w['command']], capture_output=True, text=True, timeout=600)
                wall = time.perf_counter() - t0
                if r.returncode != 0:
                    stderr_tail = (r.stderr or '').strip().splitlines()
                    tail = '\n'.join(stderr_tail[-5:]) if stderr_tail else ''
                    errors.append(f'rep {i}: exit {r.returncode}' + (f': {tail}' if tail else ''))
                    continue
                samples.append(wall)
            except Exception as e:
                errors.append(f'rep {i}: {e}')
        n = len(samples)
        p95 = nearest_rank_p95(samples)
        status = 'ok' if n == reps else ('partial' if n > 0 else 'failed')
        results.append({'name': name, 'kind': kind, 'status': status,
                        'n': n, 'repetitions': reps, 'p95_seconds': p95,
                        'samples_seconds': samples, 'errors': errors})
        print(f'{name}: status={status} n={n}/{reps} p95={p95}')
    out = {'version': 1, 'host': spec.get('host'), 'ci': spec.get('ci'),
           'cache_state': spec.get('cache_state'), 'results': results}
    with open(args.output, 'w') as f:
        json.dump(out, f, indent=2)
    print('wrote', args.output)

if __name__ == '__main__':
    main()
