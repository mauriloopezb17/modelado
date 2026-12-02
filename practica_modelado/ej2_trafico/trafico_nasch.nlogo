;; =====================================================================
;; Practica 3 - Ejercicio 2: Trafico y atascos fantasma (Nagel-Schreckenberg)
;; =====================================================================
globals [
  suma-vel       ;; acumuladores para el promedio posterior al calentamiento
  suma-flujo
  n-med
]
turtles-own [ velocidad ]

to setup
  clear-all
  ask patches [ set pcolor gray - 3 ]
  ;; maximo 1 coche por celda, velocidad inicial 0
  ask n-of num_coches patches [
    sprout 1 [ set shape "car" set heading 90 set velocidad 0 ]
  ]
  set suma-vel 0  set suma-flujo 0  set n-med 0
  colorear
  reset-ticks
end

to go
  ;; reglas 1 a 3: todos calculan su nueva velocidad con las posiciones actuales
  ask turtles [ actualizar-velocidad ]
  ;; regla 4: movimiento (actualizacion paralela)
  ask turtles [ fd velocidad ]
  colorear
  tick
  ;; se descartan los primeros 100 ticks (calentamiento)
  if ticks > 100 [
    set suma-vel suma-vel + velocidad_promedio
    set suma-flujo suma-flujo + flujo_vehicular
    set n-med n-med + 1
  ]
end

to actualizar-velocidad
  ;; 1. aceleracion
  if velocidad < velocidad_maxima [ set velocidad velocidad + 1 ]
  ;; 2. frenado por distancia al coche de adelante
  let d distancia-adelante
  if d <= velocidad [ set velocidad d - 1 ]
  ;; 3. aleatoriedad (frenado del conductor)
  if velocidad > 0 and (random-float 1) < p_frenado [ set velocidad velocidad - 1 ]
end

;; distancia (en celdas) al coche de adelante, buscando hasta "velocidad" celdas
to-report distancia-adelante
  let k 1
  while [ k <= velocidad ] [
    if any? turtles-on patch-ahead k [ report k ]
    set k k + 1
  ]
  report velocidad + 1
end

to colorear
  ask turtles [
    set color ifelse-value (velocidad = 0) [ red ]
              [ ifelse-value (velocidad < 3) [ orange ] [ lime ] ]
  ]
end

;; ---------------- indicadores ----------------
to-report densidad
  report num_coches / (count patches)
end

to-report velocidad_promedio
  report mean [ velocidad ] of turtles
end

to-report flujo_vehicular
  report densidad * velocidad_promedio
end

;; promedios temporales de los ticks 101 a 300 (estado estacionario)
to-report velocidad_estacionaria
  report ifelse-value (n-med > 0) [ suma-vel / n-med ] [ velocidad_promedio ]
end

to-report flujo_estacionario
  report ifelse-value (n-med > 0) [ suma-flujo / n-med ] [ flujo_vehicular ]
end
@#$#@#$#@
GRAPHICS-WINDOW
220
10
1130
29
-1
-1
9.0
1
10
1
1
1
0
1
0
1
0
99
0
0
1
1
1
ticks
30.0

BUTTON
10
10
105
45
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
110
10
205
45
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
10
55
205
88
num_coches
num_coches
5
95
30.0
1
1
NIL
HORIZONTAL

SLIDER
10
95
205
128
velocidad_maxima
velocidad_maxima
1
10
5.0
1
1
NIL
HORIZONTAL

SLIDER
10
135
205
168
p_frenado
p_frenado
0
0.5
0.3
0.05
1
NIL
HORIZONTAL

MONITOR
10
175
205
220
densidad
densidad
2
1
11

MONITOR
10
225
205
270
velocidad_promedio
velocidad_promedio
2
1
11

MONITOR
10
275
205
320
flujo_vehicular
flujo_vehicular
3
1
11

MONITOR
10
325
205
370
flujo estacionario (t>100)
flujo_estacionario
3
1
11

PLOT
220
60
670
390
Diagrama espacio-tiempo
posicion (celda)
tiempo (ticks)
0.0
10.0
0
100
true
true
"" ""
PENS
"coches" 1.0 2 -16777216 true "" "ask turtles [ plotxy xcor ticks ]"

PLOT
680
60
1080
390
Velocidad y flujo
ticks
valor
0.0
10.0
0
5
true
true
"" ""
PENS
"velocidad_promedio" 1.0 0 -13345367 true "" "plot velocidad_promedio"
"flujo x 5" 1.0 0 -2674135 true "" "plot flujo_vehicular * 5"
@#$#@#$#@
## QUE ES

Modelo de trafico de Nagel-Schreckenberg en una autopista circular de 100 celdas (Practica 3, ejercicio 2).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="diagrama_fundamental" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="300"/>
    <metric>velocidad_promedio</metric>
    <metric>flujo_vehicular</metric>
    <metric>velocidad_estacionaria</metric>
    <metric>flujo_estacionario</metric>
    <enumeratedValueSet variable="velocidad_maxima">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="p_frenado">
      <value value="0"/>
      <value value="0.3"/>
    </enumeratedValueSet>
    <steppedValueSet variable="num_coches" first="10" step="10" last="90"/>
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
