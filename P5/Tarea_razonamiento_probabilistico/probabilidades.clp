;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;   RAZONAMIENTO BAYESIANO   ;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Este sistema adapta paludismo.clp al ejercicio de probabilidades del PDF.
;
; Hipotesis principal: gusta_pasta
;
; Factores que influyen:
;   - edad: joven, mediana, mayor
;   - comio_pasta_ayer: si, no
;
; Efectos o evidencias:
;   - restaurantes_italianos: si, no
;   - frecuencia_pasta: esporadicamente, habitualmente, frecuentemente
;   - necesidad_energetica: alta, no_alta
;
; ALGUNOS CASOS DE PRUEBA (que se corresponden con los apartados del PDF):
;
; Orden de entrada del programa:
; 1. edad
; 2. comio_pasta_ayer
; 3. restaurantes_italianos
; 4. frecuencia_pasta
; 5. necesidad_energetica
;
; Opciones:
; edad -> 1=joven 2=mediana 3=mayor 4=Desconocido
; comio_pasta_ayer -> 1=si 2=no 3=Desconocido
; restaurantes_italianos -> 1=si 2=no 3=Desconocido
; frecuencia_pasta -> 1=esporadicamente 2=habitualmente 3=frecuentemente 4=Desconocido
; necesidad_energetica -> 1=alta 2=no_alta 3=Desconocido
;
; -------------------------------------------------------------------------
; Caso 1 - Apartado 2 del PDF
; Entradas: 1 2 1 1 3
; Resultado esperado: P(gusta_pasta=si | evidencia) ~= 0.8901
; Resultado obtenido: 0.89010989010989
;
; Caso 2 - Apartado 3 del PDF
; Entradas: 3 1 1 3 3
; Resultado esperado: P(no gusta_pasta | evidencia) ~= 0.1290
; Resultado obtenido:
; P(gusta_pasta | evidencia) ~= 0.870967741935484
; P(no gusta_pasta | evidencia) ~= 0.129032258064516
;
; Caso 3 - Apartado 4 del PDF
; Entradas: 4 2 1 3 3
; Resultado esperado: P(gusta_pasta=si | evidencia) ~= 0.9871
; Resultado obtenido: 0.987154150197629
;
; Caso 4 - Apartado 5 del PDF
; Entradas: 4 2 1 3 1
; Resultado esperado: P(gusta_pasta=si | evidencia) ~= 0.9963
; Resultado obtenido: 0.99629576862801
; -------------------------------------------------------------------------

; Define las relaciones causales entre variables explicativas, hipotesis y efectos.
(deffacts relaciones_causa_efecto
  (influye edad gusta_pasta)
  (influye comio_pasta_ayer gusta_pasta)
  (efecto restaurantes_italianos gusta_pasta)
  (efecto frecuencia_pasta gusta_pasta)
  (efecto necesidad_energetica gusta_pasta)
)

; Recoge las probabilidades a priori de las variables que influyen.
(deffacts probabilidad_variables_que_influyen
  (prob edad joven 0.4)
  (prob edad mediana 0.4)
  (prob edad mayor 0.2)
  (prob comio_pasta_ayer si 0.3)
  (prob comio_pasta_ayer no 0.7)
)

; Define la probabilidad de la hipotesis segun las combinaciones de causas.
(deffacts distribucion_segun_valores_variables_que_influyen
  (probcond2 gusta_pasta SI edad joven comio_pasta_ayer si 0.5)
  (probcond2 gusta_pasta SI edad joven comio_pasta_ayer no 0.9)
  (probcond2 gusta_pasta SI edad mediana comio_pasta_ayer si 0.4)
  (probcond2 gusta_pasta SI edad mediana comio_pasta_ayer no 0.7)
  (probcond2 gusta_pasta SI edad mayor comio_pasta_ayer si 0.2)
  (probcond2 gusta_pasta SI edad mayor comio_pasta_ayer no 0.5)
)

