"""
SIS-216 - Simulacro 3er Parcial - Ejercicio 5
Analisis de segregation_politicas.csv (BehaviorSpace, formato Table)
"""
from pathlib import Path
import pandas as pd

pd.set_option("display.width", 120)
pd.set_option("display.max_columns", 20)

# 1) Carga: las 6 primeras filas del CSV de BehaviorSpace son metadatos
ruta = Path(__file__).parent / "segregation_politicas.csv"
df = pd.read_csv(ruta, skiprows=6)
print("=== Datos cargados ===")
print(f"Filas: {len(df)}  |  Corridas: {df['[run number]'].nunique()}")
print(df.head(3), "\n")

# 2) Estado final: ultimo tick registrado de cada corrida -------------
final = df.loc[df.groupby("[run number]")["[step]"].idxmax()].copy()
final = final.sort_values("[run number]")
print(f"=== Estado final: {len(final)} corridas (ultimo [step] de cada una) ===")
print(final[["[run number]", "density", "%-similar-wanted",
             "percent-similar", "percent-unhappy", "ticks"]].head(6).to_string(index=False), "\n...\n")

# 3) Bloqueo urbano: corridas que llegan a 200 ticks con gente infeliz
bloqueo = final[(final["ticks"] >= 200) & (final["percent-unhappy"] > 0)]
print(f"=== Bloqueo urbano: {len(bloqueo)} corridas con percent-unhappy > 0 en el tick 200 ===")
print(bloqueo.groupby(["density", "%-similar-wanted"]).agg(
    corridas=("[run number]", "count"),
    unhappy_prom=("percent-unhappy", "mean")).round(2), "\n")

# 4) Comparativa: promedio de percent-similar y ticks por combinacion
comparativa = final.groupby(["density", "%-similar-wanted"]).agg(
    percent_similar=("percent-similar", "mean"),
    percent_unhappy=("percent-unhappy", "mean"),
    ticks=("ticks", "mean")).round(2)
print("=== Comparativa por combinacion (promedios) ===")
print(comparativa, "\n")

# 5) Politica optima: estabilidad total y segregacion moderada --------
optima = comparativa[(comparativa["percent_unhappy"] == 0) &
                     (comparativa["percent_similar"] < 75)].sort_values("ticks")
print("=== Politica optima (percent-unhappy == 0 y percent-similar < 75), por ticks ===")
print(optima)
