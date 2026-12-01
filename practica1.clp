;;;;; SISTEMA BASADO EN EL CONOCIMIENTO PARA RECOMENDAR LA CANTIDAD A TOMAR DE UN ALIMENTO  ;;;;;
                  ;;;;; PARA MANTENER UNA DIETA CARDIOSALUDABLE ;;;;;;;;;
				
;;; Fuente de conocimiento: https://fundaciondelcorazon.com/nutricion/piramide-de-alimentacion.html				
				  
;;;ENTRADAS;;;
;;;; (alimento ?a) representará ?a es el alimento sobre el que se pide información
; por ejemplo cuando esté (alimento pan) representará que el usuario desea información sobre el pan

;;; HECHOS DE CONOCIMIENTO
;;;; (es_un_tipo_de ?x ?y) representará ?x es un tipo de ?y
; por ejemplo "los macarrones son un tipo de pasta" se representará (es_un_tipo_de macarrones pasta)
; se introducen de forma explícita algunos, otros se deducen

;;;; (nivel_piramide_alimentaria ?a ?n) representará ?a es un tipo de alimento del nivel ?n de la pirámide alimentaria
; todos se introducen de forma explícita

;;;; (propiedad ?p ?a ?v) representará el valor de la propiedad ?p para ?a es ?v 
; por ejemplo, "la pasta en un alimento rico en hidratos de carbono" se representará (propiedad rico_en_hidratos pasta si)
; se introducen algunos, otros se deducen

; ============================================================
; PIRÁMIDE ALIMENTARIA
; ------------------------------------------------------------
; En este bloque se definen hechos que representan la relación
; entre distintos tipos de alimentos y el nivel que ocupan en
; la pirámide alimentaria.
;
; Cada hecho tiene la forma:
; (nivel_piramide_alimentaria tipo nivel)
; ============================================================
(deffacts piramide_alimentaria
(nivel_piramide_alimentaria verdura 1)
(nivel_piramide_alimentaria hortalizas 1)
(nivel_piramide_alimentaria fruta 2)
(nivel_piramide_alimentaria cereales 3)
(nivel_piramide_alimentaria lacteos 4)
(nivel_piramide_alimentaria aceite_de_oliva 5)
(nivel_piramide_alimentaria frutos_secos 6)
(nivel_piramide_alimentaria especies 6)
(nivel_piramide_alimentaria hierbas_aromaticas 6)
(nivel_piramide_alimentaria legumbres 7)
(nivel_piramide_alimentaria carne_blanca 8)
(nivel_piramide_alimentaria pescado 8)
(nivel_piramide_alimentaria huevos 8)
(nivel_piramide_alimentaria carne_roja 9)
(nivel_piramide_alimentaria embutidos 9)
(nivel_piramide_alimentaria fiambres 9)
(nivel_piramide_alimentaria dulces 9)
)

