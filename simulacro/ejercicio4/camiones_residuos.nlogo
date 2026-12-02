;; =====================================================================
;; SIS-216 - Simulacro 3er Parcial - Ejercicio 4
;; Flota de camiones recolectores: acopio central vs. descentralizado
;; =====================================================================

globals [
  calles                 ;; patch-set con los patches que son calle
  acopios                ;; patch-set con los puntos de acopio activos
  basura-procesada       ;; basura total descargada en los acopios
  costo-combustible      ;; 1 unidad por cada patch que avanza un camion
  costo-mantenimiento    ;; 50 unidades por acopio activo cada 100 ticks
  archivo                ;; nombre del CSV de resultados
]

patches-own [
  basura                 ;; basura acumulada en el patch (0 a 5)
  calle?                 ;; true si el patch es calle
]

breed [ camiones camion ]

camiones-own [
  carga                  ;; basura que lleva el camion
  estado                 ;; "recolectar" o "descargar"
  destino                ;; acopio al que se dirige para descargar
]

;; ---------------------------------------------------------------------
to setup
  clear-all
  set archivo "resultados_residuos.csv"
  ;; ciudad: una calle cada 4 patches (cuadricula de manzanas)
  ask patches [
    set calle? (pxcor mod 4 = 0) or (pycor mod 4 = 0)
    set basura 0
  ]
  set calles patches with [ calle? ]

  ;; politica de acopio
  ifelse modo-descentralizado? [
    set acopios (patch-set patch 0 0
                           patch min-pxcor min-pycor  patch min-pxcor max-pycor
                           patch max-pxcor min-pycor  patch max-pxcor max-pycor)
  ] [
    set acopios (patch-set patch 0 0)
  ]

  ;; los camiones parten vacios desde el centro
  create-camiones numero-camiones [
    move-to patch 0 0
    set shape "truck"
    set size 1.6
    set carga 0
    set estado "recolectar"
    set destino nobody
  ]
  actualizar-colores
  preparar-csv
  reset-ticks
end

;; ---------------------------------------------------------------------
to go
  generar-basura
  ask camiones [
    ifelse estado = "recolectar" [ recolectar ] [ ir-a-descargar ]
  ]
  tick
  ;; mantenimiento: 50 unidades por acopio activo cada 100 ticks
  if ticks mod 100 = 0 [
    set costo-mantenimiento costo-mantenimiento + 50 * count acopios
  ]
  actualizar-colores
  registrar-csv
end

;; el 5% de las calles recibe 1 unidad de basura (maximo 5)
to generar-basura
  ask n-of round (0.05 * count calles) calles [
    set basura min (list 5 (basura + 1))
  ]
end

;; ---------------------------------------------------------------------
;; procedimientos de los camiones
to recolectar
  ;; recoge del patch actual hasta llenar su capacidad
  let tomar min (list basura (capacidad-camion - carga))
  set carga carga + tomar
  set basura basura - tomar
  ifelse carga >= capacidad-camion [
    ;; lleno: va al acopio mas cercano
    set estado "descargar"
    set destino min-one-of acopios [ distance myself ]
  ] [
    ;; busca el patch vecino (de calle) con mas basura
    let opciones neighbors4 with [ calle? ]
    let mejor max-one-of opciones [ basura ]
    if [ basura ] of mejor = 0 [ set mejor one-of opciones ]
    avanzar-a mejor
  ]
end

to ir-a-descargar
  ifelse patch-here = destino [
    set basura-procesada basura-procesada + carga
    set carga 0
    set estado "recolectar"
    set destino nobody
  ] [
    ;; avanza por la calle vecina que mas lo acerca al acopio
    let d destino
    let mejor min-one-of (neighbors4 with [ calle? ]) [ distance d ]
    ifelse [ distance d ] of mejor < distance d
      [ avanzar-a mejor ]
      [ face d avanzar-a patch-ahead 1 ]
  ]
end

