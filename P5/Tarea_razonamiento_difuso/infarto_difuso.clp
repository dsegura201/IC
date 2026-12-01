;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;         Sistema difuso para estimar el riesgo de infarto          ;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Entradas:
; - IMC
; - edad
; - colesterol
;
; Salida:
; - riesgo_de_infarto, valor entre 0 y 10
;
; Reglas del sistema:
; - Si el IMC es elevado y el colesterol es normal, el riesgo es medio.
; - Si el IMC es elevado y la edad es avanzada, el riesgo es alto.
; - Si el IMC es muy elevado, el riesgo es muy alto.
; - Si el colesterol es alto, el riesgo es alto.
; - Si el colesterol es muy alto, el riesgo es muy alto.
; - En otro caso, el riesgo es bajo.
;
; Ejecucion:
; (clear)
; (load "infarto_difuso.clp")
; (reset)
; (run)

; Calcula el grado de pertenencia trapezoidal de un valor a un conjunto difuso.
(deffunction membership (?value ?a ?b ?c ?d)
(if  (< ?value ?a) then (bind ?rv 0)
        else
           (if (< ?value ?b) then (bind ?rv (/ (- ?value ?a) (- ?b ?a)))
               else
                 (if  (< ?value ?c) then (bind ?rv 1)
                     else
                       (if (< ?value ?d) then (bind ?rv (/ (- ?d ?value) (- ?d ?c)))
                            else (bind ?rv 0)
                       )
                 )
           )
)
?rv
)

; Calcula el centro de gravedad aproximado de un conjunto trapezoidal.
(deffunction center_of_gravity (?a ?b ?c ?d)
   (bind ?ati (/ (- ?b ?a) 2))
   (bind ?atd (/ (- ?d ?c) 2))
   (bind ?rv (/ (+ (+ ?b ?c) (- ?atd ?ati)) 2))
   ?rv
)

; Combina dos grados de verdad mediante una conjuncion producto.
(deffunction conjuncion (?x ?y)
   (bind ?rv (* ?x ?y))
   ?rv
)

;;;;;;;;;;;;;;;;;;;;;;;;;; CONOCIMIENTO ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Entradas: IMC, edad y colesterol de una persona (dato ?variable ?valor)
; Salidas: riesgo de infarto (fuzzy inference ?variable ?valor)

; Declara las variables difusas de entrada y salida del sistema.
(deffacts variables_difusas
   (variable imc)
   (variable edad)
   (variable colesterol)
   (variable riesgo_de_infarto)
)

; Define los conjuntos difusos asociados a cada variable.
(deffacts conjuntos_difusos
   (cd imc normal 0 0 24 27)
   (cd imc elevado 25 27 31 34)
   (cd imc muy_elevado 32 35 60 60)

   (cd edad joven 0 0 30 40)
   (cd edad media 35 45 55 65)
   (cd edad avanzada 60 70 100 100)

   (cd colesterol normal 0 0 190 210)
   (cd colesterol alto 200 220 235 250)
   (cd colesterol muy_alto 240 260 400 400)

   (cd riesgo_de_infarto bajo 0 0 2 4)
   (cd riesgo_de_infarto medio 3 4.5 5.5 7)
   (cd riesgo_de_infarto alto 6 7 8 9)
   (cd riesgo_de_infarto muy_alto 8.5 9.2 10 10)
)