; ============================================================
; JERARQUÍA DE ALIMENTOS (SUBTIPOS)
; ------------------------------------------------------------
; En este bloque se definen relaciones de tipo-subtipo entre
; alimentos mediante el predicado:
; (es_un_tipo_de subtipo tipo)
; ============================================================
(deffacts subtipos
(es_un_tipo_de carne_roja carne)
(es_un_tipo_de ternera carne_roja)
(es_un_tipo_de cerdo carne_roja)
(es_un_tipo_de cordero carne_roja)
(es_un_tipo_de carne_blanca carne)
(es_un_tipo_de pollo carne_blanca)
(es_un_tipo_de conejo carne_blanca)
(es_un_tipo_de leche lacteos)
(es_un_tipo_de queso lacteos)
(es_un_tipo_de yogur lacteos)
(es_un_tipo_de atun pescado)   
(es_un_tipo_de boquerones pescado)
(es_un_tipo_de sardinas pescado)
(es_un_tipo_de salchichon embutidos)
(es_un_tipo_de chorizo embutidos)
(es_un_tipo_de judias_blancas legumbres)
(es_un_tipo_de garbanzos legumbres)
(es_un_tipo_de guisantes legumbres)
(es_un_tipo_de nueces frutos_secos)
(es_un_tipo_de almendra frutos_secos)
(es_un_tipo_de perejil hierbas_aromaticas)
(es_un_tipo_de pimienta especies)
(es_un_tipo_de pimenton especies)
(es_un_tipo_de cereales_integrales cereales)
(es_un_tipo_de trigo cereales)
(es_un_tipo_de harina cereales)
(es_un_tipo_de maiz cereales)
(es_un_tipo_de sandia fruta)
(es_un_tipo_de pinia fruta)
(es_un_tipo_de platano fruta)
(es_un_tipo_de pera fruta)
(es_un_tipo_de manzana fruta)
(es_un_tipo_de naranja fruta)
(es_un_tipo_de lechuga verdura)
(es_un_tipo_de coliflor verdura)
(es_un_tipo_de brocoli verdura)
(es_un_tipo_de ajo verdura)
(es_un_tipo_de pimiento verdura)
(es_un_tipo_de zanahoria verdura)
(es_un_tipo_de cebolla verdura)
(es_un_tipo_de tomate verdura)
(es_un_tipo_de pimiento_verde hortalizas)
(es_un_tipo_de pimiento_rojo hortalizas)
(es_un_tipo_de tomate hortalizas)
(es_un_tipo_de cebolla hortalizas)
(es_un_tipo_de zanahoria hortalizas)
(es_un_tipo_de ajo hortalizas)
(es_un_tipo_de brocoli hortalizas)
(es_un_tipo_de coliflor hortalizas)
(es_un_tipo_de pimiento_rojo pimiento)
(es_un_tipo_de pimiento_verde pimiento)
(es_un_tipo_de pastel dulces)
(es_un_tipo_de caramelos dulces)
(es_un_tipo_de azucar dulces)
)

; ============================================================
; CANTIDAD RECOMENDADA DE CONSUMO
; ------------------------------------------------------------
; En este bloque se definen las recomendaciones de consumo
; asociadas a cada nivel de la pirámide alimentaria.
;
; Cada hecho tiene la forma:
; (cantidad_recomendada nivel X cantidad frecuencia)
; ============================================================
(deffacts cantidad_recomendada
(cantidad_recomendada nivel 1 "en raciones de 120-150 gramos" "3-4 veces al dia")
(cantidad_recomendada nivel 2 "en raciones de 150-200 gramos" "2-3 veces al dia")
(cantidad_recomendada nivel 3 "en raciones de 50 gramos" "3 veces al dia")
(cantidad_recomendada nivel 4 "en raciones de 120-150 gramos" "1-2 veces al dia")
(cantidad_recomendada nivel 5 "" "4 cucharadas al dia")
(cantidad_recomendada nivel 6 "en raciones de 25-30 gramos" "1 vez al dia")
(cantidad_recomendada nivel 7 "" "3 veces a la semana")
(cantidad_recomendada nivel 8 "" "3-5 dias a la semana")
(cantidad_recomendada nivel 9 "" "de forma esporadica")
)

; ============================================================
; COMPOSICIÓN DE ALIMENTOS (INGREDIENTES BASE)
; ------------------------------------------------------------
; En este bloque se definen relaciones que indican de qué está
; compuesto principalmente un alimento mediante el predicado:
; (compuesto_fundamentalmente_por alimento ingrediente_base)
;
; Esta información permite inferir la clasificación de alimentos
; que no aparecen directamente en la pirámide, a partir de sus
; ingredientes principales.
; ============================================================
(deffacts hecho_de
(compuesto_fundamentalmente_por pan harina)
(compuesto_fundamentalmente_por pasta harina)
(compuesto_fundamentalmente_por pizza harina)
)

; ============================================================
; TRANSITIVIDAD DE LA RELACIÓN "ES_UN_TIPO_DE"
; ------------------------------------------------------------
; Esta regla implementa la propiedad transitiva de la relación
; es_un_tipo_de, permitiendo inferir relaciones indirectas.
;
; Si un elemento es un tipo de otro, y este a su vez es un tipo
; de un tercero, entonces se deduce automáticamente que el
; primero también es un tipo del tercero.
; ============================================================
(defrule componiendo_es_un_tipo_de

   ; Condición 1: ?x es un tipo de ?y
   (es_un_tipo_de ?x ?y)

   ; Condición 2: ?y es un tipo de ?z
   (es_un_tipo_de ?y ?z)

   =>

   ; Acción: si ambas condiciones se cumplen,
   ; se deduce que ?x también es un tipo de ?z
   ; y se añade ese hecho a la memoria
   (assert (es_un_tipo_de ?x ?z))
)

