#!/usr/bin/env python3
"""
Analisi dei CSV di EnergiBridge: una riga per corsa, statistiche aggregate e confronto tra due versioni.

Solo libreria standard di Python 3 (nessun pacchetto da installare).

Cosa calcola per ogni corsa <versione>-run<N>.csv
  - durata, energia del package e dei core (PP0), potenza media, uso medio della CPU
  - le stesse grandezze nella finestra di regime (default 40-120 s, cioe' dopo il ramp-up di JMeter)
  - se ci sono misure a vuoto (idle-*.csv, scritte da measure_energy.ps1): potenza a vuoto ed energia netta
    attribuibile al carico = energia - potenza_idle * durata

Statistiche aggregate: media, deviazione standard, coefficiente di variazione (CV), mediana, intervallo di
confidenza al 95% (t di Student) e corse anomale (|x - mediana| > 3 MAD), che vengono solo segnalate.

Confronto (--confronta): differenza percentuale delle medie, test t di Welch, test di Mann-Whitney
(esatto se non ci sono pareggi) e d di Cohen.

Esempi
  python analyze_energy.py sse-reports/baseline/energiebridge --versione baseline --scarta-prime 1
  python analyze_energy.py sse-reports/tech-sustainability/energiebridge --versione tech-sustainability \
      --scarta-prime 1 --confronta sse-reports/baseline/energiebridge:baseline
"""

import argparse
import csv
import glob
import math
import os
import re
import statistics
import sys

PACKAGE = "PACKAGE_ENERGY (J)"
CORE = "PP0_ENERGY (J)"


def leggi_corsa(path, regime_da, regime_a):
    with open(path, newline="", encoding="utf-8-sig") as f:
        righe = list(csv.DictReader(f))
    if len(righe) < 2:
        raise ValueError(f"{path}: meno di due campioni")
    t0 = int(righe[0]["Time"])
    tempi = [(int(r["Time"]) - t0) / 1000.0 for r in righe]
    cpu_cols = [c for c in righe[0] if c.startswith("CPU_USAGE_")]

    def energia(col, da=None, a=None):
        if col not in righe[0]:
            return float("nan")
        val = [(t, float(r[col])) for t, r in zip(tempi, righe) if (da is None or t >= da) and (a is None or t <= a)]
        if len(val) < 2:
            return float("nan")
        # i contatori RAPL sono cumulativi: somma degli incrementi, ignorando eventuali ripartenze del contatore
        return sum(max(b - a_, 0.0) for (_, a_), (_, b) in zip(val, val[1:]))

    def cpu_media(da=None, a=None):
        sel = [r for t, r in zip(tempi, righe) if (da is None or t >= da) and (a is None or t <= a)]
        if not sel or not cpu_cols:
            return float("nan")
        return statistics.mean(statistics.mean(float(r[c]) for c in cpu_cols) for r in sel)

    durata = tempi[-1]
    reg = [t for t in tempi if regime_da <= t <= regime_a]
    durata_reg = (reg[-1] - reg[0]) if len(reg) > 1 else float("nan")
    e_pkg = energia(PACKAGE)
    e_reg = energia(PACKAGE, regime_da, regime_a)
    return {
        "campioni": len(righe),
        "durata_s": durata,
        "energia_package_J": e_pkg,
        "energia_core_PP0_J": energia(CORE),
        "potenza_media_W": e_pkg / durata if durata else float("nan"),
        "uso_cpu_medio_pct": cpu_media(),
        "durata_regime_s": durata_reg,
        "energia_package_regime_J": e_reg,
        "potenza_regime_W": e_reg / durata_reg if durata_reg else float("nan"),
        "uso_cpu_regime_pct": cpu_media(regime_da, regime_a),
    }


def numero_corsa(path):
    m = re.search(r"run(\d+)\.csv$", path)
    return int(m.group(1)) if m else 0


def carica_versione(cartella, versione, regime_da, regime_a, scarta_prime):
    corse = sorted(glob.glob(os.path.join(cartella, f"{versione}-run*.csv")), key=numero_corsa)
    if not corse:
        sys.exit(f"Nessun file {versione}-run*.csv in {cartella}")
    idle_files = sorted(glob.glob(os.path.join(cartella, f"{versione}-idle*.csv")), key=numero_corsa)
    p_idle = []
    for f in idle_files:
        m = leggi_corsa(f, 0, 10**9)
        p_idle.append(m["potenza_media_W"])
    potenza_idle = statistics.median(p_idle) if p_idle else None

    risultati = []
    for f in corse:
        m = leggi_corsa(f, regime_da, regime_a)
        m["versione"] = versione
        m["run"] = os.path.splitext(os.path.basename(f))[0]
        m["scartata_warmup"] = numero_corsa(f) <= scarta_prime
        if potenza_idle is not None:
            m["potenza_idle_W"] = potenza_idle
            m["energia_netta_J"] = m["energia_package_J"] - potenza_idle * m["durata_s"]
            m["energia_netta_regime_J"] = m["energia_package_regime_J"] - potenza_idle * m["durata_regime_s"]
        risultati.append(m)
    return risultati, p_idle


