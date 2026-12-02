"""
Practica 3 - Ejercicio 2: Trafico Nagel-Schreckenberg (diagrama fundamental)
Analisis de trafico_resultados.csv (BehaviorSpace, formato Table)
Se usan los promedios de los ticks 101-300 (se descartan 100 ticks de calentamiento).
"""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

pd.set_option("display.width", 140)
pd.set_option("display.max_columns", 20)

carpeta = Path(__file__).parent
df = pd.read_csv(carpeta / "trafico_resultados.csv", skiprows=6)
df["densidad"] = df["num_coches"] / 100
print(f"Corridas: {df['[run number]'].nunique()}\n")

res = df.groupby(["p_frenado", "densidad"]).agg(
    vel_media=("velocidad_estacionaria", "mean"), vel_std=("velocidad_estacionaria", "std"),
    flujo_media=("flujo_estacionario", "mean"), flujo_std=("flujo_estacionario", "std")).reset_index()
print("=== Media y DE por p_frenado y densidad (30 replicas) ===")
print(res.round(3).to_string(index=False), "\n")

estilos = {0.0: ("o-", "#2ca02c", "p_frenado = 0.0 (ideal)"), 0.3: ("s-", "#d62728", "p_frenado = 0.3 (real)")}
# Grafica 1: densidad vs velocidad promedio
fig, ax = plt.subplots(figsize=(7, 4.5))
for p, g in res.groupby("p_frenado"):
    m, c, l = estilos[p]
    ax.errorbar(g["densidad"], g["vel_media"], yerr=g["vel_std"], fmt=m, color=c, capsize=4, label=l)
ax.set_xlabel("densidad (coches / celda)"); ax.set_ylabel("velocidad promedio (celdas/tick)")
ax.set_title("Diagrama fundamental: velocidad vs densidad"); ax.grid(alpha=0.3); ax.legend()
fig.tight_layout(); fig.savefig(carpeta / "grafica1_velocidad.png", dpi=150)
# Grafica 2: densidad vs flujo
fig, ax = plt.subplots(figsize=(7, 4.5))
for p, g in res.groupby("p_frenado"):
    m, c, l = estilos[p]
    ax.errorbar(g["densidad"], g["flujo_media"], yerr=g["flujo_std"], fmt=m, color=c, capsize=4, label=l)
ax.set_xlabel("densidad (coches / celda)"); ax.set_ylabel("flujo vehicular (densidad x velocidad)")
ax.set_title("Diagrama fundamental: flujo vs densidad"); ax.grid(alpha=0.3); ax.legend()
fig.tight_layout(); fig.savefig(carpeta / "grafica2_flujo.png", dpi=150)
print("Graficas guardadas: grafica1_velocidad.png, grafica2_flujo.png\n")

# ---------------------------------------------------------------------
# RESPUESTAS
# 1. Capacidad critica: con conductores ideales el flujo maximo (0.80) se da en
#    densidad 0.20; con p_frenado = 0.3 el maximo (~0.46) se alcanza ya en 0.10.
#    Por encima de esas densidades el flujo cae: aparecen atascos fantasma.
#    (Teoricamente, con vmax = 5 el pico ideal esta en 1/(vmax+1) = 0.167.)
# 2. La aleatoriedad reduce la capacidad maxima de la via en ~40% y desplaza el
#    pico a densidades menores. Con p = 0.0 el sistema es deterministico (DE = 0
#    entre replicas); con p = 0.3 aparece variabilidad entre replicas y los
#    frenazos espontaneos generan ondas de atasco que viajan hacia atras.
# ---------------------------------------------------------------------
print("=== RESPUESTAS ===")
for p, g in res.groupby("p_frenado"):
    fila = g.loc[g["flujo_media"].idxmax()]
    print(f"p_frenado = {p}: flujo maximo = {fila['flujo_media']:.3f} en densidad = {fila['densidad']:.2f} "
          f"(DE promedio del flujo = {g['flujo_std'].mean():.4f})")
q0 = res[res.p_frenado == 0]["flujo_media"].max(); q3 = res[res.p_frenado == 0.3]["flujo_media"].max()
print(f"La aleatoriedad reduce la capacidad maxima en {100*(1-q3/q0):.1f}%.")
