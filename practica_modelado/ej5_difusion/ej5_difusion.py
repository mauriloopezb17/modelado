"""
Practica 3 - Ejercicio 5: Difusion de una innovacion (curvas de adopcion en S)
Analisis de difusion_resultados.csv (BehaviorSpace con metricas en cada paso)
"""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

pd.set_option("display.width", 140)
pd.set_option("display.max_columns", 20)

carpeta = Path(__file__).parent
df = pd.read_csv(carpeta / "difusion_resultados.csv", skiprows=6)
# Cada corrida se detiene cuando todos adoptan: se completa la serie hasta el tick 200
tabla = df.pivot_table(index="[step]", columns="[run number]", values="porcentaje-adoptantes").ffill()
umbral_de = df.groupby("[run number]")["umbral-influencia"].first()
curvas = tabla.T.groupby(umbral_de).mean().T
print("=== % de adoptantes promedio (10 replicas) en ticks seleccionados ===")
print(curvas.loc[[0, 5, 10, 20, 40, 60, 100, 150, 200]].round(1), "\n")

fig, ax = plt.subplots(figsize=(7, 4.5))
for u in curvas.columns:
    ax.plot(curvas.index, curvas[u], label=f"umbral = {u}")
ax.set_xlabel("ticks"); ax.set_ylabel("% de adoptantes"); ax.set_ylim(0, 102)
ax.set_title("Curvas de adopcion (probabilidad-publicidad = 0.01)"); ax.grid(alpha=0.3); ax.legend()
fig.tight_layout(); fig.savefig(carpeta / "grafica_curvas_S.png", dpi=150)
print("Grafica guardada: grafica_curvas_S.png\n")

# tiempo para alcanzar el 50% y el 90% de adopcion
t50 = (curvas >= 50).idxmax(); t90 = (curvas >= 90).idxmax()
print("=== Ticks para alcanzar 50% y 90% de adopcion ===")
print(pd.DataFrame({"t_50%": t50, "t_90%": t90}))
