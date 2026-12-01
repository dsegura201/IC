;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;    Sistema de recomendacion de coches con factores de certeza     ;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Descripcion:
; Este sistema recomienda el tipo de coche mas aconsejable entre:
; - diesel
; - gasolina
; - hibrido_auto_recargable
; - gas
; - hibrido
; - electrico
; aplicando factores de certeza segun las reglas del enunciado.
;
; Ejecucion en CLIPS:
; (clear)
; (load "coches_factor_certeza.clp")
; (reset)
; (run)
;

; Representacion:
; (contexto ...) almacena las respuestas del usuario.
; (FactorCerteza ?tipo si|no ?fc ?explicacion) representa evidencia a favor
; o en contra de un tipo de coche.
; (Certeza ?tipo ?fc) representa la certeza final neta del tipo de coche.

(deftemplate contexto
  (slot km-menos-20000 (default desconocido))
  (slot remolque-pesado (default desconocido))
  (slot trayectos-largos (default desconocido))
  (slot presupuesto (default desconocido))
  (slot ciudad (default desconocido))
  (slot zbe (default desconocido))
  (slot beneficios-cero (default desconocido)))

(deftemplate fase
  (slot nombre))

(deftemplate FactorCerteza
  (slot tipo)
  (slot signo)
  (slot valor)
  (slot explicacion))

(deftemplate Certeza
  (slot tipo)
  (slot valor))

(deftemplate mejor
  (slot tipo)
  (slot valor))

; Inicializa el contexto, la fase inicial y los tipos de coche evaluables.
(deffacts inicio
  (contexto)
  (fase (nombre preguntar-km))
  (tipo_coche diesel)
  (tipo_coche gasolina)
  (tipo_coche hibrido_auto_recargable)
  (tipo_coche gas)
  (tipo_coche hibrido)
  (tipo_coche electrico))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; FUNCIONES ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Combina dos factores de certeza siguiendo las reglas clasicas de fusion.
(deffunction combinacion (?fc1 ?fc2)
  (if (and (> ?fc1 0) (> ?fc2 0))
    then
      (bind ?rv (- (+ ?fc1 ?fc2) (* ?fc1 ?fc2)))
    else
      (if (and (< ?fc1 0) (< ?fc2 0))
        then
          (bind ?rv (+ (+ ?fc1 ?fc2) (* ?fc1 ?fc2)))
        else
          (bind ?rv (/ (+ ?fc1 ?fc2) (- 1 (min (abs ?fc1) (abs ?fc2)))))))
  ?rv)

; Convierte el signo de una evidencia en texto legible.
(deffunction texto-signo (?signo)
  (if (eq ?signo si)
    then "a favor"
    else "en contra"))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; PREGUNTAS ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Pregunta si el usuario recorre menos de 20000 km al año.
(defrule preguntar-km
  ?f <- (fase (nombre preguntar-km))
  ?c <- (contexto)
  =>
  (retract ?f)
  (printout t crlf "Haces menos de 20000 km al año? (1=si 2=no): ")
  (bind ?r (read))
  (if (= ?r 1)
    then
      (modify ?c (km-menos-20000 si))
    else
      (if (= ?r 2)
        then
          (modify ?c (km-menos-20000 no))
        else
          (printout t "Opcion no valida. Se asumira 'no'." crlf)
          (modify ?c (km-menos-20000 no))))
  (assert (fase (nombre preguntar-remolque))))

; Pregunta si el usuario necesita remolcar mucho peso.
(defrule preguntar-remolque
  ?f <- (fase (nombre preguntar-remolque))
  ?c <- (contexto)
  =>
  (retract ?f)
  (printout t "Vas a remolcar un remolque con mucho peso? (1=si 2=no): ")
  (bind ?r (read))
  (if (= ?r 1)
    then
      (modify ?c (remolque-pesado si))
    else
      (if (= ?r 2)
        then
          (modify ?c (remolque-pesado no))
        else
          (printout t "Opcion no valida. Se asumira 'no'." crlf)
          (modify ?c (remolque-pesado no))))
  (assert (fase (nombre preguntar-largos))))

