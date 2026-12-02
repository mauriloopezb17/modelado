;; =====================================================================
;; Practica 3 - Ejercicio 6: La tragedia de los comunes (pesca sostenible)
;; =====================================================================
globals [ captura-tick ]
turtles-own [ riqueza ]
patches-own [ biomasa ]

to setup
  clear-all
  ask patches [ set biomasa capacidad-carga ]
  create-turtles 50 [
    setxy 0 0
    set shape "boat"
    set color white
    set size 1.3
    set riqueza 100
  ]
  set captura-tick 0
  colorear
  reset-ticks
end

to go
  ;; Fase 1: cada pescador va al patch de su vecindad (9 patches) con mas biomasa
  ask turtles [ move-to max-one-of (patch-set patch-here neighbors) [ biomasa ] ]
  ;; Fase 2: extraccion
  set captura-tick 0
  ask turtles [
    if biomasa > 0 [
      let captura min (list cantidad-pesca biomasa)
      set riqueza riqueza + captura
      set biomasa biomasa - captura
      set captura-tick captura-tick + captura
    ]
  ]
  ;; Fase 3: regeneracion logistica (redondeada, entre 0 y la capacidad de carga)
  ask patches [
    let crecimiento round (tasa-regeneracion * biomasa * (1 - biomasa / capacidad-carga))
    set biomasa max (list 0 (min (list capacidad-carga (biomasa + crecimiento))))
  ]
  colorear
  tick
end

to colorear
  ask patches [ set pcolor scale-color blue biomasa (- 10) (capacidad-carga * 1.2) ]
end

;; ---------------- indicadores ----------------
to-report biomasa-total
  report sum [ biomasa ] of patches
end

to-report biomasa-porcentaje
  report 100 * biomasa-total / (capacidad-carga * count patches)
end

to-report riqueza-promedio
  report mean [ riqueza ] of turtles
end

to-report patches-agotados
  report count patches with [ biomasa = 0 ]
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
tasa-regeneracion
tasa-regeneracion
0.01
0.5
0.1
0.01
1
NIL
HORIZONTAL

SLIDER
10
95
205
128
capacidad-carga
capacidad-carga
50
200
100.0
10
1
NIL
HORIZONTAL

SLIDER
10
135
205
168
cantidad-pesca
cantidad-pesca
1
30
5.0
1
1
NIL
HORIZONTAL

MONITOR
10
175
205
220
biomasa total (%)
biomasa-porcentaje
1
1
11

MONITOR
10
225
205
270
riqueza promedio
riqueza-promedio
1
1
11

MONITOR
10
275
205
320
captura del tick
captura-tick
0
1
11

MONITOR
10
325
205
370
patches agotados
patches-agotados
0
1
11

PLOT
600
10
980
240
Biomasa total (%)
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
"biomasa" 1.0 0 -13345367 true "" "plot biomasa-porcentaje"

PLOT
600
250
980
460
Captura por tick
ticks
unidades
0.0
10.0
0
10
true
true
"" ""
PENS
"captura" 1.0 0 -2674135 true "" "plot captura-tick"
@#$#@#$#@
## QUE ES

Tragedia de los comunes en una pesqueria (protocolo ODD, Practica 3, ejercicio 6).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

boat
false
0
Polygon -1 true false 63 162 90 207 223 207 290 162
Rectangle -6459832 true false 150 32 157 162
Polygon -13345367 true false 150 34 131 49 145 47 147 48 149 49
Polygon -7500403 true true 158 33 230 157 182 150 169 151 157 156
Polygon -7500403 true true 149 55 88 143 103 139 111 136 117 139 126 145 130 147 139 147 146 146 149 55
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="presion_pesca" repetitions="10" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="1000"/>
    <metric>biomasa-porcentaje</metric>
    <metric>captura-tick</metric>
    <metric>riqueza-promedio</metric>
    <metric>patches-agotados</metric>
    <enumeratedValueSet variable="tasa-regeneracion">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="capacidad-carga">
      <value value="100"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cantidad-pesca">
      <value value="5"/>
      <value value="10"/>
      <value value="20"/>
      <value value="40"/>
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