; ============================================================
; CONVERSIÓN DE COMPOSICIÓN A RELACIÓN DE TIPO
; ------------------------------------------------------------
; Esta regla transforma la relación de composición
; (compuesto_fundamentalmente_por) en una relación jerárquica
; (es_un_tipo_de).
;
; Si un alimento está compuesto principalmente por otro,
; se considera como un tipo de ese ingrediente base.
; ============================================================
(defrule compuesto_fundamentalmente_por_entonces_es_un_tipo_de

   ; Condición: el alimento ?x está compuesto fundamentalmente por ?y
   (compuesto_fundamentalmente_por ?x ?y)

   =>

   ; Acción: se deduce que ?x es un tipo de ?y
   ; y se añade ese hecho a la base de conocimiento
   (assert (es_un_tipo_de ?x ?y))
)

; ============================================================
; IDENTIFICACIÓN DIRECTA DEL NIVEL EN LA PIRÁMIDE
; ------------------------------------------------------------
; Esta regla determina el nivel de un alimento cuando este
; aparece directamente definido en la pirámide alimentaria.
; ============================================================
(defrule indicar_nivel_grupo

   ; Condición 1: el usuario ha introducido un alimento ?a
   (alimento ?a)

   ; Condición 2: ese alimento aparece directamente en la pirámide alimentaria
   ; y pertenece al nivel ?n
   (nivel_piramide_alimentaria ?a ?n)

   =>

   ; Acción 1: mostrar por pantalla el nivel al que pertenece el alimento
   ; crlf provoca un salto de línea
   (printout t crlf
    "Pertenece al nivel " ?n 
    " de la cadena alimentaria, compuesto por: "
    crlf)

   ; Acción 2: guardar el nivel encontrado como un nuevo hecho
   ; para que otras reglas puedan usarlo después
   (assert (nivel ?n))
)

; ============================================================
; IDENTIFICACIÓN DEL NIVEL MEDIANTE JERARQUÍA
; ------------------------------------------------------------
; Esta regla determina el nivel de un alimento de forma
; indirecta utilizando la relación es_un_tipo_de.
;
; Si el alimento pertenece a una categoría que está definida
; en la pirámide alimentaria, se le asigna el mismo nivel.
; ============================================================
(defrule indicar_nivel_por_tipo

   ; Condición 1: el usuario ha preguntado por un alimento ?a
   (alimento ?a)

   ; Condición 2: ese alimento ?a es un tipo de otro alimento ?x
   ; (por ejemplo: pollo es un tipo de carne_blanca)
   (es_un_tipo_de ?a ?x)

   ; Condición 3: el alimento ?x pertenece al nivel ?n de la pirámide
   (nivel_piramide_alimentaria ?x ?n)

   =>

   ; Acción 1: mostrar por pantalla el nivel al que pertenece el alimento
   ; aunque se haya deducido a través de su tipo
   (printout t crlf
    "Pertenece al nivel " ?n
    " de la cadena alimentaria, compuesto por: "
    crlf)

   ; Acción 2: guardar el nivel encontrado como un nuevo hecho
   ; para que otras reglas puedan utilizarlo después
   (assert (nivel ?n))
)

; ============================================================
; INFORMACIÓN SOBRE LA COMPOSICIÓN DEL ALIMENTO
; ------------------------------------------------------------
; Esta regla informa al usuario sobre el ingrediente principal
; de un alimento cuando este está definido mediante la relación
; compuesto_fundamentalmente_por.
; ============================================================
(defrule indicar_compuesto_fundamentalmente_por

   ; Se establece una prioridad de 2 para que esta regla
   ; se ejecute antes que otras con prioridad menor
   (declare (salience 2))

   ; Condición 1: el usuario ha introducido un alimento ?a
   (alimento ?a)

   ; Condición 2: ese alimento está compuesto fundamentalmente por ?b
   (compuesto_fundamentalmente_por ?a ?b)

   =>

   ; Acción: mostrar por pantalla el ingrediente principal del alimento
   ; y explicar que se clasificará según ese ingrediente
   (printout t crlf
      "Esta compuesto fundamentalmente por " ?b
      ", asi que lo clasificaremos como este alimento"
      crlf)
)