;; mover un patch y cobrar 1 unidad de combustible
to avanzar-a [ p ]
  if p != nobody [
    move-to p
    set costo-combustible costo-combustible + 1
  ]
end

;; ---------------------------------------------------------------------
;; reporteros
to-report costo-operativo-total
  report costo-combustible + costo-mantenimiento
end

to-report basura-en-calles
  report sum [ basura ] of calles
end

;; ---------------------------------------------------------------------
;; visualizacion
to actualizar-colores
  ask patches [
    ifelse calle?
      [ set pcolor ifelse-value (basura = 0) [ gray + 2 ] [ 19 - basura * 1.4 ] ]
      [ set pcolor green - 3 ]
  ]
  ask acopios [ set pcolor blue ]
  ask camiones [ set color ifelse-value (estado = "recolectar") [ yellow ] [ orange ] ]
end

;; ---------------------------------------------------------------------
;; exportacion a CSV (solo cuando corre desde BehaviorSpace)
to preparar-csv
  if behaviorspace-run-number = 1 [
    file-close-all
    if file-exists? archivo [ file-delete archivo ]
    file-open archivo
    file-print "corrida,es_descentralizado,num_camiones,tick,basura_en_calles,basura_procesada,costo_operativo_total"
    file-close
  ]
end

to registrar-csv
  if behaviorspace-run-number > 0 [
    file-open archivo
    file-print (word behaviorspace-run-number "," modo-descentralizado? "," numero-camiones ","
                     ticks "," basura-en-calles "," basura-procesada "," costo-operativo-total)
    file-close
  ]
end
@#$#@#$#@
GRAPHICS-WINDOW
230
10
668
449
-1
-1
13.0
1
10
1
1
1
0
0
0
1
-16
16
-16
16
1
1
1
ticks
30.0

BUTTON
15
15
105
50
setup
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
115
15
205
50
go
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
0

SLIDER
15
65
205
98
numero-camiones
numero-camiones
2
10
6.0
1
1
NIL
HORIZONTAL

SLIDER
15
105
205
138
capacidad-camion
capacidad-camion
10
40
20.0
1
1
NIL
HORIZONTAL

SWITCH
15
145
205
178
modo-descentralizado?
modo-descentralizado?
1
1
-1000

MONITOR
15
190
205
235
basura en calles
basura-en-calles
0
1
11

MONITOR
15
240
205
285
basura procesada
basura-procesada
0
1
11

MONITOR
15
290
205
335
costo operativo total
costo-operativo-total
0
1
11

PLOT
680
10
1000
230
Basura
ticks
unidades
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"en calles" 1.0 0 -2674135 true "" "plot basura-en-calles"
"procesada" 1.0 0 -13345367 true "" "plot basura-procesada"

PLOT
680
240
1000
449
Costo operativo
ticks
unidades
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"combustible" 1.0 0 -955883 true "" "plot costo-combustible"
"mantenimiento" 1.0 0 -8630108 true "" "plot costo-mantenimiento"
"total" 1.0 0 -16777216 true "" "plot costo-operativo-total"

@#$#@#$#@
## QUE ES

Modelo de una flota de camiones recolectores (turtles) en una ciudad (patches) para comparar un unico centro de acopio central contra una operacion descentralizada con 4 puntos de transferencia en las esquinas.

## COMO USARLO

Ajustar numero-camiones, capacidad-camion y modo-descentralizado?, presionar setup y luego go. El experimento de BehaviorSpace "residuos" genera resultados_residuos.csv.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="residuos" repetitions="3" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="500"/>
    <metric>basura-procesada</metric>
    <enumeratedValueSet variable="modo-descentralizado?">
      <value value="true"/>
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="numero-camiones">
      <value value="2"/>
      <value value="4"/>
      <value value="6"/>
      <value value="8"/>
      <value value="10"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="capacidad-camion">
      <value value="20"/>
    </enumeratedValueSet>
  </experiment>
</experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