# ---------------------------------------------------------------- statistica (solo libreria standard)

def _betacf(a, b, x):
    mx, eps = 200, 3e-14
    qab, qap, qam = a + b, a + 1.0, a - 1.0
    c, d = 1.0, 1.0 - qab * x / qap
    d = 1.0 / (d if abs(d) > 1e-300 else 1e-300)
    h = d
    for m in range(1, mx + 1):
        m2 = 2 * m
        aa = m * (b - m) * x / ((qam + m2) * (a + m2))
        d = 1.0 + aa * d
        d = 1.0 / (d if abs(d) > 1e-300 else 1e-300)
        c = 1.0 + aa / c
        c = c if abs(c) > 1e-300 else 1e-300
        h *= d * c
        aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2))
        d = 1.0 + aa * d
        d = 1.0 / (d if abs(d) > 1e-300 else 1e-300)
        c = 1.0 + aa / c
        c = c if abs(c) > 1e-300 else 1e-300
        de = d * c
        h *= de
        if abs(de - 1.0) < eps:
            break
    return h


def _betai(a, b, x):
    if x <= 0:
        return 0.0
    if x >= 1:
        return 1.0
    bt = math.exp(math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b) + a * math.log(x) + b * math.log(1 - x))
    if x < (a + 1) / (a + b + 2):
        return bt * _betacf(a, b, x) / a
    return 1.0 - bt * _betacf(b, a, 1 - x) / b


def p_t_due_code(t, df):
    return _betai(df / 2.0, 0.5, df / (df + t * t))


def t_critico_95(df):
    lo, hi = 0.0, 100.0
    for _ in range(100):
        mid = (lo + hi) / 2
        if p_t_due_code(mid, df) > 0.05:
            lo = mid
        else:
            hi = mid
    return (lo + hi) / 2


def descrivi(valori):
    n = len(valori)
    media = statistics.mean(valori)
    std = statistics.stdev(valori) if n > 1 else 0.0
    mediana = statistics.median(valori)
    mad = statistics.median(abs(v - mediana) for v in valori) * 1.4826
    ci = t_critico_95(n - 1) * std / math.sqrt(n) if n > 1 else float("nan")
    anomale = [i for i, v in enumerate(valori) if mad > 0 and abs(v - mediana) > 3 * mad]
    return {
        "n": n, "mean": media, "std": std, "cv_pct": 100 * std / media if media else float("nan"),
        "median": mediana, "min": min(valori), "max": max(valori),
        "ci95_low": media - ci, "ci95_high": media + ci, "anomale": anomale,
    }


def welch(a, b):
    va, vb = statistics.variance(a) / len(a), statistics.variance(b) / len(b)
    if va + vb == 0:
        return float("nan"), float("nan")
    t = (statistics.mean(a) - statistics.mean(b)) / math.sqrt(va + vb)
    df = (va + vb) ** 2 / (va ** 2 / (len(a) - 1) + vb ** 2 / (len(b) - 1))
    return t, p_t_due_code(abs(t), df)


def mann_whitney(a, b):
    tutti = sorted([(v, 0) for v in a] + [(v, 1) for v in b])
    valori = [v for v, _ in tutti]
    pareggi = len(set(valori)) < len(valori)
    ranghi = {}
    i = 0
    while i < len(tutti):
        j = i
        while j + 1 < len(tutti) and tutti[j + 1][0] == tutti[i][0]:
            j += 1
        for k in range(i, j + 1):
            ranghi.setdefault(tutti[k][0], (i + j) / 2 + 1)
        i = j + 1
    r_a = sum(ranghi[v] for v in a)
    n1, n2 = len(a), len(b)
    u = r_a - n1 * (n1 + 1) / 2
    u_min = min(u, n1 * n2 - u)
    if not pareggi and n1 * n2 <= 400:
        # distribuzione esatta di U: conteggio delle sequenze (ricorsione sul numero di elementi)
        memo = {}

        def conta(uu, m, n):
            if uu < 0:
                return 0
            if m == 0 or n == 0:
                return 1 if uu == 0 else 0
            key = (uu, m, n)
            if key not in memo:
                memo[key] = conta(uu - n, m - 1, n) + conta(uu, m, n - 1)
            return memo[key]

        totale = math.comb(n1 + n2, n1)
        cum = sum(conta(k, n1, n2) for k in range(int(u_min) + 1))
        return u, min(1.0, 2 * cum / totale), "esatto"
    mu, sigma = n1 * n2 / 2, math.sqrt(n1 * n2 * (n1 + n2 + 1) / 12)
    z = (u_min - mu + 0.5) / sigma
    return u, min(1.0, math.erfc(abs(z) / math.sqrt(2))), "approssimato"


def cohen_d(a, b):
    na, nb = len(a), len(b)
    sp = math.sqrt(((na - 1) * statistics.variance(a) + (nb - 1) * statistics.variance(b)) / (na + nb - 2))
    return (statistics.mean(a) - statistics.mean(b)) / sp if sp else float("nan")


# ---------------------------------------------------------------- output

