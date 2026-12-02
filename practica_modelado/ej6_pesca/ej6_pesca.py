"""
Practica 3 - Ejercicio 6: Tragedia de los comunes (pesca)
Analisis de pesca_resultados.csv (BehaviorSpace con metricas en cada paso)
"""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

pd.set_option("display.width", 140)
pd.set_option("display.max_columns", 20)

carpeta = Path(__file__).parent
df = pd.read_csv(carpeta / "pesca_resultados.csv", skiprows=6)
bio = df.pivot_table(index="[step]", columns="cantidad-pesca", values="biomasa-porcentaje", aggfunc="mean")
cap = df.pivot_table(index="[step]", columns="cantidad-pesca", values="captura-tick", aggfunc="mean")
print("=== Biomasa total (% de la capacidad) promedio de 10 replicas ===")
print(bio.loc[[0, 50, 100, 200, 500, 1000]].round(1), "\n")
print("=== Captura por tick promedio ===")
print(cap.loc[[1, 50, 100, 200, 500, 1000]].round(0), "\n")
final = df[df["[step]"] == 1000].groupby("cantidad-pesca")[["biomasa-porcentaje", "riqueza-promedio", "patches-agotados"]].mean()
print("=== Estado final (tick 1000) ===")
print(final.round(1), "\n")

fig, axs = plt.subplots(1, 2, figsize=(11, 4.2))
for c in bio.columns:
    axs[0].plot(bio.index, bio[c], label=f"cantidad-pesca = {c}")
    axs[1].plot(cap.index, cap[c].rolling(10, min_periods=1).mean(), label=f"cantidad-pesca = {c}")
axs[0].set_title("Biomasa total del mar"); axs[0].set_xlabel("ticks"); axs[0].set_ylabel("% de la capacidad de carga")
axs[1].set_title("Captura total por tick (media movil 10)"); axs[1].set_xlabel("ticks"); axs[1].set_ylabel("unidades")
for a in axs: a.grid(alpha=0.3); a.legend(fontsize=8)
fig.tight_layout(); fig.savefig(carpeta / "grafica_biomasa_captura.png", dpi=150)
print("Grafica guardada: grafica_biomasa_captura.png")
