;; =====================================================================
;; Practica 3 - Ejercicio 4: Forrajeo de hormigas (estigmergia)
;; =====================================================================
globals [
  comida_recolectada
  viajes-A          ;; comida traida desde la Fuente A (cercana)
  viajes-B          ;; comida traida desde la Fuente B (lejana)
]
patches-own [
  feromona          ;; 0 a 100
  nido?
  fuente            ;; "A", "B" o "" (sin comida)
]
turtles-own [
  tiene_comida?
  origen            ;; fuente de la que trae comida
]

to setup
  clear-all
  ask patches [
    set feromona 0
    set nido? ((distancexy 0 0) <= 2)
    set fuente ""
    if (distancexy 12 12) <= 2 [ set fuente "A" ]       ;; Fuente A cercana
    if (distancexy -20 -20) <= 2 [ set fuente "B" ]     ;; Fuente B lejana
  ]
  create-turtles num_hormigas [
    setxy 0 0
    set heading random 360
    set shape "bug"
    set size 1.5
    set color red
    set tiene_comida? false
    set origen ""
  ]
  colorear
  reset-ticks
end

to go
  ask turtles [ ifelse tiene_comida? [ retornar ] [ explorar ] ]
  ;; evaporacion de la feromona en todo el entorno
  ask patches [ set feromona feromona * (1 - tasa_evaporacion) ]
  colorear
  tick
end

;; 1. Exploracion: sigue la feromona de los 3 parches de enfrente
to explorar
  let candidatos filter [ p -> p != nobody ]
       (list (patch-left-and-ahead 45 1) (patch-ahead 1) (patch-right-and-ahead 45 1))
  let mejor nobody
  if not empty? candidatos [ set mejor max-one-of (patch-set candidatos) [ feromona ] ]
  ifelse (mejor != nobody) and ([ feromona ] of mejor > 0.1)
    [ face mejor ]
    [ rt (random-float 90) - 45 ]
  avanzar
  if fuente != "" [
    set tiene_comida? true
    set origen fuente
    set color yellow
    rt 180
  ]
end

;; 2. Retorno: va directo al nido dejando feromona
to retornar
  facexy 0 0
  fd 1
  set feromona min (list 100 (feromona + 15))
  if nido? [
    set comida_recolectada comida_recolectada + 1
    ifelse origen = "A" [ set viajes-A viajes-A + 1 ] [ set viajes-B viajes-B + 1 ]
    set tiene_comida? false
    set origen ""
    set color red
    rt 180
  ]
end

;; avanzar 1 paso sin salir del mundo (no hay world wrapping)
to avanzar
  if patch-ahead 1 = nobody [ rt 180 ]
  if patch-ahead 1 != nobody [ fd 1 ]
end

to colorear
  ask patches [
    set pcolor scale-color cyan feromona 0 40
    if nido? [ set pcolor violet ]
    if fuente = "A" [ set pcolor orange ]
    if fuente = "B" [ set pcolor yellow ]
  ]
end

;; ---------------- indicadores ----------------
to-report porcentaje_A
  report ifelse-value ((viajes-A + viajes-B) > 0) [ 100 * viajes-A / (viajes-A + viajes-B) ] [ 0 ]
end

to-report porcentaje_B
  report ifelse-value ((viajes-A + viajes-B) > 0) [ 100 * viajes-B / (viajes-A + viajes-B) ] [ 0 ]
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
0
0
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
num_hormigas
num_hormigas
10
200
100.0
1
1
NIL
HORIZONTAL

SLIDER
10
95
205
128
tasa_evaporacion
tasa_evaporacion
0.01
0.5
0.1
0.01
1
NIL
HORIZONTAL

MONITOR
10
135
205
180
comida_recolectada
comida_recolectada
0
1
11

MONITOR
10
185
205
230
% viajes Fuente A
porcentaje_A
1
1
11

MONITOR
10
235
205
280
% viajes Fuente B
porcentaje_B
1
1
11

PLOT
700
10
1080
270
Comida recolectada
ticks
unidades
0.0
10.0
0
100
true
true
"" ""
PENS
"Fuente A" 1.0 0 -955883 true "" "plot viajes-A"
"Fuente B" 1.0 0 -1184463 true "" "plot viajes-B"
"total" 1.0 0 -16777216 true "" "plot comida_recolectada"
@#$#@#$#@
## QUE ES

Forrajeo de hormigas por estigmergia (Practica 3, ejercicio 4).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="evaporacion" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="1000"/>
    <metric>comida_recolectada</metric>
    <metric>viajes-A</metric>
    <metric>viajes-B</metric>
    <metric>porcentaje_A</metric>
    <metric>porcentaje_B</metric>
    <enumeratedValueSet variable="num_hormigas">
      <value value="100"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="tasa_evaporacion">
      <value value="0.01"/>
      <value value="0.05"/>
      <value value="0.1"/>
      <value value="0.2"/>
      <value value="0.35"/>
      <value value="0.5"/>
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
