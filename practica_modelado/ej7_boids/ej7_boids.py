"""
Practica 3 - Ejercicio 7: Boids (transicion orden-desorden)
Analisis de boids_resultados.csv (BehaviorSpace, formato Table)
"""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

pd.set_option("display.width", 140)
pd.set_option("display.max_columns", 20)

carpeta = Path(__file__).parent
df = pd.read_csv(carpeta / "boids_resultados.csv", skiprows=6)
res = df.groupby("peso_alineacion").agg(
    polarizacion_media=("polarizacion", "mean"), polarizacion_std=("polarizacion", "std"),
    vecinos_media=("vecinos_promedio", "mean"), vecinos_std=("vecinos_promedio", "std"))
print("=== Resumen por peso_alineacion (30 replicas, 500 ticks) ===")
print(res.round(3), "\n")

fig, ax = plt.subplots(figsize=(7, 4.5))
ax.errorbar(res.index, res["polarizacion_media"], yerr=res["polarizacion_std"], fmt="o-", capsize=4, color="#d62728")
ax.axhline(0.85, ls="--", color="gray", label="polarizacion = 0.85")
ax.set_xlabel("peso_alineacion"); ax.set_ylabel("polarizacion (media ± DE)"); ax.set_ylim(0, 1.05)
ax.set_title("Transicion orden-desorden"); ax.grid(alpha=0.3); ax.legend()
fig.tight_layout(); fig.savefig(carpeta / "grafica1_polarizacion.png", dpi=150)
fig, ax = plt.subplots(figsize=(7, 4.5))
ax.errorbar(res.index, res["vecinos_media"], yerr=res["vecinos_std"], fmt="s-", capsize=4, color="#1f77b4")
ax.set_xlabel("peso_alineacion"); ax.set_ylabel("vecinos promedio en radio 5 (media ± DE)")
ax.set_title("Agrupamiento segun el peso de alineacion"); ax.grid(alpha=0.3)
fig.tight_layout(); fig.savefig(carpeta / "grafica2_vecinos.png", dpi=150)
print("Graficas guardadas: grafica1_polarizacion.png, grafica2_vecinos.png\n")

# ---------------------------------------------------------------------
# RESPUESTAS
# 1. La polarizacion supera 0.85 a partir de peso_alineacion = 1.0 (0.92). En 0.6 ya
#    esta cerca (0.83) y la transicion fuerte ocurre entre 0.3 (0.45) y 0.6.
# 2. Con alineacion 0 y cohesion/separacion altas (ej. 3.0 y 3.0) los agentes se
#    atraen y repelen sin coordinar su rumbo: forman grupitos que giran y se
#    deshacen (remolinos / milling). La polarizacion queda cerca de 0 (~0.03-0.10)
#    porque las direcciones se cancelan, y los vecinos promedio son bajos (~4-6)
#    porque los grupos no logran mantenerse unidos al moverse en direcciones distintas.
# ---------------------------------------------------------------------
print("=== RESPUESTAS ===")
umbral = res[res["polarizacion_media"] > 0.85].index.min()
print(f"1) La bandada se sincroniza (polarizacion > 0.85) desde peso_alineacion = {umbral} "
      f"(polarizacion = {res.loc[umbral, 'polarizacion_media']:.3f}).")
print(f"2) Con alineacion 0: polarizacion = {res.loc[0.0, 'polarizacion_media']:.3f} y "
      f"vecinos promedio = {res.loc[0.0, 'vecinos_media']:.2f} (desorden y grupos pequenos).")
