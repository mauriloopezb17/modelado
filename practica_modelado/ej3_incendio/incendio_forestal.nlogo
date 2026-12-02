;; =====================================================================
;; Practica 3 - Ejercicio 3: Propagacion de incendio forestal (percolacion)
;; Estados: verde = arbol sano, rojo = en llamas, negro = quemado,
;;          marron = cortafuegos (nunca puede arder)
;; =====================================================================
globals [ total-arboles ]

to setup
  clear-all
  ask patches [ set pcolor green ]
  if cortafuegos? [
    ask patches with [ (abs pxcor) = 20 ] [ set pcolor brown ]
  ]
  ifelse foco = "patch central"
    [ ask patch 0 0 [ set pcolor red ] ]
    [ ask patches with [ pxcor = min-pxcor ] [ set pcolor red ] ]
  set total-arboles count patches with [ pcolor = green or pcolor = red ]
  reset-ticks
end

to go
  let ardiendo patches with [ pcolor = red ]
  if not any? ardiendo [ stop ]
  ask ardiendo [
    ;; intenta incendiar a sus 4 vecinos ortogonales (N, S, E, O)
    ask neighbors4 with [ pcolor = green ] [
      if (random-float 100) < probabilidad_propagacion [ set pcolor red ]
    ]
    ;; despues de propagar, se convierte en ceniza
    set pcolor black
  ]
  tick
end

;; ---------------- indicadores ----------------
to-report quemados
  report count patches with [ pcolor = black ]
end

to-report en-llamas
  report count patches with [ pcolor = red ]
end

to-report porcentaje_quemado
  report 100 * quemados / total-arboles
end

;; 1 si el fuego llego al borde derecho del bosque
to-report atraveso?
  report ifelse-value (any? patches with [ pxcor = max-pxcor and pcolor = black ]) [ 1 ] [ 0 ]
end
@#$#@#$#@
GRAPHICS-WINDOW
220
10
634
424
-1
-1
4.0
1
10
1
1
1
0
0
0
1
-50
50
-50
50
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
probabilidad_propagacion
probabilidad_propagacion
0
100
60.0
1
1
%
HORIZONTAL

CHOOSER
10
95
205
140
foco
foco
"patch central" "fila izquierda"
0

SWITCH
10
147
205
180
cortafuegos?
cortafuegos?
1
1
-1000

MONITOR
10
187
205
232
arboles quemados
quemados
0
1
11

MONITOR
10
237
205
282
% bosque quemado
porcentaje_quemado
1
1
11

MONITOR
10
287
205
332
en llamas
en-llamas
0
1
11

PLOT
640
10
1020
270
Arboles quemados
ticks
patches
0.0
10.0
0
100
true
true
"" ""
PENS
"quemados" 1.0 0 -16777216 true "" "plot quemados"
"en llamas" 1.0 0 -2674135 true "" "plot en-llamas"
@#$#@#$#@
## QUE ES

Propagacion de un incendio forestal y umbral de percolacion (Practica 3, ejercicio 3).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="umbral_percolacion" repetitions="20" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="3000"/>
    <metric>porcentaje_quemado</metric>
    <metric>atraveso?</metric>
    <metric>ticks</metric>
    <steppedValueSet variable="probabilidad_propagacion" first="30" step="5" last="80"/>
    <enumeratedValueSet variable="foco">
      <value value="&quot;fila izquierda&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cortafuegos?">
      <value value="false"/>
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
