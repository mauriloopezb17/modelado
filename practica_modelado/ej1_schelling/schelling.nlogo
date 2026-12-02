;; =====================================================================
;; Practica 3 - Ejercicio 1: Segregacion espacial (modelo de Schelling)
;; =====================================================================
turtles-own [
  grupo          ;; 0 = grupo A (naranja), 1 = grupo B (azul)
  feliz?         ;; true si la proporcion de vecinos similares >= umbral
  similitud      ;; proporcion de vecinos de su mismo grupo (0 a 1)
  num-vecinos    ;; cantidad de vecinos en el vecindario de Moore
]

to setup
  clear-all
  ask patches [ set pcolor white ]
  ;; densidad del 80%: 20% de celdas vacias
  ask n-of round (0.8 * count patches) patches [
    sprout 1 [ set shape "square" set grupo 0 ]
  ]
  ;; dos grupos iguales (50% A, 50% B) distribuidos al azar
  ask n-of round (count turtles / 2) turtles [ set grupo 1 ]
  ask turtles [ set color ifelse-value (grupo = 0) [ orange ] [ blue ] ]
  actualizar
  reset-ticks
end

to go
  if %_felices = 100 [ stop ]
  ask turtles [
    evaluar
    if not feliz? [ mudarse ]
  ]
  actualizar
  tick
end

;; evalua los 8 vecinos inmediatos (vecindario de Moore)
to evaluar
  let vecinos turtles-on neighbors
  set num-vecinos count vecinos
  ifelse num-vecinos = 0 [
    set similitud 1
    set feliz? true            ;; sin vecinos se considera satisfecho
  ] [
    set similitud (count vecinos with [ grupo = [ grupo ] of myself ]) / num-vecinos
    set feliz? ((similitud * 100) >= umbral_similitud)
  ]
end

;; se muda a una celda vacia elegida al azar
to mudarse
  let destino one-of patches
  while [ any? turtles-on destino ] [ set destino one-of patches ]
  move-to destino
end

to actualizar
  ask turtles [ evaluar ]
end

;; ---------------- indicadores ----------------
to-report %_felices
  report 100 * (count turtles with [ feliz? ]) / (count turtles)
end

;; promedio de similitud de todos los agentes (que tienen vecinos)
to-report %_similitud_real
  report 100 * mean [ similitud ] of turtles with [ num-vecinos > 0 ]
end
@#$#@#$#@
GRAPHICS-WINDOW
220
10
689
479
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
1
1
-25
25
-25
25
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
umbral_similitud
umbral_similitud
0
100
30.0
1
1
%
HORIZONTAL

MONITOR
10
95
205
140
%_felices
%_felices
1
1
11

MONITOR
10
145
205
190
%_similitud_real
%_similitud_real
1
1
11

MONITOR
10
195
205
240
ticks
ticks
0
1
11

PLOT
700
10
1030
230
Indicadores
ticks
%
0.0
10.0
0
100
true
true
"" ""
PENS
"% felices" 1.0 0 -13840069 true "" "plot %_felices"
"% similitud real" 1.0 0 -2674135 true "" "plot %_similitud_real"
@#$#@#$#@
## QUE ES

Modelo de segregacion espacial de Schelling (Practica 3, ejercicio 1).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

square
false
0
Rectangle -7500403 true true 30 30 270 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="barrido_umbral" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="500"/>
    <exitCondition>%_felices = 100</exitCondition>
    <metric>%_felices</metric>
    <metric>%_similitud_real</metric>
    <metric>ticks</metric>
    <steppedValueSet variable="umbral_similitud" first="10" step="10" last="80"/>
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