; Pregunta si predominan los trayectos largos.
(defrule preguntar-largos
  ?f <- (fase (nombre preguntar-largos))
  ?c <- (contexto)
  =>
  (retract ?f)
  (printout t "Haces muchos trayectos largos? (1=si 2=no): ")
  (bind ?r (read))
  (if (= ?r 1)
    then
      (modify ?c (trayectos-largos si))
    else
      (if (= ?r 2)
        then
          (modify ?c (trayectos-largos no))
        else
          (printout t "Opcion no valida. Se asumira 'no'." crlf)
          (modify ?c (trayectos-largos no))))
  (assert (fase (nombre preguntar-presupuesto))))

; Pregunta el nivel de presupuesto disponible.
(defrule preguntar-presupuesto
  ?f <- (fase (nombre preguntar-presupuesto))
  ?c <- (contexto)
  =>
  (retract ?f)
  (printout t "Presupuesto? (1=bajo 2=alto 3=otro): ")
  (bind ?r (read))
  (if (= ?r 1)
    then
      (modify ?c (presupuesto bajo))
    else
      (if (= ?r 2)
        then
          (modify ?c (presupuesto alto))
        else
          (if (= ?r 3)
            then
              (modify ?c (presupuesto otro))
            else
              (printout t "Opcion no valida. Se asumira 'otro'." crlf)
              (modify ?c (presupuesto otro)))))
  (assert (fase (nombre preguntar-ciudad))))

; Pregunta si el uso principal del coche sera urbano.
(defrule preguntar-ciudad
  ?f <- (fase (nombre preguntar-ciudad))
  ?c <- (contexto)
  =>
  (retract ?f)
  (printout t "Circulas fundamentalmente por ciudad? (1=si 2=no): ")
  (bind ?r (read))
  (if (= ?r 1)
    then
      (modify ?c (ciudad si))
    else
      (if (= ?r 2)
        then
          (modify ?c (ciudad no))
        else
          (printout t "Opcion no valida. Se asumira 'no'." crlf)
          (modify ?c (ciudad no))))
  (assert (fase (nombre preguntar-zbe))))

; Pregunta si el usuario viajara a ciudades con ZBE.
(defrule preguntar-zbe
  ?f <- (fase (nombre preguntar-zbe))
  ?c <- (contexto)
  =>
  (retract ?f)
  (printout t "Vas a viajar a ciudades con ZBE? (1=si 2=no): ")
  (bind ?r (read))
  (if (= ?r 1)
    then
      (modify ?c (zbe si))
    else
      (if (= ?r 2)
        then
          (modify ?c (zbe no))
        else
          (printout t "Opcion no valida. Se asumira 'no'." crlf)
          (modify ?c (zbe no))))
  (assert (fase (nombre preguntar-cero))))

; Pregunta si existen beneficios locales para etiqueta Cero.
(defrule preguntar-cero
  ?f <- (fase (nombre preguntar-cero))
  ?c <- (contexto)
  =>
  (retract ?f)
  (printout t "Tu ciudad tiene beneficios para vehiculos con etiqueta Cero? (1=si 2=no): ")
  (bind ?r (read))
  (if (= ?r 1)
    then
      (modify ?c (beneficios-cero si))
    else
      (if (= ?r 2)
        then
          (modify ?c (beneficios-cero no))
        else
          (printout t "Opcion no valida. Se asumira 'no'." crlf)
          (modify ?c (beneficios-cero no))))
  (assert (fase (nombre evaluar))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; REGLAS FC ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Aporta evidencia a favor de gasolina cuando se recorren pocos kilometros.
(defrule regla-km-gasolina
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (km-menos-20000 si))
  =>
  (assert (FactorCerteza (tipo gasolina) (signo si) (valor 0.6)
                         (explicacion "Hacer menos de 20000 km al año favorece gasolina (FC 0.6)."))))

; Aporta evidencia a favor de hibrido auto-recargable con pocos kilometros.
(defrule regla-km-hibrido-auto
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (km-menos-20000 si))
  =>
  (assert (FactorCerteza (tipo hibrido_auto_recargable) (signo si) (valor 0.8)
                         (explicacion "Hacer menos de 20000 km al año favorece hibrido auto-recargable (FC 0.8)."))))

; Aporta evidencia a favor de diesel si se va a remolcar mucho peso.
(defrule regla-remolque-diesel
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (remolque-pesado si))
  =>
  (assert (FactorCerteza (tipo diesel) (signo si) (valor 0.5)
                         (explicacion "Remolcar mucho peso favorece diesel (FC 0.5)."))))