; Recoge la base de reglas difusas y sus explicaciones en lenguaje natural.
(deffacts reglas
   (regla 1 antecedente imc elevado)
   (regla 1 antecedente colesterol normal)
   (regla 1 consecuente riesgo_de_infarto medio)
   (regla 1 explicacion "Si el IMC es elevado y el colesterol es normal, el riesgo de infarto es medio")

   (regla 2 antecedente imc elevado)
   (regla 2 antecedente edad avanzada)
   (regla 2 consecuente riesgo_de_infarto alto)
   (regla 2 explicacion "Si el IMC es elevado y la edad es avanzada, el riesgo de infarto es alto")

   (regla 3 antecedente imc muy_elevado)
   (regla 3 consecuente riesgo_de_infarto muy_alto)
   (regla 3 explicacion "Si el IMC es muy elevado, el riesgo de infarto es muy alto")

   (regla 4 antecedente colesterol alto)
   (regla 4 consecuente riesgo_de_infarto alto)
   (regla 4 explicacion "Si el colesterol es alto, el riesgo de infarto es alto")

   (regla 5 antecedente colesterol muy_alto)
   (regla 5 consecuente riesgo_de_infarto muy_alto)
   (regla 5 explicacion "Si el colesterol es muy alto, el riesgo de infarto es muy alto")
)

; Evalua el grado de cumplimiento de cada dato respecto a cada etiqueta difusa.
(defrule cumplimiento_predicado_difuso
   (declare (salience 3))
   (modulo calculo_fuzzy)
   (cd ?v ?l ?a ?b ?c ?d)
   (dato ?v ?x)
=>
   (bind ?g (membership ?x ?a ?b ?c ?d))
   (assert (fuzzy cumplimiento ?v ?l ?g))
   (if (> ?g 0) then (printout t ?v " es " ?l " en grado " ?g crlf))
)

; Genera coincidencias parciales entre antecedentes de reglas y hechos difusos.
(defrule matching_antecedente_simple
   (declare (salience 2))
   (modulo calculo_fuzzy)
   (regla ?r antecedente ?v ?l)
   (fuzzy cumplimiento ?v ?l ?g)
=>
   (assert (fuzzy matching ?r ?g ?v))
)

; Inicializa el grado acumulado de una regla con su primer antecedente emparejado.
(defrule matching_antecedente_1
   (declare (salience 2))
   (modulo calculo_fuzzy)
   ?f <- (fuzzy matching ?r ?g ?v)
   (not (fuzzy matching_antecedente_regla ?r ?))
=>
   (assert (fuzzy matching_antecedente_regla ?r ?g))
   (retract ?f)
)

; Acumula el matching de varios antecedentes de una misma regla.
(defrule matching_antecedente
   (declare (salience 2))
   (modulo calculo_fuzzy)
   ?f <- (fuzzy matching ?r ?g ?v)
   ?h<- (fuzzy matching_antecedente_regla ?r ?g1)
=>
   (retract ?f ?h)
   (assert (fuzzy matching_antecedente_regla ?r (conjuncion ?g1 ?g)))
)

; Dispara una regla difusa y genera su consecuente con el grado obtenido.
(defrule inferencia_difusa
   (declare (salience 1))
   (modulo calculo_fuzzy)
   (fuzzy matching_antecedente_regla ?r ?g1)
   (test (> ?g1 0))
   (regla ?r consecuente ?v ?l)
   (regla ?r explicacion ?text)
=>
   (assert (fuzzy inferido ?v ?l ?g1))
   (printout t "Se va a aplicar la regla " ?text  crlf)
)

; En otro caso, el riesgo de infarto es bajo.
; Aplica la regla por defecto cuando ninguna regla tiene activacion positiva.
(defrule inferencia_por_defecto
   (declare (salience 0))
   (modulo calculo_fuzzy)
   (not (fuzzy matching_antecedente_regla ?r ?g&:(> ?g 0)))
=>
   (assert (fuzzy inferido riesgo_de_infarto bajo 1))
   (printout t "Se va a aplicar la regla En otro caso, el riesgo de infarto es bajo" crlf)
)

; Genera las contribuciones individuales al numerador y denominador de la salida.
(defrule concrecion_individual
   (modulo calculo_fuzzy)
   (fuzzy inferido ?v ?l ?g1)
   (cd ?v ?l ?a ?b ?c ?d)
=>
   (assert (fuzzy sumando_numerador ?v (* ?g1 (center_of_gravity ?a ?b ?c ?d))))
   (assert (fuzzy sumando_denominador ?v ?g1))
)

