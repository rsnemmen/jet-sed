#!/usr/bin/env python3
"""Plot jet SED from jet.dat with parameters from jet.par."""

import argparse
import re
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np

PARAM_LABELS = {
    'm':      ('M',        '×10⁶ M☉'),
    'dotmj':  ('ṁ_jet',    'Ṁ_Edd'),
    'p':      ('p',        ''),
    'epse':   ('ε_e',      ''),
    'epsb':   ('ε_B',      ''),
    'phi':    ('φ',        '°'),
    'gammaj': ('Γ_jet',    ''),
    'xie':    ('ξ_e',      ''),
    'z0':     ('z₀',       'r_s'),
    'theta':  ('θ',        '°'),
    'ti':     ('T_i',      'K'),
    'te':     ('T_e',      'K'),
    'beta':   ('β',        ''),
}


def parse_par(path):
    params = {}
    pat = re.compile(r'^\s*\$(\w+)\s*=\s*"([^"]+)"')
    with open(path) as f:
        for line in f:
            m = pat.match(line)
            if m:
                name, raw = m.group(1), m.group(2)
                if name in PARAM_LABELS:
                    try:
                        params[name] = float(raw.replace('d', 'e').replace('D', 'e'))
                    except ValueError:
                        params[name] = raw
    return params


def format_param(name, val):
    label, unit = PARAM_LABELS[name]
    if isinstance(val, float):
        if abs(val) >= 1e4 or (abs(val) < 1e-2 and val != 0):
            s = f'{val:.2e}'
        else:
            s = f'{val:.3g}'
    else:
        s = str(val)
    return f'{label} = {s} {unit}'.rstrip()


def plot_sed(data_path, par_path, out_path):
    data = np.genfromtxt(data_path)
    log_nu = data[:, 0]
    log_nulnu = data[:, 1]

    params = parse_par(par_path) if par_path else {}

    fig, ax = plt.subplots(figsize=(8, 6))
    ax.plot(log_nu, log_nulnu, '-', lw=1.5, color='steelblue')
    ax.set_xlim(8, 20)
    finite = log_nulnu[np.isfinite(log_nulnu)]
    if finite.size:
        lo, hi = finite.min(), finite.max()
        pad = max((hi - lo) * 0.1, 0.5)
        ax.set_ylim(lo - pad, hi + pad)
    ax.set_xlabel(r'$\log_{10}(\nu\;/\;\mathrm{Hz})$', fontsize=13)
    ax.set_ylabel(r'$\log_{10}(\nu L_\nu\;/\;\mathrm{erg\;s^{-1}})$', fontsize=13)
    ax.grid(True, alpha=0.3, lw=0.5)

    if params:
        lines = [format_param(k, v) for k, v in params.items() if k in PARAM_LABELS]
        box_text = '\n'.join(lines)
        ax.text(0.97, 0.03, box_text,
                transform=ax.transAxes,
                va='bottom', ha='right',
                fontsize=8, family='monospace',
                bbox=dict(boxstyle='round,pad=0.4', fc='white', ec='0.7', alpha=0.85))

    fig.tight_layout()
    fig.savefig(out_path, dpi=150, bbox_inches='tight')
    print(f'Saved {out_path}')


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('--data', default='jet.dat')
    p.add_argument('--par',  default='jet.par')
    p.add_argument('--out',  default='jet.png')
    args = p.parse_args()
    plot_sed(args.data, args.par, args.out)