; Recoge las probabilidades condicionales de los efectos observables.
(deffacts probabilidad_efectos
  (probcond restaurantes_italianos si gusta_pasta SI 0.9)
  (probcond restaurantes_italianos si gusta_pasta NO 0.2)

  (probcond frecuencia_pasta esporadicamente gusta_pasta SI 0.1)
  (probcond frecuencia_pasta habitualmente gusta_pasta SI 0.3)
  (probcond frecuencia_pasta frecuentemente gusta_pasta SI 0.6)
  (probcond frecuencia_pasta esporadicamente gusta_pasta NO 0.5)
  (probcond frecuencia_pasta habitualmente gusta_pasta NO 0.4)
  (probcond frecuencia_pasta frecuentemente gusta_pasta NO 0.1)

  (probcond necesidad_energetica alta gusta_pasta SI 0.7)
  (probcond necesidad_energetica alta gusta_pasta NO 0.2)
)

; Inicializamos valores para calculos a partir de probcond2.
; Inicializa acumuladores para deducir probabilidades conjuntas y marginales.
(deffacts inicializacion_probabilidades
  (probconj2 gusta_pasta SI edad joven 0)
  (probconj2 gusta_pasta SI edad mediana 0)
  (probconj2 gusta_pasta SI edad mayor 0)
  (probconj2 gusta_pasta SI comio_pasta_ayer si 0)
  (probconj2 gusta_pasta SI comio_pasta_ayer no 0)
  (prob gusta_pasta SI 0)
)


; Presenta el sistema e inicia la fase de informacion de datos conocidos.
(defrule inicio
  =>
  (printout t "Este es un sistema para estimar la probabilidad de que a una persona le guste comer pasta" crlf)
  (assert (informar datos))
  (printout t crlf crlf "DATOS: Los datos estadisticos de que dispongo son:" crlf)
)

;;;; MODULO INFORMAR DATOS ;;;;

; Muestra las probabilidades simples de las variables causales.
(defrule mostrar_prob_simples
  (declare (salience 10))
  (informar datos)
  (influye ?i ?X)
  (prob ?i ?v ?p)
  =>
  (printout t "Probabilidad de " ?i "=" ?v " es " ?p crlf)
)

; Muestra probabilidades condicionales de efectos dado que gusta la pasta.
(defrule mostrar_prob_condicionales
  (declare (salience 9))
  (informar datos)
  (efecto ?e ?X)
  (probcond ?e ?v ?X SI ?p)
  =>
  (printout t "Probabilidad de " ?e "=" ?v " si " ?X " es " ?p crlf)
)

; Muestra probabilidades condicionales de efectos dado que no gusta la pasta.
(defrule mostrar_prob_condicionales_bis
  (declare (salience 9))
  (informar datos)
  (efecto ?e ?X)
  (probcond ?e ?v ?X NO ?p)
  =>
  (printout t "Probabilidad de " ?e "=" ?v " si no " ?X " es " ?p crlf)
)

; Muestra la distribucion de la hipotesis condicionada a dos causas.
(defrule mostrar_prob_condicionales2
  (declare (salience 8))
  (informar datos)
  (probcond2 ?X SI ?i1 ?v1 ?i2 ?v2 ?p)
  =>
  (printout t "Probabilidad de " ?X " si " ?i1 "=" ?v1 " y " ?i2 "=" ?v2 " es " ?p crlf)
)

; Cierra la fase informativa y pasa a las deducciones previas.
(defrule ir_a_deducciones_simples
  (informar datos)
  =>
  (printout t crlf crlf "DEDUCCIONES SIMPLES:" crlf)
  (assert (deducciones simples))
)

;;;;;;; MODULO DEDUCCIONES SIMPLES

; Deduce la probabilidad del valor negado a partir de su complementaria.
(defrule calcula_condicionada_negado
  (declare (salience 3))
  (deducciones simples)
  (probcond ?e si ?X ?v ?p)
  =>
  (assert (probcond ?e no ?X ?v (- 1 ?p)))
)

; Deducciones adicionales para necesidad energetica.
; Deduce la probabilidad de necesidad energetica no alta si gusta la pasta.
(defrule calcula_condicionada_necesidad_no_alta_si
  (declare (salience 3))
  (deducciones simples)
  (probcond necesidad_energetica alta gusta_pasta SI ?p)
  =>
  (assert (probcond necesidad_energetica no_alta gusta_pasta SI (- 1 ?p)))
)