; ============================================================
; RECOMENDACIÓN DE CONSUMO DE CEREALES INTEGRALES
; ------------------------------------------------------------
; Estas reglas proporcionan una recomendación nutricional
; indicando que los cereales deben consumirse preferiblemente
; integrales.
;
; Se contemplan dos casos:
; - Cuando el alimento pertenece al grupo de los cereales
; - Cuando el usuario consulta directamente por "cereales"
; ============================================================
(defrule recomendar_cereales_siempre_integrales

   ; Condición 1: el usuario ha introducido un alimento ?a
   (alimento ?a)

   ; Condición 2: ese alimento ?a es un tipo de cereales
   (es_un_tipo_de ?a cereales)

   =>

   ; Acción: mostrar una recomendación nutricional
   (printout t "Se recomienda que los cereales se tomen siempre integrales" crlf)
)

(defrule recomendar_cereales_siempre_integrales2

   ; Condición: el alimento introducido por el usuario es exactamente "cereales"
   (alimento cereales)

   =>

   ; Acción: mostrar la recomendación nutricional
   (printout t "Se recomienda que los cereales se tomen siempre integrales" crlf)
)

; ============================================================
; RECOMENDACIÓN DE CONSUMO DE LÁCTEOS
; ------------------------------------------------------------
; Estas reglas proporcionan una recomendación nutricional
; indicando que los lácteos deben consumirse preferiblemente
; desnatados o semidesnatados.
;
; Se contemplan dos casos:
; - Cuando el alimento pertenece al grupo de los lácteos
; - Cuando el usuario consulta directamente por "lacteos"
; ============================================================
(defrule recomendar_lacteos_desnatados_o_semidenatados

   ; Condición 1: el usuario ha introducido un alimento ?a
   (alimento ?a)

   ; Condición 2: ese alimento ?a es un tipo de lácteo
   (es_un_tipo_de ?a lacteos)

   =>

   ; Acción: mostrar una recomendación nutricional
   (printout t crlf crlf "Se recomienda que los lacteos se tomen desnatados o semidesnatados")
)

(defrule recomendar_lacteos_desnatados_o_semidenatados2

   ; Condición: el alimento introducido por el usuario es exactamente "lacteos"
   (alimento lacteos)

   =>

   ; Acción: mostrar una recomendación nutricional
   (printout t crlf crlf 
      "Se recomienda que los lacteos se tomen desnatados o semidesnatados")
)

; ============================================================
; DESCRIPCIÓN DE LOS ALIMENTOS DE UN NIVEL
; ------------------------------------------------------------
; Esta regla muestra todos los alimentos que pertenecen a un
; nivel concreto de la pirámide alimentaria.
; ============================================================
(defrule describir_nivel

   ; Condición 1: existe un hecho que indica el nivel consultado
   ; (este hecho se crea en reglas anteriores con (assert (nivel ?n)))
   (nivel ?n)

   ; Condición 2: buscar todos los alimentos ?a que pertenezcan
   ; a ese mismo nivel ?n en la pirámide alimentaria
   (nivel_piramide_alimentaria ?a ?n)

   =>

   (printout t "- " ?a crlf)
)

; ============================================================
; RECOMENDACIÓN DE CONSUMO SEGÚN EL NIVEL
; ------------------------------------------------------------
; Esta regla muestra la cantidad y frecuencia de consumo
; recomendada para los alimentos en función del nivel de la
; pirámide alimentaria previamente determinado.
; ============================================================
(defrule indicar_cantidad_recomendada

   ; Se asigna una prioridad baja (-1) para que esta regla
   ; se ejecute después de otras reglas que determinan el nivel
   (declare (salience -1))

   ; Condición 1: existe un hecho que indica el nivel ?n
   ; (este hecho se crea antes con (assert (nivel ?n)))
   (nivel ?n)

   ; Condición 2: buscar en la base de conocimiento la recomendación
   ; de consumo asociada a ese nivel de la pirámide
   (cantidad_recomendada nivel ?n ?t1 ?t2)

   =>

   ; Acción: mostrar por pantalla la recomendación de consumo
   ; ?t1 suele indicar el tamaño de la ración
   ; ?t2 indica la frecuencia de consumo
   (printout t crlf
      "Para el conjunto de los alimentos de este nivel se recomienda consumirlos "
      ?t1 " " ?t2
      crlf)
)