; Acumula los sumandos del numerador para la desfusificacion.
(defrule concrecion_numerador
   (modulo calculo_fuzzy)
   ?g<- (fuzzy numerador ?v ?x)
   ?f <- (fuzzy sumando_numerador ?v ?y)
=>
   (assert (fuzzy numerador ?v (+ ?x ?y)))
   (retract ?f ?g)
)

; Acumula los sumandos del denominador para la desfusificacion.
(defrule concrecion_denominador
   (modulo calculo_fuzzy)
   ?g<- (fuzzy denominador ?v ?x)
   ?f <- (fuzzy sumando_denominador ?v ?y)
=>
   (assert (fuzzy denominador ?v (+ ?x ?y)))
   (retract ?f ?g)
)

; Calcula e imprime el valor crisp final inferido para la salida.
(defrule respuesta
   (declare (salience -1))
   (modulo calculo_fuzzy)
   (fuzzy numerador ?v ?n)
   (fuzzy denominador ?v ?d)
   (test (> ?d 0))
=>
   (assert (fuzzy valor_inferido ?v (/ ?n ?d)))
   (printout t "Aplicando esta(s) regla(s) el valor de " ?v " es " (/ ?n ?d)  crlf)
)

; Cierra el modulo difuso al terminar la inferencia.
(defrule salir
   (declare (salience -2))
   ?f <- (modulo calculo_fuzzy)
=>
   (retract ?f)
)

; Inicia la limpieza de hechos difusos de una ejecucion anterior.
(defrule iniciar_proceso
   (declare (salience 5))
   (modulo calculo_fuzzy)
=>
   (assert (borrar_datos_ejecucion_anterior))
)

; Elimina los hechos difusos residuales antes de una nueva inferencia.
(defrule borrar_datos_ejecucion_anterior
   (declare (salience 5))
   (modulo calculo_fuzzy)
   (borrar_datos_ejecucion_anterior)
   ?f <- (fuzzy $?)
=>
   (retract ?f)
)

; Retira la marca de limpieza cuando ya no quedan hechos difusos antiguos.
(defrule borrar_borrar_datos
   (declare (salience 5))
   (modulo calculo_fuzzy)
   ?f<- (borrar_datos_ejecucion_anterior)
   (not (fuzzy $?))
=>
   (retract ?f)
)

; Inicializa acumuladores para la variable de salida difusa.
(defrule inicializar_fuzzy_inference
   (declare (salience 4))
   (modulo calculo_fuzzy)
   (regla ? consecuente ?v ?)
=>
   (assert (fuzzy numerador ?v 0))
   (assert (fuzzy denominador ?v 0))
)

; Marca la fase inicial del cuestionario interactivo.
(deffacts inicio_preguntas
   (fase preguntar_imc)
)

; Solicita al usuario el valor del IMC.
(defrule pregunta_imc
   ?f <- (fase preguntar_imc)
=>
   (retract ?f)
   (printout t "IMC: ")
   (assert (dato imc (read)))
   (assert (fase preguntar_edad))
)

; Solicita al usuario la edad.
(defrule pregunta_edad
   ?f <- (fase preguntar_edad)
=>
   (retract ?f)
   (printout t "Edad: ")
   (assert (dato edad (read)))
   (assert (fase preguntar_colesterol))
)

; Solicita al usuario el nivel de colesterol.
(defrule pregunta_colesterol
   ?f <- (fase preguntar_colesterol)
=>
   (retract ?f)
   (printout t "Colesterol: ")
   (assert (dato colesterol (read)))
   (assert (fase lanzar_modulo))
)

; Activa el modulo que realiza el calculo difuso.
(defrule lanzar_modulo_difuso
   ?f <- (fase lanzar_modulo)
=>
   (retract ?f)
   (assert (modulo calculo_fuzzy))
)