; Penaliza electrico cuando predominan los trayectos largos.
(defrule regla-largos-no-electrico
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (trayectos-largos si))
  =>
  (assert (FactorCerteza (tipo electrico) (signo no) (valor 0.9)
                         (explicacion "Muchos trayectos largos desaconsejan electrico (FC -0.9)."))))

; Penaliza gas cuando predominan los trayectos largos.
(defrule regla-largos-no-gas
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (trayectos-largos si))
  =>
  (assert (FactorCerteza (tipo gas) (signo no) (valor 0.3)
                         (explicacion "Muchos trayectos largos desaconsejan GAS (FC -0.3)."))))

; Aporta evidencia a favor de gasolina con presupuesto bajo.
(defrule regla-presupuesto-bajo-gasolina
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (presupuesto bajo))
  =>
  (assert (FactorCerteza (tipo gasolina) (signo si) (valor 0.7)
                         (explicacion "Presupuesto bajo favorece gasolina (FC 0.7)."))))

; Aporta evidencia a favor de gas con presupuesto bajo.
(defrule regla-presupuesto-bajo-gas
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (presupuesto bajo))
  =>
  (assert (FactorCerteza (tipo gas) (signo si) (valor 0.6)
                         (explicacion "Presupuesto bajo favorece GAS (FC 0.6)."))))

; Aporta evidencia a favor de hibrido con presupuesto alto.
(defrule regla-presupuesto-alto-hibrido
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (presupuesto alto))
  =>
  (assert (FactorCerteza (tipo hibrido) (signo si) (valor 0.6)
                         (explicacion "Presupuesto alto favorece hibrido (FC 0.6)."))))

; Aporta evidencia a favor de electrico con presupuesto alto.
(defrule regla-presupuesto-alto-electrico
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (presupuesto alto))
  =>
  (assert (FactorCerteza (tipo electrico) (signo si) (valor 0.7)
                         (explicacion "Presupuesto alto favorece electrico (FC 0.7)."))))

; Aporta evidencia a favor de electrico para uso principalmente urbano.
(defrule regla-ciudad-electrico
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (ciudad si))
  =>
  (assert (FactorCerteza (tipo electrico) (signo si) (valor 0.8)
                         (explicacion "Circular fundamentalmente por ciudad favorece electrico (FC 0.8)."))))

; Penaliza gasolina si el usuario necesita entrar en ciudades con ZBE.
(defrule regla-zbe-no-gasolina
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (zbe si))
  =>
  (assert (FactorCerteza (tipo gasolina) (signo no) (valor 0.8)
                         (explicacion "Viajar a ciudades con ZBE desaconseja gasolina (FC -0.8)."))))

; Penaliza hibrido auto-recargable si el usuario necesita entrar en ZBE.
(defrule regla-zbe-no-hibrido-auto
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (zbe si))
  =>
  (assert (FactorCerteza (tipo hibrido_auto_recargable) (signo no) (valor 0.3)
                         (explicacion "Viajar a ciudades con ZBE desaconseja hibrido auto-recargable (FC -0.3)."))))

; Aporta evidencia extra a favor de electrico por ventajas de etiqueta Cero.
(defrule regla-beneficios-cero-electrico
  (declare (salience 20))
  (fase (nombre evaluar))
  (contexto (beneficios-cero si))
  =>
  (assert (FactorCerteza (tipo electrico) (signo si) (valor 0.2)
                         (explicacion "Los beneficios para etiqueta Cero favorecen electrico (FC 0.2)."))))

;;;;;;;;;;;;;;;;;;;;;;;; COMBINAR FACTORES DE CERTEZA ;;;;;;;;;;;;;;;;;;;;;;;;

; Cierra la fase de evaluacion y pasa a la fase de informe.
(defrule pasar-a-informar
  (declare (salience -10))
  ?f <- (fase (nombre evaluar))
  =>
  (retract ?f)
  (assert (fase (nombre informar))))

; Fusiona evidencias del mismo signo para un mismo tipo de coche.
(defrule combinar-mismo-signo
  (declare (salience 10))
  ?f <- (FactorCerteza (tipo ?t) (signo ?s) (valor ?fc1) (explicacion ?e1))
  ?g <- (FactorCerteza (tipo ?t) (signo ?s) (valor ?fc2) (explicacion ?e2))
  (test (< (fact-index ?f) (fact-index ?g)))
  =>
  (retract ?f ?g)
  (assert (FactorCerteza (tipo ?t)
                         (signo ?s)
                         (valor (combinacion ?fc1 ?fc2))
                         (explicacion (str-cat ?e1 " | " ?e2)))))

