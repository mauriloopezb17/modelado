"""
SIS-216 - Simulacro 3er Parcial - Ejercicio 4
Analisis de resultados_residuos.csv (exportado desde NetLogo/BehaviorSpace)
"""
from pathlib import Path
import pandas as pd

pd.set_option("display.width", 120)
pd.set_option("display.max_columns", 20)

# 1) Carga de datos ---------------------------------------------------
ruta = Path(__file__).parent / "resultados_residuos.csv"
df = pd.read_csv(ruta)
print("=== Datos cargados ===")
print(f"Filas: {len(df)}  |  Corridas: {df['corrida'].nunique()}")
print(df.head(3), "\n")

# 2) Filtrado final: solo el estado en tick == 500 ---------------------
final = df[df["tick"] == 500].copy()
print(f"=== Estado final (tick == 500): {len(final)} corridas ===")
print(final.head(6).to_string(index=False), "\n...\n")

# 3) Evaluacion de eficiencia por politica -----------------------------
#    costo-eficiencia = costo_operativo_total / basura_procesada
#    (unidades de costo por cada unidad de basura procesada: menor = mejor)
final["costo_eficiencia"] = final["costo_operativo_total"] / final["basura_procesada"]

resumen = final.groupby("es_descentralizado").agg(
    basura_procesada=("basura_procesada", "mean"),
    costo_operativo_total=("costo_operativo_total", "mean"),
    costo_eficiencia=("costo_eficiencia", "mean"),
)
resumen.index = resumen.index.map({True: "Descentralizado (5 acopios)", False: "Central (1 acopio)"})
print("=== Relacion costo-eficiencia por politica (promedio de corridas) ===")
print(resumen.round(3), "\n")

# Detalle adicional: costo-eficiencia segun el numero de camiones
detalle = final.pivot_table(index="num_camiones", columns="es_descentralizado",
                            values="costo_eficiencia", aggfunc="mean")
detalle.columns = ["Central", "Descentralizado"]
print("=== Costo-eficiencia por numero de camiones ===")
print(detalle.round(3), "\n")

# 4) Recomendacion ------------------------------------------------------
mejor = resumen["costo_eficiencia"].idxmin()
peor = resumen["costo_eficiencia"].idxmax()
ahorro = (1 - resumen.loc[mejor, "costo_eficiencia"] / resumen.loc[peor, "costo_eficiencia"]) * 100
print(f"RECOMENDACION: la politica mas rentable es '{mejor}' "
      f"con {resumen.loc[mejor, 'costo_eficiencia']:.3f} unidades de costo por unidad de basura "
      f"({ahorro:.1f}% mas barata que '{peor}').")