; Deduce la probabilidad de necesidad energetica no alta si no gusta la pasta.
(defrule calcula_condicionada_necesidad_no_alta_no
  (declare (salience 3))
  (deducciones simples)
  (probcond necesidad_energetica alta gusta_pasta NO ?p)
  =>
  (assert (probcond necesidad_energetica no_alta gusta_pasta NO (- 1 ?p)))
)

; Calcula probabilidades conjuntas y genera sumandos para agregaciones posteriores.
(defrule probconj3
  (declare (salience 2))
  (deducciones simples)
  (probcond2 ?X SI ?c1 ?v1 ?c2 ?v2 ?pc)
  (prob ?c1 ?v1 ?p1)
  (prob ?c2 ?v2 ?p2)
  =>
  (bind ?p (* (* ?pc ?p1) ?p2))
  (assert (probconj3 ?X SI ?c1 ?v1 ?c2 ?v2 ?p))
  (assert (sumar probconj2 ?X SI ?c1 ?v1 ?p))
  (assert (sumar probconj2 ?X SI ?c2 ?v2 ?p))
  (assert (sumar prob ?X SI ?p))
)

; Acumula probabilidades conjuntas parciales para cada causa individual.
(defrule probconj2
  (declare (salience 3))
  (deducciones simples)
  ?f <- (probconj2 ?X SI ?c ?v ?p)
  ?g <- (sumar probconj2 ?X SI ?c ?v ?p1)
  =>
  (assert (probconj2 ?X SI ?c ?v (+ ?p ?p1)))
  (retract ?f ?g)
)

; Obtiene probabilidades condicionadas a una causa desde probabilidades conjuntas.
(defrule calcula_probabilidad_condicionada
  (declare (salience 1))
  (deducciones simples)
  (probconj2 ?X SI ?c ?v ?p)
  (prob ?c ?v ?pc)
  =>
  (assert (probcond ?X SI ?c ?v (/ ?p ?pc)))
)

; Acumula la probabilidad marginal de la hipotesis principal.
(defrule calcula_probabilidad
  (declare (salience 2))
  (deducciones simples)
  ?f <- (prob ?X SI ?p)
  ?g <- (sumar prob ?X SI ?pc)
  =>
  (assert (prob ?X SI (+ ?p ?pc)))
  (retract ?f ?g)
)

; Informa de las probabilidades condicionadas deducidas para cada causa.
(defrule mostrar_prob_condicionales_tris
  (deducciones simples)
  (probcond ?X SI ?i ?v ?p)
  =>
  (printout t "Probabilidad de " ?X " si " ?i "=" ?v " es " ?p crlf)
)

; Muestra la probabilidad a priori final de la hipotesis y su negacion.
(defrule Informa_probabilidad_a_priori
  (declare (salience -1))
  (deducciones simples)
  (prob ?X SI ?p)
  =>
  (printout t crlf crlf "--> Segun los datos estadisticos: " crlf)
  (printout t crlf "A PRIORI: la probabilidad de " ?X " es: " ?p crlf)
  (printout t "A PRIORI: la probabilidad de no " ?X " es: " (- 1 ?p) crlf crlf)
)

; Inicia la fase interactiva de actualizacion por causas observadas.
(defrule ir_a_red_causal_causas
  (declare (salience -2))
  ?f <- (deducciones simples)
  =>
  (printout t crlf crlf "INDAGANDO: Vamos a indagar en base a esos datos" crlf)
  (retract ?f)
  (assert (red causal causas))
)

;;;;;; MODULO RED CAUSAL CAUSAS

; Mantiene la probabilidad a priori cuando no se conoce ninguna causa.
(defrule inferencia0causas
  (red causal causas)
  (influye ?c1 ?X)
  (influye ?c2 ?X)
  (test (neq ?c1 ?c2))
  (valor ?c1 Desconocido)
  (valor ?c2 Desconocido)
  (prob ?X SI ?p)
  =>
  (assert (prob_posteriori_causas ?X ?p))
  (assert (prob_conjunta ?X ?p))
  (assert (prob_conjunta_negativo ?X (- 1 ?p)))
)