; ============================================================
; SELECCIÓN DE ALIMENTO
; ------------------------------------------------------------
; Esta regla solicita al usuario que introduzca un alimento
; sobre el que desea obtener información.
; ============================================================
(defrule preguntar_alimento

   ; Se asigna una prioridad muy baja (-10) para que esta regla
   ; se ejecute después de todas las demás reglas que muestran
   ; información o listan alimentos disponibles
   (declare (salience -10))

   =>

   ; Acción 1: mostrar un mensaje en pantalla pidiendo al usuario
   ; que indique el alimento sobre el que quiere información
   (printout t crlf 
      "Indica el alimento del que deseas saber la cantidad recomendada: " )

   ; Acción 2: leer lo que escribe el usuario con (read)
   ; y crear un hecho (alimento X) con ese valor
   ; para que otras reglas del sistema puedan usarlo
   (assert (alimento (read)))
)

; ============================================================
; PROPIEDADES NUTRICIONALES DE LOS ALIMENTOS
; ------------------------------------------------------------
; En este bloque se definen distintas propiedades asociadas a
; los alimentos mediante el predicado:
; (propiedad tipo_propiedad alimento)
; ============================================================
(deffacts rico_en_proteinas
(propiedad rico_en_proteinas carne)
(propiedad rico_en_proteinas pescado)
(propiedad rico_en_proteinas huevos)
(propiedad rico_en_proteinas lacteos)
)

(deffacts rico_en_hidratos_de_carbono
(propiedad rico_en_hidratos cereales)
(propiedad rico_en_hidratos frutos_secos)
(propiedad rico_en_hidratos legumbres)
)

(deffacts rico_en_fibras
(propiedad rico_en_fibras fruta)
(propiedad rico_en_fibras verdura)
(propiedad rico_en_fibras hortalizas)
)

(deffacts rico_en_grasas
(propiedad rico_en_grasas carne_roja)
(propiedad rico_en_grasas embutidos)
(propiedad rico_en_grasas aceite_de_oliva)
(propiedad rico_en_grasas queso)  
)

(deffacts rico_en_azucares
(propiedad rico_en_azucares dulces)
(propiedad rico_en_azucares fruta)
)

(deffacts alimento_saludable
(propiedad alimento_saludable verdura)
(propiedad alimento_saludable hortalizas)
(propiedad alimento_saludable fruta)
(propiedad alimento_saludable aceite_de_oliva)
(propiedad alimento_saludable frutos_secos)
(propiedad alimento_saludable legumbres)
(propiedad alimento_saludable carne_blanca)
(propiedad alimento_saludable pescado)
(propiedad alimento_saludable huevos)
)

; ============================================================
; HERENCIA DE PROPIEDADES EN LA JERARQUÍA
; ------------------------------------------------------------
; Esta regla permite que las propiedades definidas para un
; tipo de alimento se propaguen a sus subtipos.
; ============================================================
(defrule herencia_propiedades

   ; Condición 1: el alimento ?a tiene la propiedad ?p
   ; (por ejemplo: carne es rica en proteínas)
   (propiedad ?p ?a)

   ; Condición 2: existe un alimento ?x que es un tipo de ?a
   ; (por ejemplo: ternera es un tipo de carne)
   (es_un_tipo_de ?x ?a)

   =>

   ; Acción: deducir que el alimento ?x también tiene esa propiedad
   ; (por ejemplo: ternera también es rica en proteínas)
   (assert (propiedad ?p ?x))
)

