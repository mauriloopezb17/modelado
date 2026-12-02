"""
Practica 3 - Ejercicio 1: Segregacion espacial (Schelling)
Analisis de schelling_resultados.csv (BehaviorSpace, formato Table)
"""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

pd.set_option("display.width", 140)
pd.set_option("display.max_columns", 20)

carpeta = Path(__file__).parent
df = pd.read_csv(carpeta / "schelling_resultados.csv", skiprows=6)
print(f"Corridas: {df['[run number]'].nunique()}  |  Columnas: {list(df.columns)}\n")

# Media y desviacion estandar de las 30 replicas por umbral
res = df.groupby("umbral_similitud").agg(
    similitud_media=("%_similitud_real", "mean"), similitud_std=("%_similitud_real", "std"),
    ticks_media=("ticks", "mean"), ticks_std=("ticks", "std"),
    felices_media=("%_felices", "mean"))
print("=== Resumen por umbral (30 replicas) ===")
print(res.round(2), "\n")

# Grafica 1: umbral vs % similitud real, con barras de error y recta y = x
fig, ax = plt.subplots(figsize=(7, 4.5))
ax.errorbar(res.index, res["similitud_media"], yerr=res["similitud_std"], fmt="o-", capsize=4,
            color="#1f77b4", label="% similitud real (media ± DE)")
ax.plot([0, 100], [0, 100], "--", color="gray", label="referencia y = x")
ax.set_xlabel("umbral_similitud (%)"); ax.set_ylabel("% similitud real")
ax.set_title("Schelling: tolerancia individual vs. segregacion emergente")
ax.set_xlim(0, 90); ax.set_ylim(0, 105); ax.grid(alpha=0.3); ax.legend()
fig.tight_layout(); fig.savefig(carpeta / "grafica1_similitud.png", dpi=150)

# Grafica 2: umbral vs ticks de convergencia
fig, ax = plt.subplots(figsize=(7, 4.5))
ax.errorbar(res.index, res["ticks_media"], yerr=res["ticks_std"], fmt="s-", capsize=4, color="#d62728")
ax.axhline(500, ls=":", color="gray", label="limite 500 ticks")
ax.set_xlabel("umbral_similitud (%)"); ax.set_ylabel("ticks hasta converger (media ± DE)")
ax.set_title("Schelling: tiempo de convergencia")
ax.grid(alpha=0.3); ax.legend()
fig.tight_layout(); fig.savefig(carpeta / "grafica2_ticks.png", dpi=150)
print("Graficas guardadas: grafica1_similitud.png, grafica2_ticks.png\n")

# ---------------------------------------------------------------------
# RESPUESTAS
# 1. Con umbral 30% la similitud real promedio es ~73%: mas del doble de lo que
#    cada agente exige. Basta que unos pocos agentes infelices se muden para que
#    sus antiguos vecinos queden en minoria y tambien se muden (efecto cascada);
#    las decisiones individuales se refuerzan y la segregacion emerge a nivel macro.
# 2. El sistema colapsa con umbral 80%: ninguna replica converge en 500 ticks
#    (solo ~29% felices) y la similitud cae a ~61% porque los agentes se mudan sin parar.
#    Antes del colapso, el tiempo ya crece fuerte desde 60% (28 ticks) y 70% (45 ticks).
# ---------------------------------------------------------------------
r30 = res.loc[30]
print("=== RESPUESTAS ===")
print(f"1) Umbral 30%: similitud real promedio = {r30['similitud_media']:.1f}% "
      f"(± {r30['similitud_std']:.1f}), {r30['similitud_media']/30:.1f} veces la tolerancia individual.")
colapso = res[res["ticks_media"] >= 499].index.min()
print(f"2) El sistema colapsa en umbral = {colapso}%: no converge en 500 ticks "
      f"({res.loc[colapso, 'felices_media']:.1f}% felices al final).")
