;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;  Sistema para decidir si los intereses de un prestamo son deducibles  ;;;
;;;;;                usando logica por defecto en CLIPS                    ;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Descripcion:
; Este sistema decide si los intereses pagados por un prestamo son deducibles
; aplicando las siguientes reglas:
; - Los intereses de los prestamos son deducibles.
; - Los intereses de los prestamos personales no son deducibles.
; - Los intereses de los prestamos personales que se empleen para comprar una
;   vivienda son deducibles.
;
; Ejecucion en CLIPS:
; (clear)
; (load "prestamos_defecto.clp")
; (reset)
; (run)
;
; Casos de prueba:
; 1) Tipo: otro
;    Resultado: deducible.
; 2) Tipo: personal, uso: otro
;    Resultado: no deducible.
; 3) Tipo: personal, uso: vivienda
;    Resultado: deducible.

; Representacion:
; (prestamo actual) identifica el prestamo consultado
; (tipo actual personal|otro) indica si el prestamo es personal o no
; (uso actual vivienda|otro) indica el uso del prestamo
; (deducible actual si|no seguro|por_defecto) guarda la conclusion final
; (explicacion actual ?texto) guarda el motivo de la conclusion

(deffacts inicio
  (prestamo actual)
  (fase preguntar-tipo)
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; ENTRADA ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defrule preguntar_tipo
  ?f <- (fase preguntar-tipo)
  (prestamo ?p)
  =>
  (retract ?f)
  (printout t crlf "Tipo de prestamo:" crlf)
  (printout t "1. Personal" crlf)
  (printout t "2. Otro" crlf)
  (printout t "Elige una opcion: ")
  (bind ?r (read))
  (if (= ?r 1)
    then
      (assert (tipo ?p personal))
      (assert (fase preguntar-uso-personal))
    else
      (if (= ?r 2)
        then
          (assert (tipo ?p otro))
          (assert (uso ?p otro))
          (assert (fase razonar))
        else
          (printout t "Opcion no valida. Se asumira 'otro'." crlf)
          (assert (tipo ?p otro))
          (assert (uso ?p otro))
          (assert (fase razonar))))
)

(defrule preguntar_uso_personal
  ?f <- (fase preguntar-uso-personal)
  (prestamo ?p)
  (tipo ?p personal)
  =>
  (retract ?f)
  (printout t crlf "Uso del prestamo personal:" crlf)
  (printout t "1. Comprar vivienda" crlf)
  (printout t "2. Otro uso" crlf)
  (printout t "Elige una opcion: ")
  (bind ?r (read))
  (if (= ?r 1)
    then
      (assert (uso ?p vivienda))
    else
      (if (= ?r 2)
        then
          (assert (uso ?p otro))
        else
          (printout t "Opcion no valida. Se asumira 'otro uso'." crlf)
          (assert (uso ?p otro))))
  (assert (fase razonar))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;; RAZONAMIENTO ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Regla mas especifica: un prestamo personal usado para vivienda es deducible.
(defrule personal_vivienda_deducible
  (declare (salience 20))
  ?f <- (fase razonar)
  (prestamo ?p)
  (tipo ?p personal)
  (uso ?p vivienda)
  (not (deducible ?p ? ?))
  =>
  (retract ?f)
  (assert (deducible ?p si seguro))
  (assert (explicacion ?p "Es un prestamo personal empleado para comprar una vivienda, por lo que sus intereses son deducibles."))
  (assert (fase informar))
)

; Excepcion por defecto: un prestamo personal no es deducible.
(defrule personal_no_deducible
  (declare (salience 10))
  ?f <- (fase razonar)
  (prestamo ?p)
  (tipo ?p personal)
  (uso ?p otro)
  (not (deducible ?p ? ?))
  =>
  (retract ?f)
  (assert (deducible ?p no por_defecto))
  (assert (explicacion ?p "Asumimos que los intereses de un prestamo personal no son deducibles."))
  (assert (fase informar))
)

; Regla general por defecto: los prestamos son deducibles.
(defrule prestamo_deducible
  (declare (salience 0))
  ?f <- (fase razonar)
  (prestamo ?p)
  (tipo ?p otro)
  (not (deducible ?p ? ?))
  =>
  (retract ?f)
  (assert (deducible ?p si por_defecto))
  (assert (explicacion ?p "Asumimos por defecto que los intereses de los prestamos son deducibles."))
  (assert (fase informar))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; RESPUESTA ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Regla para informar que los intereses son deducibles.
(defrule informar_deducible
  ?f <- (fase informar)
  (prestamo ?p)
  (tipo ?p ?tipo)
  (uso ?p ?uso)
  (deducible ?p si ?nivel)
  (explicacion ?p ?texto)
  =>
  (retract ?f)
  (printout t crlf "Resultado final: los intereses del prestamo son deducibles." crlf)
  (printout t "Tipo: " ?tipo crlf)
  (printout t "Uso: " ?uso crlf)
  (printout t "Nivel: " ?nivel crlf)
  (printout t "Explicacion: " ?texto crlf)
)

; Regla para informar que no son deducibles.
(defrule informar_no_deducible
  ?f <- (fase informar)
  (prestamo ?p)
  (tipo ?p ?tipo)
  (uso ?p ?uso)
  (deducible ?p no ?nivel)
  (explicacion ?p ?texto)
  =>
  (retract ?f)
  (printout t crlf "Resultado final: los intereses del prestamo no son deducibles." crlf)
  (printout t "Tipo: " ?tipo crlf)
  (printout t "Uso: " ?uso crlf)
  (printout t "Nivel: " ?nivel crlf)
  (printout t "Explicacion: " ?texto crlf)
)