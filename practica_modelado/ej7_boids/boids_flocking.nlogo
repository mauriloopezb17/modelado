;; =====================================================================
;; Practica 3 - Ejercicio 7: Comportamiento colectivo - Boids (flocking)
;; =====================================================================
globals [ radio_vision radio_separacion giro_maximo ]

to setup
  clear-all
  set radio_vision 5
  set radio_separacion 2
  set giro_maximo 20
  create-turtles 100 [
    setxy random-xcor random-ycor
    set heading random 360
    set shape "triangle"
    set size 1.5
    set color yellow
  ]
  reset-ticks
end

to go
  ask turtles [ volar ]      ;; cada agente decide su giro
  ask turtles [ fd 1 ]       ;; velocidad constante 1
  tick
end

to volar
  let vecinos other turtles in-radius radio_vision
  ifelse not any? vecinos [
    ;; sin vecinos: mantiene su rumbo con una pequena perturbacion
    rt (random 10) - (random 10)
  ] [
    let vx 0
    let vy 0
    ;; 1. Separacion: angulo promedio opuesto a los vecinos muy cercanos
    let cercanos vecinos with [ (distance myself) < radio_separacion and (distance myself) > 0 ]
    if any? cercanos [
      let sx mean [ sin (towards myself) ] of cercanos
      let sy mean [ cos (towards myself) ] of cercanos
      if (sx != 0) or (sy != 0) [
        let ang atan sx sy
        set vx vx + peso_separacion * (sin ang)
        set vy vy + peso_separacion * (cos ang)
      ]
    ]
    ;; 2. Alineacion: orientacion promedio de los vecinos (via sin/cos)
    let ax mean [ dx ] of vecinos
    let ay mean [ dy ] of vecinos
    if (ax != 0) or (ay != 0) [
      let ang atan ax ay
      set vx vx + peso_alineacion * (sin ang)
      set vy vy + peso_alineacion * (cos ang)
    ]
    ;; 3. Cohesion: angulo hacia el centro de masa de los vecinos
    ;;    (posiciones relativas, para respetar el world wrapping)
    let lejanos vecinos with [ (distance myself) > 0 ]
    if any? lejanos [
      let cx mean [ (distance myself) * (sin ((towards myself) + 180)) ] of lejanos
      let cy mean [ (distance myself) * (cos ((towards myself) + 180)) ] of lejanos
      if (cx != 0) or (cy != 0) [
        let ang atan cx cy
        set vx vx + peso_cohesion * (sin ang)
        set vy vy + peso_cohesion * (cos ang)
      ]
    ]
    ;; combinacion ponderada y giro limitado a 20 grados
    if (vx != 0) or (vy != 0) [
      let giro subtract-headings (atan vx vy) heading
      if giro > giro_maximo [ set giro giro_maximo ]
      if giro < (- giro_maximo) [ set giro (- giro_maximo) ]
      rt giro
    ]
  ]
end

;; ---------------- indicadores ----------------
;; magnitud del vector promedio de direccion (0 = caos, 1 = todos alineados)
to-report polarizacion
  report sqrt (((mean [ dx ] of turtles) ^ 2) + ((mean [ dy ] of turtles) ^ 2))
end

to-report vecinos_promedio
  report mean [ count other turtles in-radius radio_vision ] of turtles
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
peso_separacion
peso_separacion
0
3
1.5
0.1
1
NIL
HORIZONTAL

SLIDER
10
95
205
128
peso_alineacion
peso_alineacion
0
3
1.0
0.1
1
NIL
HORIZONTAL

SLIDER
10
135
205
168
peso_cohesion
peso_cohesion
0
3
1.0
0.1
1
NIL
HORIZONTAL

MONITOR
10
175
205
220
polarizacion
polarizacion
3
1
11

MONITOR
10
225
205
270
vecinos_promedio
vecinos_promedio
2
1
11

PLOT
700
10
1080
250
Polarizacion
ticks
0 a 1
0.0
10.0
0
1
true
true
"" ""
PENS
"polarizacion" 1.0 0 -2674135 true "" "plot polarizacion set-plot-x-range 0 max (list 10 ticks)"

PLOT
700
260
1080
460
Vecinos promedio
ticks
vecinos
0.0
10.0
0
10
true
true
"" ""
PENS
"vecinos" 1.0 0 -13345367 true "" "plot vecinos_promedio"
@#$#@#$#@
## QUE ES

Modelo Boids de comportamiento colectivo (Practica 3, ejercicio 7).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

triangle
true
0
Polygon -7500403 true true 150 30 15 255 285 255
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="transicion_orden" repetitions="30" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="500"/>
    <metric>polarizacion</metric>
    <metric>vecinos_promedio</metric>
    <enumeratedValueSet variable="peso_separacion">
      <value value="1.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peso_cohesion">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peso_alineacion">
      <value value="0"/>
      <value value="0.3"/>
      <value value="0.6"/>
      <value value="1"/>
      <value value="1.5"/>
      <value value="2.5"/>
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
