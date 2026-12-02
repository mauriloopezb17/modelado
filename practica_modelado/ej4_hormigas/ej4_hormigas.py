"""
Practica 3 - Ejercicio 4: Forrajeo de hormigas (estigmergia)
Analisis de hormigas_resultados.csv (BehaviorSpace, formato Table)
"""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

pd.set_option("display.width", 140)
pd.set_option("display.max_columns", 20)

carpeta = Path(__file__).parent
df = pd.read_csv(carpeta / "hormigas_resultados.csv", skiprows=6)
res = df.groupby("tasa_evaporacion").agg(
    comida_media=("comida_recolectada", "mean"), comida_std=("comida_recolectada", "std"),
    pctA_media=("porcentaje_A", "mean"), pctA_std=("porcentaje_A", "std"),
    pctB_media=("porcentaje_B", "mean"))
print("=== Resumen por tasa de evaporacion (30 replicas, 1000 ticks) ===")
print(res.round(2), "\n")

# Grafica 1: tasa de evaporacion vs comida recolectada
fig, ax = plt.subplots(figsize=(7, 4.5))
ax.errorbar(res.index, res["comida_media"], yerr=res["comida_std"], fmt="o-", capsize=4, color="#9467bd")
ax.set_xlabel("tasa_evaporacion"); ax.set_ylabel("comida recolectada (media ± DE)")
ax.set_title("Recoleccion total segun la evaporacion de feromona"); ax.grid(alpha=0.3)
fig.tight_layout(); fig.savefig(carpeta / "grafica1_comida.png", dpi=150)
# Grafica 2: barras % Fuente A vs Fuente B
fig, ax = plt.subplots(figsize=(7, 4.5))
x = range(len(res)); w = 0.38
ax.bar([i - w/2 for i in x], res["pctA_media"], w, yerr=res["pctA_std"], capsize=3, color="#ff7f0e", label="Fuente A (cercana)")
ax.bar([i + w/2 for i in x], res["pctB_media"], w, color="#bcbd22", label="Fuente B (lejana)")
ax.set_xticks(list(x)); ax.set_xticklabels([str(t) for t in res.index])
ax.set_xlabel("tasa_evaporacion"); ax.set_ylabel("% de viajes"); ax.set_ylim(0, 100)
ax.set_title("Explotacion de la fuente cercana vs la lejana"); ax.legend(); ax.grid(alpha=0.3, axis="y")
fig.tight_layout(); fig.savefig(carpeta / "grafica2_fuentes.png", dpi=150)
print("Graficas guardadas: grafica1_comida.png, grafica2_fuentes.png\n")

# ---------------------------------------------------------------------
# RESPUESTAS
# 1. La tasa 0.05 maximiza la recoleccion (~738 unidades). Con 0.01 la feromona casi no
#    se evapora: los rastros viejos y equivocados se acumulan, las hormigas siguen
#    caminos ya poco utiles y la colonia no "olvida" (mas variabilidad, menos comida).
#    Con 0.35-0.50 el rastro desaparece en pocos ticks, antes de que otras hormigas lo
#    encuentren: no hay reclutamiento y la busqueda vuelve a ser casi aleatoria.
# 2. Ninguna hormiga conoce las coordenadas, pero el viaje a la Fuente A es mas corto:
#    sus hormigas vuelven mas rapido y refuerzan su rastro mas veces por unidad de
#    tiempo, mientras el rastro largo hacia B se evapora mas entre refuerzos. La
#    retroalimentacion positiva concentra el trafico en A (65-77% de los viajes).
# ---------------------------------------------------------------------
print("=== RESPUESTAS ===")
mejor = res["comida_media"].idxmax()
print(f"1) Evaporacion optima = {mejor} (comida media {res.loc[mejor, 'comida_media']:.0f}); "
      f"con 0.01 = {res.loc[0.01, 'comida_media']:.0f} y con 0.50 = {res.loc[0.5, 'comida_media']:.0f}.")
print(f"2) La Fuente A concentra entre {res['pctA_media'].min():.0f}% y {res['pctA_media'].max():.0f}% de los viajes "
      f"en todas las tasas de evaporacion.")