; ============================================================
; INDICACIÓN DE PROPIEDADES MEDIANTE JERARQUÍA
; ------------------------------------------------------------
; Esta regla muestra las propiedades de un alimento basándose
; en la relación es_un_tipo_de.
;
; Si el alimento pertenece a un tipo que tiene una propiedad,
; se informa al usuario de dicha propiedad explicando su origen.
; ============================================================
(defrule indicar_propiedad_por_tipo

   ; Se asigna prioridad 1 para que esta regla se ejecute
   ; antes que otras reglas con menor prioridad
   (declare (salience 1))

   ; Condición 1: el usuario ha introducido un alimento ?a
   (alimento ?a)

   ; Condición 2: ese alimento ?a es un tipo de ?x
   (es_un_tipo_de ?a ?x)

   ; Condición 3: el tipo ?x pertenece a algún nivel de la pirámide
   ; (el número del nivel no importa aquí, por eso se usa ?)
   (nivel_piramide_alimentaria ?x ?)

   ; Condición 4: ese tipo ?x tiene una propiedad ?p
   ; (por ejemplo: carne es rica en proteínas)
   (propiedad ?p ?x)

   =>

   ; Acción: mostrar por pantalla la propiedad del alimento
   ; explicando que la tiene porque pertenece a ese tipo
   (printout t crlf
    "Este es un alimento " ?p
    " porque es un tipo de " ?x
    crlf)
)

;;;;;; EJERCICIO PARTE 1:  AÑADIR REGLAS PARA LISTAR LOS ALIMENTOS DE LOS QUE SE DISPONE DE INFORMACION ANTES DE PREGUNTAR
;;; Indicaciones: 1) deduce hechos (es_alimento ?x) representando que algo es un alimento a partir de la relacion "es_un_tipo_de" 
;;;               ¡Ojo serían alimentos, no tipos de alimentos!
;;;               2) Imprime por pantalla los es_alimento

; ============================================================
; IDENTIFICACIÓN DE ALIMENTOS CONCRETOS POR SUBTIPO
; ------------------------------------------------------------
; Si un elemento es subtipo de otro y no tiene subtipos propios,
; se considera un alimento final.
; ============================================================
(defrule deducir_es_alimento_por_subtipo

   ; Condición 1: ?x es un tipo de ?y
   (es_un_tipo_de ?x ?y)

   ; Condición 2: no existe ningún ?z que sea un tipo de ?x
   ; Es decir, ?x no tiene subtipos debajo
   ; Por tanto, ?x se considera un alimento concreto y no una categoría
   (not (es_un_tipo_de ?z ?x))

   ; Condición 3: evitar volver a añadir el hecho si ya existe
   (not (es_alimento ?x))

   =>

   ; Acción: deducir que ?x es un alimento
   (assert (es_alimento ?x))
)

; ============================================================
; IDENTIFICACIÓN DE ALIMENTOS CONCRETOS POR NIVEL
; ------------------------------------------------------------
; Si un elemento pertenece a un nivel y no tiene subtipos,
; se considera un alimento final.
; ============================================================
(defrule deducir_es_alimento_por_nivel

   ; Condición 1: ?x pertenece a algún nivel de la pirámide
   ; Ejemplo: (nivel_piramide_alimentaria huevos 8)
   (nivel_piramide_alimentaria ?x ?n)

   ; Condición 2: no existe ningún elemento que sea tipo de ?x
   ; Es decir, ?x no tiene subtipos debajo en la jerarquía
   ; Por tanto se considera alimento concreto
   (not (es_un_tipo_de ?z ?x))

   ; Condición 3: evitar crear el mismo hecho varias veces
   (not (es_alimento ?x))

   =>

   ; Acción: deducir que ?x es un alimento
   (assert (es_alimento ?x))
)

; ============================================================
; CABECERA DEL LISTADO DE ALIMENTOS
; ============================================================
(defrule mostrar_cabecera_alimentos

   ; Se asigna una prioridad alta (salience 20) para que esta regla
   ; se ejecute antes que otras reglas que imprimen los alimentos
   (declare (salience 20))

   =>

   (printout t crlf "Alimentos disponibles en el sistema:" crlf)
)

