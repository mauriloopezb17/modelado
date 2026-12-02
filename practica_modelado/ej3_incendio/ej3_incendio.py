"""
Practica 3 - Ejercicio 3: Incendio forestal y umbral de percolacion
Analisis de incendio_resultados.csv (BehaviorSpace: 20 replicas por probabilidad, foco = fila izquierda)
"""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

pd.set_option("display.width", 140)
pd.set_option("display.max_columns", 20)

carpeta = Path(__file__).parent
df = pd.read_csv(carpeta / "incendio_resultados.csv", skiprows=6)
res = df.groupby("probabilidad_propagacion").agg(
    quemado_media=("porcentaje_quemado", "mean"), quemado_std=("porcentaje_quemado", "std"),
    prob_atravesar=("atraveso?", "mean"), ticks_media=("ticks", "mean"))
res["prob_atravesar"] *= 100
print("=== Resumen por probabilidad de propagacion (20 replicas) ===")
print(res.round(2), "\n")

fig, ax1 = plt.subplots(figsize=(7, 4.5))
ax1.errorbar(res.index, res["quemado_media"], yerr=res["quemado_std"], fmt="o-", capsize=4,
             color="#d62728", label="% bosque quemado (media ± DE)")
ax1.plot(res.index, res["prob_atravesar"], "s--", color="black", label="% replicas que cruzan el bosque")
ax1.axvline(50, ls=":", color="gray")
ax1.set_xlabel("probabilidad_propagacion (%)"); ax1.set_ylabel("%")
ax1.set_title("Transicion de percolacion del incendio"); ax1.grid(alpha=0.3); ax1.legend(loc="center right")
fig.tight_layout(); fig.savefig(carpeta / "grafica_percolacion.png", dpi=150)
print("Grafica guardada: grafica_percolacion.png\n")

# RESPUESTA 1: el umbral critico esta alrededor de 50-52%. Con 48% el fuego cruza solo
# en 10% de las replicas, con 50% en la mitad (maxima variabilidad) y con 52% en el 95%.
# Desde ~56% cruza siempre y quema casi todo el bosque (> 88%). Coincide con el umbral
# teorico de percolacion de enlaces en una red cuadrada (p_c = 0.5).
# RESPUESTA 2 (cortafuegos): ver informe. Los cortafuegos rompen la conectividad de la red
# de arboles: el fuego no puede cruzarlos aunque p este muy por encima del umbral, asi que
# el area quemada queda limitada al sector donde se inicio el foco.
umbral = res[(res["prob_atravesar"] >= 90)].index.min()
print("=== RESPUESTA ===")
print(f"Umbral critico: con {umbral}% de probabilidad el fuego cruza el bosque en al menos el 90% de las replicas "
      f"y quema en promedio {res.loc[umbral, 'quemado_media']:.1f}% de los arboles.")