; Calcula la certeza neta cuando hay evidencias a favor y en contra.
(defrule certeza-con-signos
  (declare (salience 5))
  (fase (nombre informar))
  (FactorCerteza (tipo ?t) (signo si) (valor ?fc1))
  (FactorCerteza (tipo ?t) (signo no) (valor ?fc2))
  (not (Certeza (tipo ?t)))
  =>
  (assert (Certeza (tipo ?t) (valor (- ?fc1 ?fc2)))))

; Calcula la certeza final cuando solo hay evidencias positivas.
(defrule certeza-solo-positiva
  (declare (salience 4))
  (fase (nombre informar))
  (FactorCerteza (tipo ?t) (signo si) (valor ?fc))
  (not (FactorCerteza (tipo ?t) (signo no)))
  (not (Certeza (tipo ?t)))
  =>
  (assert (Certeza (tipo ?t) (valor ?fc))))

; Calcula la certeza final cuando solo hay evidencias negativas.
(defrule certeza-solo-negativa
  (declare (salience 4))
  (fase (nombre informar))
  (FactorCerteza (tipo ?t) (signo no) (valor ?fc))
  (not (FactorCerteza (tipo ?t) (signo si)))
  (not (Certeza (tipo ?t)))
  =>
  (assert (Certeza (tipo ?t) (valor (- 0 ?fc)))))

; Asigna certeza cero a los tipos sin evidencias registradas.
(defrule certeza-cero-por-ausencia
  (declare (salience 3))
  (fase (nombre informar))
  (tipo_coche ?t)
  (not (FactorCerteza (tipo ?t)))
  (not (Certeza (tipo ?t)))
  =>
  (assert (Certeza (tipo ?t) (valor 0))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; INFORMAR ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Imprime la certeza calculada para cada tipo de coche una sola vez.
(defrule imprimir-certezas
  (declare (salience 2))
  (fase (nombre informar))
  (Certeza (tipo ?t) (valor ?fc))
  (not (impreso ?t))
  =>
  (assert (impreso ?t))
  (printout t crlf ?t ": " ?fc))

; Inicializa el mejor candidato con la primera certeza disponible.
(defrule candidato-inicial
  (declare (salience 1))
  (fase (nombre informar))
  (Certeza (tipo ?t) (valor ?fc))
  (not (mejor))
  =>
  (assert (mejor (tipo ?t) (valor ?fc))))

; Sustituye el mejor candidato si aparece otro con mayor certeza.
(defrule actualizar-mejor
  (declare (salience 1))
  ?m <- (mejor (tipo ?t1) (valor ?fc1))
  (Certeza (tipo ?t2) (valor ?fc2))
  (test (> ?fc2 ?fc1))
  =>
  (retract ?m)
  (assert (mejor (tipo ?t2) (valor ?fc2))))

; Muestra la recomendacion final cuando existe evidencia positiva asociada.
(defrule imprimir-explicacion-mejor-positiva
  (declare (salience -5))
  ?f <- (fase (nombre informar))
  (mejor (tipo ?t) (valor ?fc))
  (FactorCerteza (tipo ?t) (signo si) (explicacion ?exp))
  (not (resultado-final-impreso))
  =>
  (assert (resultado-final-impreso))
  (retract ?f)
  (printout t crlf crlf "Recomendacion final: " ?t crlf)
  (printout t "Certeza final: " ?fc crlf)
  (printout t "Justificacion principal: " ?exp crlf))

; Muestra la recomendacion final cuando no hay evidencia positiva directa.
(defrule imprimir-explicacion-mejor-neutra
  (declare (salience -6))
  ?f <- (fase (nombre informar))
  (mejor (tipo ?t) (valor ?fc))
  (not (FactorCerteza (tipo ?t) (signo si)))
  (not (resultado-final-impreso))
  =>
  (assert (resultado-final-impreso))
  (retract ?f)
  (printout t crlf crlf "Recomendacion final: " ?t crlf)
  (printout t "Certeza final: " ?fc crlf)
  (printout t "Justificacion principal: es la alternativa menos penalizada con la informacion disponible." crlf))