; Actualiza la probabilidad usando una unica causa conocida.
(defrule inferencia1causas
  (red causal causas)
  (influye ?c1 ?X)
  (influye ?c2 ?X)
  (valor ?c1 ?v1)
  (valor ?c2 Desconocido)
  (probcond ?X SI ?c1 ?v1 ?p+x/c)
  (prob ?c1 ?v1 ?p)
  =>
  (assert (prob_posteriori_causas ?X ?p+x/c))
  (assert (prob_conjunta ?X (* ?p ?p+x/c)))
  (assert (prob_conjunta_negativo ?X (* ?p (- 1 ?p+x/c))))
  (printout t "--> " ?c1 " influye en la probabilidad de " ?X crlf)
  (printout t "--> Como " ?c1 " toma el valor " ?v1 ":" crlf)
  (printout t crlf "CON ESOS FACTORES: La probabilidad de " ?X " ha cambiado a " ?p+x/c crlf)
  (printout t crlf)
)

; Actualiza la probabilidad usando dos causas conocidas simultaneamente.
(defrule inferencia2causas
  (red causal causas)
  (influye ?c1 ?X)
  (influye ?c2 ?X)
  (test (neq ?c1 ?c2))
  (valor ?c1 ?v1)
  (valor ?c2 ?v2)
  (probcond2 ?X SI ?c1 ?v1 ?c2 ?v2 ?p+x/c1c2)
  (prob ?c1 ?v1 ?p1)
  (prob ?c2 ?v2 ?p2)
  =>
  (assert (prob_posteriori_causas ?X ?p+x/c1c2))
  (assert (prob_conjunta ?X (* ?p2 (* ?p1 ?p+x/c1c2))))
  (assert (prob_conjunta_negativo ?X (* ?p2 (* ?p1 (- 1 ?p+x/c1c2)))))
  (printout t "---> " ?c1 " y " ?c2 " influyen en la probabilidad de " ?X crlf)
  (printout t "---> Como " ?c1 " toma el valor " ?v1 " y " ?c2 " toma el valor " ?v2 ":" crlf)
  (printout t crlf "CON ESOS FACTORES: La probabilidad de " ?X " ha cambiado a " ?p+x/c1c2 crlf)
  (printout t crlf)
)

; Pasa de la actualizacion por causas a la incorporacion de efectos observados.
(defrule ir_a_red_causal_efectos
  (declare (salience -1))
  ?f <- (red causal causas)
  =>
  (printout t crlf crlf "BUSCANDO INDICIOS" crlf)
  (retract ?f)
  (assert (red causal efectos))
)

;;;;; MODULO RED CAUSAL EFECTOS

; Incorpora un efecto observado como evidencia bayesiana sobre la hipotesis.
(defrule redcausal1efecto
  (red causal efectos)
  (efecto ?e ?X)
  (valor ?e ?v & ~Desconocido)
  (probcond ?e ?v ?X SI ?pe/+x)
  (probcond ?e ?v ?X NO ?pe/-x)
  =>
  (assert (multiplicar prob_conjunta ?pe/+x))
  (assert (multiplicar prob_conjunta_negativo ?pe/-x))
  (printout t "--> " ?e " es un efecto de " ?X ". Como " ?e " toma el valor " ?v ":" crlf)
  (printout t "--> vamos a utilizarlo para actualizar la probabilidad de " ?X crlf)
  (printout t crlf)
)

; Actualiza la probabilidad conjunta positiva al incorporar un efecto.
(defrule actualizar_prob_conjunta
  (red causal efectos)
  ?f <- (prob_conjunta ?X ?p+x)
  ?g <- (multiplicar prob_conjunta ?pe/+x)
  =>
  (bind ?p+x+e (* ?pe/+x ?p+x))
  (assert (prob_conjunta ?X ?p+x+e))
  (retract ?f ?g)
)