; ============================================================
; LISTADO DE ALIMENTOS SIN DUPLICADOS
; ------------------------------------------------------------
; Esta regla muestra los alimentos disponibles en el sistema
; evitando que se repitan.
; ============================================================
(defrule mostrar_es_alimento

   ; Se asigna prioridad 10 para que se ejecute después de la cabecera
   ; pero antes que otras reglas con menor prioridad
   (declare (salience 10))

   ; Condición: existe un hecho que indica que ?x es un alimento
   (es_alimento ?x)

   ; Condición: evitar duplicados comprobando que no se haya mostrado antes
   (not (ya_mostrado ?x))

   =>

   (printout t "- " ?x crlf)

   (assert (ya_mostrado ?x))
)

;;;;;; EJERCICIO PARTE 2:  AÑADIR REGLAS PARA INDICAR AL FINAL OTROS ALIMENTOS CON LAS MISMAS PROPIEDADES
;;; Indicaciones: 1) deduce (alimento_parecido ?x) para los alimentos que tengan alguna propiedad común con el alimento sobre el que se pregunta
;;;               2) retracta los alimento_parecido que tengan una propiedad distinta con el preguntado
;;;               3) Imprime por pantalla los alimento_parecido que queden 

; ============================================================
; IDENTIFICACIÓN DE ALIMENTOS PARECIDOS POR PROPIEDADES
; ------------------------------------------------------------
; Esta regla deduce qué alimentos son similares al consultado
; a partir de las propiedades que comparten.
;
; Si dos alimentos poseen al menos una propiedad en común,
; se consideran inicialmente como alimentos parecidos.
; ============================================================
(defrule deducir_alimento_parecido

   ; Se ejecuta al final, cuando ya se han deducido propiedades
   (declare (salience -20))

   ; Condición 1: el usuario ha preguntado por un alimento ?a
   (alimento ?a)

   ; Condición 2: el alimento consultado ?a tiene una propiedad ?p
   (propiedad ?p ?a)

   ; Condición 3: existe otro alimento ?x que también tiene esa propiedad ?p
   (propiedad ?p ?x)

   ; Condición 4: ?x debe ser un alimento concreto
   (es_alimento ?x)

   ; Condición 5: ?x debe ser distinto del alimento consultado ?a
   (test (neq ?x ?a))

   =>

   ; Acción: deducir que ?x es un alimento parecido
   (assert (alimento_parecido ?x))
)

; ============================================================
; FILTRADO DE ALIMENTOS PARECIDOS POR PROPIEDADES
; ------------------------------------------------------------
; Esta regla elimina los alimentos candidatos que no cumplen
; completamente las propiedades del alimento consultado.
;
; Si un alimento tiene alguna propiedad que el consultado no
; posee, deja de considerarse como alimento parecido.
; ============================================================
(defrule eliminar_alimento_parecido_por_propiedad_distinta

   ; prioridad muy baja para ejecutarse después de generar candidatos
   (declare (salience -30))

   ; el alimento consultado por el usuario
   (alimento ?a)

   ; alimento candidato parecido
   ; ?f guarda la referencia al hecho para poder eliminarlo
   ?f <- (alimento_parecido ?x)

   ; propiedad que tiene el alimento candidato
   (propiedad ?p ?x)

   ; comprobar que el alimento consultado NO tiene esa propiedad
   (not (propiedad ?p ?a))

   =>

   ; eliminar el candidato de la lista de alimentos parecidos
   (retract ?f)
)

; ============================================================
; CABECERA DE ALIMENTOS PARECIDOS
; ============================================================
(defrule cabecera_alimentos_parecidos

   ; prioridad muy baja para ejecutarse al final
   (declare (salience -35))

   ; condición: existe al menos un alimento parecido
   (alimento_parecido ?x)

   ; condición: la cabecera todavía no se ha mostrado
   (not (mostrada_cabecera_parecidos))

   =>

   (printout t crlf crlf "Otros alimentos con propiedades similares:" crlf)

   ; acción: marcar que la cabecera ya se ha mostrado
   ; para evitar que se imprima varias veces
   (assert (mostrada_cabecera_parecidos))
)

; ============================================================
; LISTADO DE ALIMENTOS PARECIDOS
; ============================================================
(defrule mostrar_alimento_parecido

   ; prioridad muy baja para ejecutarse al final
   (declare (salience -40))

   ; condición: existe un hecho que indica que ?x es un alimento parecido
   (alimento_parecido ?x)

   =>

   (printout t "- " ?x crlf)
)