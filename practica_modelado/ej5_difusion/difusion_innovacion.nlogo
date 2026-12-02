;; =====================================================================
;; Practica 3 - Ejercicio 5: Difusion de una innovacion tecnologica (ODD)
;; =====================================================================
globals [ nuevos ]   ;; adoptantes nuevos en el ultimo tick
turtles-own [ adoptado? ]

to setup
  clear-all
  create-turtles 200 [
    setxy random-xcor random-ycor
    set shape "person"
    set adoptado? false
  ]
  ;; 5% inicial de innovadores
  ask n-of 10 turtles [ set adoptado? true ]
  ask turtles [ colorear ]
  set nuevos 0
  reset-ticks
end

to go
  if all? turtles [ adoptado? ] [ stop ]
  let antes count turtles with [ adoptado? ]
  ask turtles [
    if not adoptado? [
      ;; 1. vecinos en radio 3 y cuantos ya adoptaron
      let vecinos other turtles in-radius 3
      let total count vecinos
      ;; 2. fraccion de vecinos adoptantes (evitando division por cero)
      let fraccion ifelse-value (total > 0) [ (count vecinos with [ adoptado? ]) / total ] [ 0 ]
      ;; 3. influencia social O publicidad
      if (fraccion >= umbral-influencia) or ((random-float 1) < probabilidad-publicidad) [
        set adoptado? true
      ]
    ]
    ;; 4. color segun el estado
    colorear
  ]
  set nuevos (count turtles with [ adoptado? ]) - antes
  tick
end

to colorear
  set color ifelse-value adoptado? [ green ] [ blue ]
end

;; ---------------- indicadores ----------------
to-report porcentaje-adoptantes
  report 100 * (count turtles with [ adoptado? ]) / (count turtles)
end
@#$#@#$#@
GRAPHICS-WINDOW
220
10
593
383
-1
-1
11.0
1
10
1
1
1
0
1
1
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
umbral-influencia
umbral-influencia
0
1
0.3
0.05
1
NIL
HORIZONTAL

SLIDER
10
95
205
128
probabilidad-publicidad
probabilidad-publicidad
0
0.1
0.01
0.005
1
NIL
HORIZONTAL

MONITOR
10
135
205
180
% adoptantes
porcentaje-adoptantes
1
1
11

MONITOR
10
185
205
230
adoptantes
count turtles with [ adoptado? ]
0
1
11

MONITOR
10
235
205
280
ticks
ticks
0
1
11

PLOT
580
10
960
250
Curva de adopcion (S)
ticks
% adoptantes
0.0
10.0
0
100
true
true
"" ""
PENS
"% adoptantes" 1.0 0 -10899396 true "" "plot porcentaje-adoptantes"

PLOT
580
260
960
460
Nuevos adoptantes por tick
ticks
personas
0.0
10.0
0
10
true
true
"" ""
PENS
"nuevos" 1.0 1 -13345367 true "" "plot nuevos"
@#$#@#$#@
## QUE ES

Difusion de una innovacion en una red espacial (protocolo ODD, Practica 3, ejercicio 5).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="curvas_adopcion" repetitions="10" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="200"/>
    <metric>porcentaje-adoptantes</metric>
    <enumeratedValueSet variable="umbral-influencia">
      <value value="0.1"/>
      <value value="0.3"/>
      <value value="0.5"/>
      <value value="0.6"/>
      <value value="0.7"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="probabilidad-publicidad">
      <value value="0.01"/>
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