; Actualiza la probabilidad conjunta negativa al incorporar un efecto.
(defrule actualizar_prob_conjunta_negativa
  (red causal efectos)
  ?f <- (prob_conjunta_negativo ?X ?p)
  ?g <- (multiplicar prob_conjunta_negativo ?pe)
  =>
  (assert (prob_conjunta_negativo ?X (* ?p ?pe)))
  (retract ?f ?g)
)

; Calcula la probabilidad a posteriori final aplicando el teorema de Bayes.
(defrule prob_posteriori
  (declare (salience -1))
  (red causal efectos)
  (prob_conjunta ?X ?p+x)
  (prob_conjunta_negativo ?X ?p-x)
  =>
  (bind ?pc (+ ?p+x ?p-x))
  (bind ?p (/ ?p+x ?pc))
  (assert (prob_posteriori ?X ?p))
  (printout t "FINALMENTE: Por el teorema de Bayes la probabilidad de " ?X " ha cambiado a " ?p crlf)
  (printout t "FINALMENTE: La probabilidad de no " ?X " ha cambiado a " (- 1 ?p) crlf)
  (printout t crlf)
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;   PARA PROBARLO  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Solicita el valor observado para la edad.
(defrule preguntar_edad
  (red causal causas)
  =>
  (printout t "Escribe una opcion: La edad es (1=joven 2=mediana 3=mayor 4=Desconocido): ")
  (bind ?respuesta (read))
  (if (= ?respuesta 1) then (assert (valor edad joven))
    else (if (= ?respuesta 2) then (assert (valor edad mediana))
      else (if (= ?respuesta 3) then (assert (valor edad mayor))
        else (assert (valor edad Desconocido)))))
  (printout t crlf)
)

; Solicita si la persona comio pasta el dia anterior.
(defrule preguntar_comio_pasta_ayer
  (red causal causas)
  =>
  (printout t "Escribe una opcion: Comio pasta ayer (1=si 2=no 3=Desconocido): ")
  (bind ?respuesta (read))
  (if (= ?respuesta 1) then (assert (valor comio_pasta_ayer si))
    else (if (= ?respuesta 2) then (assert (valor comio_pasta_ayer no))
      else (assert (valor comio_pasta_ayer Desconocido))))
  (printout t crlf)
)

; Solicita si la persona muestra gusto por restaurantes italianos.
(defrule preguntar_restaurantes_italianos
  (red causal efectos)
  =>
  (printout t "Le gustan los restaurantes italianos (1=si 2=no 3=Desconocido): ")
  (bind ?respuesta (read))
  (if (= ?respuesta 1) then (assert (valor restaurantes_italianos si))
    else (if (= ?respuesta 2) then (assert (valor restaurantes_italianos no))
      else (assert (valor restaurantes_italianos Desconocido))))
  (printout t crlf)
)

; Solicita la frecuencia con la que la persona come pasta.
(defrule preguntar_frecuencia_pasta
  (red causal efectos)
  =>
  (printout t "Frecuencia con la que come pasta (1=esporadicamente 2=habitualmente 3=frecuentemente 4=Desconocido): ")
  (bind ?respuesta (read))
  (if (= ?respuesta 1) then (assert (valor frecuencia_pasta esporadicamente))
    else (if (= ?respuesta 2) then (assert (valor frecuencia_pasta habitualmente))
      else (if (= ?respuesta 3) then (assert (valor frecuencia_pasta frecuentemente))
        else (assert (valor frecuencia_pasta Desconocido)))))
  (printout t crlf)
)

; Solicita el nivel de necesidad energetica observado.
(defrule preguntar_necesidad_energetica
  (red causal efectos)
  =>
  (printout t "Necesidad energetica (1=alta 2=no_alta 3=Desconocido): ")
  (bind ?respuesta (read))
  (if (= ?respuesta 1) then (assert (valor necesidad_energetica alta))
    else (if (= ?respuesta 2) then (assert (valor necesidad_energetica no_alta))
      else (assert (valor necesidad_energetica Desconocido))))
  (printout t crlf)
)