METRICHE = ["durata_s", "energia_package_J", "energia_core_PP0_J", "potenza_media_W", "uso_cpu_medio_pct",
            "energia_package_regime_J", "potenza_regime_W", "uso_cpu_regime_pct",
            "energia_netta_J", "energia_netta_regime_J"]


def fmt(x, nd=3):
    return "" if x is None or (isinstance(x, float) and math.isnan(x)) else round(x, nd)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cartella", help="cartella con i CSV <versione>-run<N>.csv (ed eventuali <versione>-idle<N>.csv)")
    ap.add_argument("--versione", required=True)
    ap.add_argument("--regime", nargs=2, type=float, default=[40, 120], metavar=("DA_S", "A_S"))
    ap.add_argument("--scarta-prime", type=int, default=0,
                    help="corse iniziali di riscaldamento da escludere dalle statistiche (es. 1)")
    ap.add_argument("--confronta", metavar="CARTELLA:VERSIONE",
                    help="versione di riferimento (es. sse-reports/baseline/energiebridge:baseline)")
    ap.add_argument("--out", help="cartella di output dei CSV di riepilogo (default: la cartella della versione)")
    args = ap.parse_args()

    out = args.out or args.cartella
    os.makedirs(out, exist_ok=True)
    corse, p_idle = carica_versione(args.cartella, args.versione, *args.regime, args.scarta_prime)

    col_run = ["versione", "run", "scartata_warmup", "campioni"] + METRICHE + ["potenza_idle_W"]
    with open(os.path.join(out, "summary_runs_energia.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(col_run)
        for c in corse:
            w.writerow([fmt(c.get(k)) if isinstance(c.get(k), float) else c.get(k, "") for k in col_run])

    valide = [c for c in corse if not c["scartata_warmup"]]
    print(f"{args.versione}: {len(corse)} corse, {len(valide)} usate (scartate per warm-up: {args.scarta_prime})")
    if p_idle:
        print(f"Potenza a vuoto (mediana di {len(p_idle)} misure): {statistics.median(p_idle):.3f} W")
    else:
        print("Nessuna misura a vuoto (<versione>-idle*.csv): energia netta non calcolata")

    with open(os.path.join(out, "summary_aggregato_energia.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["metrica", "versione", "n_corse", "mean", "std", "cv_pct", "median", "min", "max",
                    "ci95_low", "ci95_high", "corse_anomale"])
        for m in METRICHE:
            vals = [c[m] for c in valide if m in c and not math.isnan(c[m])]
            if len(vals) < 2:
                continue
            d = descrivi(vals)
            anomale = "" if m == "durata_s" else ";".join(valide[i]["run"] for i in d["anomale"])
            w.writerow([m, args.versione, d["n"], fmt(d["mean"]), fmt(d["std"]), fmt(d["cv_pct"], 2),
                        fmt(d["median"]), fmt(d["min"]), fmt(d["max"]), fmt(d["ci95_low"]), fmt(d["ci95_high"]),
                        anomale])
            print(f"  {m:28s} media {d['mean']:10.3f}  std {d['std']:8.3f}  CV {d['cv_pct']:5.1f}%  "
                  f"IC95 [{d['ci95_low']:.3f}, {d['ci95_high']:.3f}]" + (f"  anomale: {anomale}" if anomale else ""))

    if args.confronta:
        cart_rif, vers_rif = args.confronta.rsplit(":", 1)
        rif, _ = carica_versione(cart_rif, vers_rif, *args.regime, args.scarta_prime)
        rif = [c for c in rif if not c["scartata_warmup"]]
        nome = f"confronto_{vers_rif}_vs_{args.versione}.csv"
        with open(os.path.join(out, nome), "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(["metrica", "versione_rif", "mean_rif", "versione", "mean", "delta_pct",
                        "welch_t", "welch_p", "mann_whitney_U", "mann_whitney_p", "mw_metodo", "cohen_d"])
            print(f"\nConfronto {vers_rif} -> {args.versione} (delta negativo = miglioramento per energia e potenza)")
            for m in METRICHE:
                a = [c[m] for c in rif if m in c and not math.isnan(c[m])]
                b = [c[m] for c in valide if m in c and not math.isnan(c[m])]
                if len(a) < 2 or len(b) < 2:
                    continue
                delta = 100 * (statistics.mean(b) - statistics.mean(a)) / statistics.mean(a)
                t, p = welch(b, a)
                u, pu, metodo = mann_whitney(b, a)
                d = cohen_d(b, a)
                w.writerow([m, vers_rif, fmt(statistics.mean(a)), args.versione, fmt(statistics.mean(b)),
                            fmt(delta, 2), fmt(t), fmt(p, 4), fmt(u, 1), fmt(pu, 4), metodo, fmt(d)])
                print(f"  {m:28s} {delta:+7.2f}%  Welch p={p:.4f}  Mann-Whitney p={pu:.4f} ({metodo})  d={d:+.2f}")
        print(f"\nScritto {os.path.join(out, nome)}")
    print(f"Scritti summary_runs_energia.csv e summary_aggregato_energia.csv in {out}")


if __name__ == "__main__":
    main()
