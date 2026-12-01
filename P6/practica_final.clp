;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; SISTEMA EXPERTO DE RECOMENDACION DE RECETAS
;;; 
;;; Este sistema ayuda a seleccionar una receta adecuada a partir
;;; de las preferencias del usuario y de las recetas disponibles
;;; en la base de conocimiento.
;;;
;;; El flujo de recomendacion intenta ser lo mas eficiente posible:
;;; solo pregunta por aquellos criterios que realmente ayudan a
;;; diferenciar entre varias recetas candidatas.
;;;
;;; Ademas, el sistema oculta opciones imposibles, evita preguntas
;;; innecesarias y resuelve automaticamente los casos que
;;; se puedan ir dando.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Solo se pregunta por ingredientes si hay mas de una candidata disponible

; Solo se pregunta por tiempo si hay variedad de tiempos entre las candidatas
; Si todas las candidatas tienen el mismo tiempo, esa pregunta no aporta informacion

; Solo se pregunta por dificultad si hay variedad de dificultades entre las candidatas
; Si todas comparten la misma dificultad, no tiene sentido preguntar por ella

; Solo se muestran categorias u opciones que tengan al menos una candidata disponible

; Si por ejemplo no hay postres veganos, no se muestra la opcion de postre

; Si despues de aplicar los filtros no queda ninguna candidata, se informa al usuario

; Si solo queda una candidata, no se hacen mas preguntas y se devuelve directamente

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; PLANTILLAS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Representa una receta de la base de conocimiento
;;; Incluye sus datos generales y la informacion nutricional tal como viene en la fuente
(deftemplate receta
    (slot nombre (type STRING))
    (slot tipo-plato (type SYMBOL))
    (slot dificultad (type SYMBOL))
    (slot comensales (type INTEGER))
    (slot tiempo-cocinado (type INTEGER))
    (multislot info-nutricional)
    (slot enlace-web (type STRING))
) 

;;; Representa un ingrediente individual asociado a una receta
;;; Permite saber que lleva cada receta y en que cantidad
(deftemplate ingrediente
    (slot nombre-receta (type STRING))
    (slot nombre-ingrediente (type STRING))
    (slot cantidad (type FLOAT))
    (slot unidad (type SYMBOL))
) 

;;; Version simplificada de los ingredientes de una receta
;;; Se usa para comprobar rapidamente si una receta contiene cierto alimento
(deftemplate ingrediente_receta
    (slot receta (type STRING))
    (slot texto)
)

;;; Dato numerico o descriptivo deducido de una receta
;;; Ejemplos: calorias, proteinas, grasas, carbohidratos, fibra
(deftemplate dato_receta
    (slot receta)
    (slot clave)
    (slot valor)
)

;;; Propiedad de alto nivel deducida para una receta
;;; Ejemplos: rapida, facil, ligera, vegetariana, vegana
(deftemplate propiedad_receta
    (slot receta)
    (slot clave)
)

;;; Representa una receta que sigue siendo candidata
;;; Se usa como conjunto de recetas compatibles en cada momento
(deftemplate receta_interes
    (slot nombre)
)

;;; Guarda respuestas dadas por el usuario durante la ejecucion
;;; Permite reutilizar esa informacion en fases posteriores
(deftemplate respuesta_usuario
    (slot clave)
    (slot valor)
)

;;; Representa un tipo de receta compatible con las restricciones actuales
;;; Ejemplos: entrante, principal, postre
(deftemplate tipo_candidato
    (slot tipo)
)

;;; Receta propuesta actualmente al usuario
(deftemplate propuesta
    (slot nombre)
)

;;; Receta ya rechazada por el usuario
;;; Se usa para no volver a ofrecerla de nuevo
(deftemplate rechazada
    (slot nombre)
)

;;; Evidencia a favor o en contra de recomendar una receta.
;;; Se usa en la fase final de seleccion con factores de certeza.
(deftemplate factor_certeza_receta
    (slot receta)
    (slot signo)
    (slot valor)
    (slot explicacion)
)

;;; Certeza final agregada de una receta candidata.
(deftemplate certeza_receta
    (slot receta)
    (slot valor)
)

;;; Guarda un resumen de cuantas recetas se descartan por cada motivo.
(deftemplate descarte_resumen
    (slot motivo)
    (slot cantidad)
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; FUNCIONES AUXILIARES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Pregunta al usuario por una opcion entre un conjunto cerrado de valores permitidos
;;; Repite la pregunta hasta que la respuesta sea valida
(deffunction pregunta-opcion (?texto $?valores-permitidos)
    (printout t ?texto " (" (implode$ ?valores-permitidos) "): ")
    (bind ?respuesta (lowcase (read)))
    (while (not (member$ ?respuesta ?valores-permitidos)) do
        (printout t "Respuesta no valida. " ?texto " (" (implode$ ?valores-permitidos) "): ")
        (bind ?respuesta (lowcase (read))))
    (return ?respuesta)
)

;;; Se usa cuando las opciones dependen de las recetas candidatas actuales
;;; Muestra al usuario las recetas disponibles entre las de una lista dada  
(deffunction pregunta-opcion-lista (?texto $?valores-permitidos)
    (printout t ?texto " (" (implode$ ?valores-permitidos) "): ")
    (bind ?respuesta (lowcase (read)))
    (while (not (member$ ?respuesta ?valores-permitidos)) do
        (printout t "Respuesta no valida. " ?texto " (" (implode$ ?valores-permitidos) "): ")
        (bind ?respuesta (lowcase (read))))
    (return ?respuesta)
)

;;; Pide un numero entero no negativo
;;; Se usa para preguntar comensales permitiendo 0 como "me da igual"
(deffunction pregunta-numero-o-cero (?texto)
    (printout t ?texto)
    (bind ?respuesta (read))
    (while (or (not (integerp ?respuesta)) (< ?respuesta 0)) do
        (printout t "Introduce un numero entero mayor o igual que 0: ")
        (bind ?respuesta (read)))
    (return ?respuesta)
)

;;; Cuenta cuantas recetas hay cargadas actualmente en la base
(deffunction numero-recetas-disponibles ()
    (return (length$ (find-all-facts ((?r receta)) TRUE)))
)

;;; Lista todas las recetas
(deffunction listar-todas-las-recetas ()
    (bind ?recetas (find-all-facts ((?r receta)) TRUE))
    (if (= (length$ ?recetas) 0)
        then
            (printout t crlf "No hay recetas cargadas." crlf)
        else
            (progn$
                (?r ?recetas)
                (printout t "- " (fact-slot-value ?r nombre) crlf)))
)

;;; Extrae el numero inmediatamente anterior a una subcadena concreta
;;; Ejemplo: de "320 kcal" extrae 320
(deffunction obtener-numero-previo (?str ?sub)
    (bind ?pos (str-index ?sub ?str))
    (if (eq ?pos FALSE) then (return 0))
    (bind ?pos-actual (- ?pos 1))
    (bind ?resultado "")
    (while (> ?pos-actual 0)
        (bind ?char (sub-string ?pos-actual ?pos-actual ?str))
        (if (or (and (>= (str-compare ?char "0") 0)
                         (<= (str-compare ?char "9") 0))
                  (eq ?char "."))
            then
                (bind ?resultado (format nil "%s%s" ?char ?resultado))
                (bind ?pos-actual (- ?pos-actual 1))
            else
                (if (eq ?char " ")
                    then
                        (bind ?pos-actual (- ?pos-actual 1))
                    else
                        (break))))
    (if (neq ?resultado "") then (return (string-to-field ?resultado)) else (return 0))
)

;;; Devuelve la ultima respuesta dada por el usuario para una clave concreta
;;; Si no existe, devuelve un valor por defecto
;;; Ejemplo:
;;; Si existen los hechos:
;;;   (respuesta_usuario (clave tipo_plato) (valor postre))
;;;   (respuesta_usuario (clave tipo_plato) (valor entrante))
;;;
;;; Entonces:
;;;   (respuesta-valor tipo_plato ninguno)
;;; devolverá: entrante (porque es la última respuesta registrada).
;;;
;;; Si no existe ninguna respuesta para la clave, por ejemplo:
;;;   (respuesta-valor dificultad facil)
;;; devolverá: facil.
(deffunction respuesta-valor (?clave ?por-defecto)
    (bind ?hechos (find-all-facts ((?r respuesta_usuario)) (eq ?r:clave ?clave)))
    (if (> (length$ ?hechos) 0)
        then
            (return (fact-slot-value (nth$ (length$ ?hechos) ?hechos) valor))
        else
            (return ?por-defecto))
)

;;; Devuelve UN hecho de tipo receta (el primero que encuentre)
;;; Si no existe, devuelve FALSE
(deffunction receta-fact (?nombre)
    (bind ?hechos (find-all-facts ((?r receta)) (eq ?r:nombre ?nombre)))
    (if (> (length$ ?hechos) 0) then (return (nth$ 1 ?hechos)) else (return FALSE))
)

;;; Devuelve el enlace web de una receta
;;; Si la receta no existe, devuelve cadena vacia
(deffunction enlace-receta (?nombre)
    (bind ?r (receta-fact ?nombre))
    (if (eq ?r FALSE)
        then (return "")
        else (return (fact-slot-value ?r enlace-web)))
)

;;; Devuelve el valor de un dato asociado a una receta
;;; Si no existe, devuelve un valor por defecto
;;; Ejemplo:
;;; Para una tortilla de x calorías, me devolverá ese número si pregunto por las calorías.
(deffunction dato-valor (?nombre ?clave ?por-defecto)
    (bind ?hechos
        (find-all-facts
            ((?d dato_receta))
            (and (eq ?d:receta ?nombre)
                  (eq ?d:clave ?clave))))
    (if (> (length$ ?hechos) 0)
        then
            (return (fact-slot-value (nth$ 1 ?hechos) valor))
        else
            (return ?por-defecto))
)

;;; Comprueba si una receta tiene una propiedad especifica
(deffunction tiene-propiedad (?nombre ?clave)
    (bind ?hechos
        (find-all-facts
            ((?p propiedad_receta))
            (and (eq ?p:receta ?nombre)
                  (eq ?p:clave ?clave))))
    (return (> (length$ ?hechos) 0))
)

;;; Normaliza los diferentes formatos de tipo de plato
;;; Ejemplo: "plato principal", "plato-principal" y "principal" se consideran el mismo tipo de plato
(deffunction normalizar-tipo-plato (?t)
    (if (or (eq ?t principal) (eq ?t plato_principal) (eq ?t plato-principal))
        then (return principal))
    (if (or (eq ?t desayuno_merienda) (eq ?t desayuno-merienda))
        then (return desayuno-merienda))
    (if (or (eq ?t acompanamiento) (eq ?t acompaniamiento) (eq ?t acompañamiento))
        then (return acompanamiento))
    (return ?t)
)

;;; Comprueba si una receta contiene un ingrediente especifico
(deffunction receta-contiene-ingrediente (?nombre ?buscado)
    (if (eq ?buscado ninguno) then (return FALSE))
    (bind ?hechos
        (find-all-facts
            ((?i ingrediente_receta))
            (and (eq ?i:receta ?nombre)
                  (neq
                      (str-index
                          (sym-cat (lowcase ?buscado))
                          (sym-cat (lowcase ?i:texto)))
                      FALSE))))
    (return (> (length$ ?hechos) 0))
)

;;; Cuenta el numero de recetas candidatas disponibles
(deffunction numero-candidatas ()
    (return (length$ (find-all-facts ((?c receta_interes)) TRUE)))
)

;;; Resume cuantas recetas siguen siendo posibles tras una fase de filtrado.
(deffunction informar-numero-candidatas (?texto)
    (printout t ?texto " " (numero-candidatas) " receta(s) compatible(s)." crlf)
)

;;; Incrementa el contador de descartes para un motivo concreto.
(deffunction registrar-descarte (?motivo)
    (bind ?hechos (find-all-facts ((?d descarte_resumen)) (eq ?d:motivo ?motivo)))
    (if (> (length$ ?hechos) 0)
        then
            (bind ?f (nth$ 1 ?hechos))
            (modify ?f (cantidad (+ (fact-slot-value ?f cantidad) 1)))
        else
            (assert (descarte_resumen (motivo ?motivo) (cantidad 1))))
)

;;; Imprime un resumen compacto de descartes registrados.
(deffunction informar-descartes-resumidos ()
    (bind ?hechos (find-all-facts ((?d descarte_resumen)) TRUE))
    (if (> (length$ ?hechos) 0)
        then
            (progn$
                (?d ?hechos)
                (printout t "- He descartado " (fact-slot-value ?d cantidad) " receta(s) por " (fact-slot-value ?d motivo) "." crlf)))
)

;;; Elimina los contadores de descarte para reutilizarlos en fases posteriores.
(deffunction limpiar-descartes-resumidos ()
    (do-for-all-facts ((?d descarte_resumen)) TRUE
        (retract ?d))
)

;;; Cuenta el numero de tipos de plato candidatos
;;; 2 recetas pueden ser candidatas pero del mismo tipo de plato, 
;;; y entonces solo habría 1 tipo de plato candidato
(deffunction numero-tipos-candidatos ()
    (return (length$ (find-all-facts ((?t tipo_candidato)) TRUE)))
)

;;; Lista los tipos de plato candidatos disponibles
(deffunction tipos-candidatos-lista ()
    (bind ?tipos (create$))
    (bind ?hechos (find-all-facts ((?t tipo_candidato)) TRUE))
    (progn$
        (?t ?hechos)
        (bind ?tipo (fact-slot-value ?t tipo))
        (if (not (member$ ?tipo ?tipos))
            then
                (bind ?tipos (create$ ?tipos ?tipo))))
    (return ?tipos)
)

;;; Devuelve el valor del dato "calorias" asociado a una receta.
;;; Si no existe dicho dato, devuelve 0 como valor por defecto.
(deffunction calorias-validas-receta (?nombre)
   (bind ?kcal (dato-valor ?nombre calorias 0))
   (return ?kcal)
)

;;; Calcula las calorías por persona de una receta.
;;; Divide las calorías totales entre el número de comensales.
(deffunction calorias-por-persona (?nombre)

   (bind ?kcal (calorias-validas-receta ?nombre))
   (bind ?c (dato-valor ?nombre comensales 0))

   (if (or (<= ?kcal 0) (<= ?c 0))
      then (return 9999)
      else (return (/ ?kcal ?c))
   )
)

;;; Comprueba si una dificultad es baja o fácil.
;;; Devuelve TRUE si la dificultad es "facil", "baja", "muy-baja" o "muy_baja".
;;; En caso contrario devuelve FALSE.
(deffunction es-dificultad-baja-o-mejor (?d)
    (return
        (or
            (eq ?d facil)
            (eq ?d baja)
            (eq ?d muy-baja)
            (eq ?d muy_baja)))
)

;;; Encadena la certeza del antecedente con la certeza de una regla.
(deffunction encadenado (?fc-antecedente ?fc-regla)
    (if (> ?fc-antecedente 0)
        then (return (* ?fc-antecedente ?fc-regla))
        else (return 0))
)

;;; Combina dos factores de certeza usando la formula clasica.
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
    ?rv
)

;;; Devuelve la certeza final calculada para una receta.
(deffunction certeza-valor (?nombre)
    (bind ?hechos
        (find-all-facts
            ((?c certeza_receta))
            (eq ?c:receta ?nombre)))
    (if (> (length$ ?hechos) 0)
        then
            (return (fact-slot-value (nth$ 1 ?hechos) valor))
        else
            (return 0))
)

;;; Comprueba si ya se ha calculado una certeza para cada receta candidata.
(deffunction todas-las-candidatas-tienen-certeza ()
    (return
        (= (length$ (find-all-facts ((?c receta_interes)) TRUE))
           (length$ (find-all-facts ((?x certeza_receta)) TRUE))))
)

;;; Comprueba si existe un tipo de plato candidato
(deffunction existe-tipo-candidato (?t)
    (bind ?hechos
        (find-all-facts
            ((?x tipo_candidato))
            (eq ?x:tipo (normalizar-tipo-plato ?t))))
    (return (> (length$ ?hechos) 0))
)

;;; Comprueba si existe una receta candidata con un ingrediente especifico
(deffunction existe-candidata-con-ingrediente (?ingrediente)
    (if (eq ?ingrediente ninguno) then (return FALSE))
    (bind ?hay
        (find-all-facts
            ((?c receta_interes))
            (receta-contiene-ingrediente (fact-slot-value ?c nombre) ?ingrediente)))
    (return (> (length$ ?hay) 0))
)

;;; Comprueba si entre las recetas candidatas hay variedad en el tiempo de cocinado.
;;; Devuelve TRUE si existe al menos una receta rápida y al menos una no rápida.
;;; En caso contrario devuelve FALSE.
;;;
;;; Sirve para decidir si tiene sentido preguntar al usuario por el tiempo de cocinado.
(deffunction hay-variedad-tiempo ()
    (bind ?rapidas 0)
    (bind ?no-rapidas 0)
    (bind ?candidatas (find-all-facts ((?c receta_interes)) TRUE))
    (progn$
        (?c ?candidatas)
        (if (tiene-propiedad (fact-slot-value ?c nombre) rapida)
            then
                (bind ?rapidas (+ ?rapidas 1))
            else
                (bind ?no-rapidas (+ ?no-rapidas 1))))
    (return (and (> ?rapidas 0) (> ?no-rapidas 0)))
)

;;; Comprueba si entre las recetas candidatas hay variedad en la dificultad.
;;; Devuelve TRUE si existe al menos una receta fácil y al menos una no fácil.
;;; En caso contrario devuelve FALSE.
;;;
;;; Sirve para decidir si tiene sentido preguntar al usuario por la dificultad.
(deffunction hay-variedad-dificultad ()
    (bind ?faciles 0)
    (bind ?no-faciles 0)
    (bind ?candidatas (find-all-facts ((?c receta_interes)) TRUE))
    (progn$
        (?c ?candidatas)
        (if (tiene-propiedad (fact-slot-value ?c nombre) facil)
            then
                (bind ?faciles (+ ?faciles 1))
            else
                (bind ?no-faciles (+ ?no-faciles 1))))
    (return (and (> ?faciles 0) (> ?no-faciles 0)))
)

;;; Determina si merece la pena preguntar al usuario por ingredientes.
;;; Devuelve TRUE si hay más de una receta candidata.
;;; En caso contrario devuelve FALSE.
;;;
;;; Si solo queda una receta (o ninguna), no es necesario preguntar más.
(deffunction merece-pregunta-ingrediente ()
    (return (> (numero-candidatas) 1))
)

;;; Devuelve el nombre de la mejor receta disponible entre las candidatas.
;;; Si no hay recetas candidatas, devuelve FALSE.
;;;
;;; La seleccion se hace recorriendo todas las recetas_interes y comparandolas
;;; segun estos criterios, por este orden:
;;;
;;; 1. Mayor certeza final
;;; 2. Si hay empate en certeza, menor tiempo de cocinado
;;; 3. Si sigue habiendo empate, menor numero de calorias por persona
(deffunction mejor-receta-disponible ()
    (bind ?candidatas (find-all-facts ((?c receta_interes)) TRUE))
    (if (= (length$ ?candidatas) 0)
        then (return FALSE))

    (bind ?mejor FALSE)
    (bind ?mejor-certeza -9999)
    (bind ?mejor-tiempo 9999)
    (bind ?mejor-kcal 9999)

    (progn$
        (?c ?candidatas)
        (bind ?nombre (fact-slot-value ?c nombre))
        (bind ?certeza (certeza-valor ?nombre))
        (bind ?tiempo (dato-valor ?nombre tiempo 9999))
        (bind ?kcal (calorias-por-persona ?nombre))

        (if (or
                (eq ?mejor FALSE)
                (> ?certeza ?mejor-certeza)
                (and (= ?certeza ?mejor-certeza) (< ?tiempo ?mejor-tiempo))
                (and (= ?certeza ?mejor-certeza)
                      (= ?tiempo ?mejor-tiempo)
                      (< ?kcal ?mejor-kcal)))
            then
                (bind ?mejor ?nombre)
                (bind ?mejor-certeza ?certeza)
                (bind ?mejor-tiempo ?tiempo)
                (bind ?mejor-kcal ?kcal)))
    (return ?mejor)
)

;;; Devuelve una explicacion resumida de la evidencia positiva o negativa
;;; acumulada para una receta concreta.
(deffunction explicacion-factores-receta (?nombre ?signo)
    (bind ?hechos
        (find-all-facts
            ((?f factor_certeza_receta))
            (and (eq ?f:receta ?nombre)
                 (eq ?f:signo ?signo))))
    (if (> (length$ ?hechos) 0)
        then
            (return (fact-slot-value (nth$ 1 ?hechos) explicacion))
        else
            (return ""))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; TRANSFORMACIÓN DE RECETA A dato_receta
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Extrae el número de comensales de cada receta y lo almacena como dato_receta
;;; con clave comensales, evitando duplicados.
(defrule obtener_comensales
    (receta (nombre ?r) (comensales ?c))
    (not (dato_receta (receta ?r) (clave comensales) (valor ?)))
    
    =>

    (assert (dato_receta (receta ?r) (clave comensales) (valor ?c)))
)

;;; Extrae la dificultad de cada receta y la almacena como dato_receta
;;; con clave dificultad, evitando duplicados.
(defrule obtener_dificultad
    (receta (nombre ?r) (dificultad ?d))
    (not (dato_receta (receta ?r) (clave dificultad) (valor ?)))
    
    =>

    (assert (dato_receta (receta ?r) (clave dificultad) (valor ?d)))
)

;;; Extrae el tiempo de cocinado de cada receta y lo almacena como dato_receta
;;; con clave tiempo, evitando duplicados.
(defrule obtener_tiempo
    (receta (nombre ?r) (tiempo-cocinado ?t))
    (not (dato_receta (receta ?r) (clave tiempo) (valor ?)))
    
    =>

    (assert (dato_receta (receta ?r) (clave tiempo) (valor ?t)))
)

;;; Extrae el tipo de plato de cada receta y lo almacena como dato_receta
;;; con clave tipo, evitando duplicados.
(defrule obtener_tipo
    (receta (nombre ?r) (tipo-plato ?t))
    (not (dato_receta (receta ?r) (clave tipo) (valor ?)))
   
    =>

    (assert (dato_receta (receta ?r) (clave tipo) (valor ?t)))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; DEDUCIR PROPIEDADES DE RECETAS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Registra los ingredientes de cada receta en formato ingrediente_receta,
;;; a partir de los hechos ingrediente, evitando duplicados.
(defrule registrar-ingrediente-receta
    
    ; Busca hechos de tipo ingrediente y extrae el nombre de la receta y el texto del ingrediente
    (ingrediente (nombre-receta ?r) (nombre-ingrediente ?i))

    ; Evita duplicados  
    (not (ingrediente_receta (receta ?r) (texto ?i)))
    
    =>

    (assert (ingrediente_receta (receta ?r) (texto ?i)))
)

;;; Extrae las calorias de la informacion nutricional de cada receta
;;; y las almacena como dato_receta con clave calorias, evitando duplicados.
(defrule deducir-calorias
   (receta (nombre ?r) (info-nutricional $? ?y $?))

   ; Detecta "kcal" en cualquier formato
    (test (neq (str-index "kcal" (lowcase (sym-cat ?y))) FALSE))

   ; Evita duplicados
   (not (dato_receta (receta ?r) (clave calorias) (valor ?)))

   =>
    
   (assert (dato_receta 
      (receta ?r) 
      (clave calorias) 
      (valor (obtener-numero-previo (lowcase (sym-cat ?y)) "kcal"))
   ))
)

;;; Extrae la cantidad de grasas de la informacion nutricional de cada receta
;;; y la almacena como dato_receta con clave grasas, evitando duplicados.
(defrule deducir-grasas
    (receta (nombre ?r) (info-nutricional $? ?y $?))
    (test (str-index "g grasas" (sym-cat ?y)))
    (not (dato_receta (receta ?r) (clave grasas) (valor ?)))
    
    =>

    (assert (dato_receta
        (receta ?r)
        (clave grasas)
        (valor (obtener-numero-previo (sym-cat ?y) "g grasas"))))
)

;;; Extrae la cantidad de proteinas de la informacion nutricional de cada receta
;;; y la almacena como dato_receta con clave proteinas, evitando duplicados.
(defrule deducir-proteinas
    (receta (nombre ?r) (info-nutricional $? ?y $?))
    (test (str-index "g proteinas" (sym-cat ?y)))
    (not (dato_receta (receta ?r) (clave proteinas) (valor ?)))
    
    =>

    (assert (dato_receta
        (receta ?r)
        (clave proteinas)
        (valor (obtener-numero-previo (sym-cat ?y) "g proteinas"))))
)

;;; Extrae la cantidad de carbohidratos de la informacion nutricional de cada receta
;;; y la almacena como dato_receta con clave carbohidratos, evitando duplicados.
(defrule deducir-carbohidratos
    (receta (nombre ?r) (info-nutricional $? ?y $?))
    (test (str-index "g carbohidratos" (sym-cat ?y)))
    (not (dato_receta (receta ?r) (clave carbohidratos) (valor ?)))
    
    =>

    (assert (dato_receta
        (receta ?r)
        (clave carbohidratos)
        (valor (obtener-numero-previo (sym-cat ?y) "g carbohidratos"))))
)

;;; Extrae la cantidad de fibra de la informacion nutricional de cada receta
;;; y la almacena como dato_receta con clave fibra, evitando duplicados.
(defrule deducir-fibra
    (receta (nombre ?r) (info-nutricional $? ?y $?))
    (test (str-index "g fibra" (sym-cat ?y)))
    (not (dato_receta (receta ?r) (clave fibra) (valor ?)))
    
    =>

    (assert (dato_receta
        (receta ?r)
        (clave fibra)
        (valor (obtener-numero-previo (sym-cat ?y) "g fibra"))))
)

;;; Deducir si una receta se prepara rapidamente.
;;; Una receta se considera rapida si su tiempo de cocinado
;;; es menor o igual a 20 minutos.
(defrule deducir-rapida
    (dato_receta (receta ?r) (clave tiempo) (valor ?t))
    (test (<= ?t 20))
    (not (propiedad_receta (receta ?r) (clave rapida)))
    
    =>

    (assert (propiedad_receta (receta ?r) (clave rapida)))
)

;;; Deducir si una receta es facil de preparar.
;;; Una receta se considera facil si su dificultad es baja o mejor,
;;; es decir, si toma alguno de los valores: facil, baja, muy_baja o muy-baja.
(defrule deducir-facil
    (dato_receta (receta ?r) (clave dificultad) (valor ?d))
    
    ; Comprueba que la dificultad es baja o mejor usando la función  
    (test (es-dificultad-baja-o-mejor ?d))
    (not (propiedad_receta (receta ?r) (clave facil)))
    
    =>

    ; Si se cumplen las condiciones, marca la receta como facil  
    (assert (propiedad_receta (receta ?r) (clave facil)))
)

;;; Deducir si una receta es ligera en calorias.
;;; Una receta es ligera si sus calorías por persona son menores
;;; o iguales a 400 kcal.
(defrule deducir-ligera
    (declare (salience 500))

    ; ; Selecciona una receta del sistema
    (receta (nombre ?r))

    ; Obtiene las calorías asociadas a la receta
    (dato_receta (receta ?r) (clave calorias) (valor ?kcal))
    (dato_receta (receta ?r) (clave comensales) (valor ?c))

    ; Comprueba que las calorías y el número de comensales son válidos
    (test (> ?kcal 0))
    (test (> ?c 0))

    ; Condición principal: receta ligera si kcal por persona <= 400
    (test (<= (/ ?kcal ?c) 400)) 

    ; Evita volver a marcar como ligera si ya lo es
    (not (propiedad_receta (receta ?r) (clave ligera)))

    =>

    ; Si se cumplen las condiciones, marca la receta como ligera
    (assert (propiedad_receta (receta ?r) (clave ligera)))
)

;;; Deducir si una receta es rica en proteinas
(defrule deducir-rica-en-proteinas
    (dato_receta (receta ?r) (clave proteinas) (valor ?p))
    (dato_receta (receta ?r) (clave comensales) (valor ?c))
    (test (> ?c 0))
    (test (>= (/ ?p ?c) 15))
    (not (propiedad_receta (receta ?r) (clave rica_en_proteinas)))
    
    =>

    (assert (propiedad_receta (receta ?r) (clave rica_en_proteinas)))
)

;;; Comprueba si un texto contiene alguna de las palabras indicadas.
(deffunction contiene-alguno (?texto $?palabras)
    (bind ?txt (lowcase (sym-cat ?texto)))
    (progn$ (?p ?palabras)
        (if (neq (str-index (lowcase (sym-cat ?p)) ?txt) FALSE)
            then (return TRUE)))
    (return FALSE)
)

;;; Detecta si una receta contiene carne o pescado a partir de sus ingredientes.
;;; Incluye diferentes tipos de carne, pescado y marisco.
(defrule detectar-carne-o-pescado
    (ingrediente_receta (receta ?r) (texto ?i))
    (test (contiene-alguno ?i
        ;; Carnes
        pollo ternera cerdo cordero carne pato pavo
        jamon chorizo salchicha morcilla bacon panceta
        solomillo secreto lomo costilla hamburguesa

        ;; Pescados
        atun salmon bacalao merluza bonito sardina sardinas
        boqueron boquerones anchoa anchoas trucha lubina dorada

        ;; Mariscos
        gambas langostino langostinos camarones
        pulpo calamar sepia mejillon mejillones
        almeja almejas berberecho berberechos
        gamba cigala navajas

        ;; Otros
        guanciale))
        
    (not (propiedad_receta (receta ?r) (clave lleva_carne_o_pescado)))
    
    =>

    (assert (propiedad_receta (receta ?r) (clave lleva_carne_o_pescado)))
)

;;; Detecta si una receta contiene productos de origen animal
(defrule detectar-producto-animal
    (ingrediente_receta (receta ?r) (texto ?i))
    (test (contiene-alguno ?i
        ;; Lacteos
        leche queso yogur mantequilla nata mascarpone
        condensada evaporada crema cuajada requeson mozzarella
        parmesano cheddar emmental gouda ricotta

        ;; Huevos
        huevo huevos yema yemas clara claras

        ;; Otros productos animales frecuentes
        miel gelatina))
    (not (propiedad_receta (receta ?r) (clave lleva_producto_animal)))
    
    =>

    (assert (propiedad_receta (receta ?r) (clave lleva_producto_animal)))
)

;;; Deducir si una receta es vegetariana, 
;;; es decir, si no lleva carne ni pescado.
(defrule deducir-vegetariana
    (declare (salience -1))
    (receta (nombre ?r))
    (not (propiedad_receta (receta ?r) (clave lleva_carne_o_pescado)))
    (not (propiedad_receta (receta ?r) (clave vegetariana)))
    
    =>

    (assert (propiedad_receta (receta ?r) (clave vegetariana)))
)

;;; Deducir si una receta es vegana, 
;;; es decir, si no lleva carne, pescado ni productos de origen animal.
(defrule deducir-vegana
    (declare (salience -2))
    (receta (nombre ?r))
    (not (propiedad_receta (receta ?r) (clave lleva_carne_o_pescado)))
    (not (propiedad_receta (receta ?r) (clave lleva_producto_animal)))
    (not (propiedad_receta (receta ?r) (clave vegana)))
    
    =>

    (assert (propiedad_receta (receta ?r) (clave vegana)))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; INCERTIDUMBRE - FACTORES DE CERTEZA
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Si el usuario ha pedido algo rapido, una receta rapida se favorece claramente.
(defrule fc-receta-rapida-a-favor
    (declare (salience 20))
    (modulo calcular_certezas)
    (respuesta_usuario (clave tiempo) (valor rapido))
    (receta_interes (nombre ?r))
    (propiedad_receta (receta ?r) (clave rapida))
    =>
    (assert (factor_certeza_receta
        (receta ?r)
        (signo si)
        (valor (encadenado 1 0.7))
        (explicacion "la receta encaja bien con tu preferencia de rapidez")))
)

;;; Si se ha pedido algo rapido pero la receta no lo es, se penaliza ligeramente.
(defrule fc-receta-rapida-en-contra
    (declare (salience 20))
    (modulo calcular_certezas)
    (respuesta_usuario (clave tiempo) (valor rapido))
    (receta_interes (nombre ?r))
    (not (propiedad_receta (receta ?r) (clave rapida)))
    =>
    (assert (factor_certeza_receta
        (receta ?r)
        (signo no)
        (valor (encadenado 1 0.35))
        (explicacion "no es de las opciones mas rapidas disponibles")))
)

;;; Si el usuario quiere un tiempo normal, se premian recetas moderadas.
(defrule fc-receta-tiempo-normal-a-favor
    (declare (salience 20))
    (modulo calcular_certezas)
    (respuesta_usuario (clave tiempo) (valor normal))
    (receta_interes (nombre ?r))
    (test (<= (dato-valor ?r tiempo 9999) 50))
    =>
    (assert (factor_certeza_receta
        (receta ?r)
        (signo si)
        (valor (encadenado 1 0.45))
        (explicacion "tiene un tiempo de cocinado razonable para lo que buscas")))
)

;;; Si el usuario prioriza facilidad, las recetas faciles se favorecen.
(defrule fc-receta-facil-a-favor
    (declare (salience 20))
    (modulo calcular_certezas)
    (respuesta_usuario (clave dificultad) (valor facil))
    (receta_interes (nombre ?r))
    (propiedad_receta (receta ?r) (clave facil))
    =>
    (assert (factor_certeza_receta
        (receta ?r)
        (signo si)
        (valor (encadenado 1 0.6))
        (explicacion "su elaboracion es sencilla")))
)

;;; Si se pide facilidad y la receta no es facil, se penaliza un poco.
(defrule fc-receta-facil-en-contra
    (declare (salience 20))
    (modulo calcular_certezas)
    (respuesta_usuario (clave dificultad) (valor facil))
    (receta_interes (nombre ?r))
    (not (propiedad_receta (receta ?r) (clave facil)))
    =>
    (assert (factor_certeza_receta
        (receta ?r)
        (signo no)
        (valor (encadenado 1 0.3))
        (explicacion "requiere algo mas de elaboracion que otras alternativas")))
)

;;; Si el usuario prioriza un ingrediente concreto, eso pesa mucho en la recomendacion.
(defrule fc-receta-ingrediente-a-favor
    (declare (salience 20))
    (modulo calcular_certezas)
    (respuesta_usuario (clave ingrediente) (valor ?ingrediente&~ninguno))
    (receta_interes (nombre ?r))
    (test (receta-contiene-ingrediente ?r ?ingrediente))
    =>
    (assert (factor_certeza_receta
        (receta ?r)
        (signo si)
        (valor (encadenado 1 0.8))
        (explicacion "incluye el alimento que has querido priorizar")))
)

;;; Si se habia pedido un ingrediente y la receta no lo lleva, la evidencia es negativa.
(defrule fc-receta-ingrediente-en-contra
    (declare (salience 20))
    (modulo calcular_certezas)
    (respuesta_usuario (clave ingrediente) (valor ?ingrediente&~ninguno))
    (receta_interes (nombre ?r))
    (test (eq (receta-contiene-ingrediente ?r ?ingrediente) FALSE))
    =>
    (assert (factor_certeza_receta
        (receta ?r)
        (signo no)
        (valor (encadenado 1 0.25))
        (explicacion "no lleva el ingrediente concreto que habias indicado")))
)

;;; Propiedades positivas de alto nivel aportan evidencia ligera aunque no sean decisivas.
(defrule fc-receta-ligera-a-favor
    (declare (salience 10))
    (modulo calcular_certezas)
    (respuesta_usuario (clave tipo_comida) (valor dieta))
    (receta_interes (nombre ?r))
    (propiedad_receta (receta ?r) (clave ligera))
    =>
    (assert (factor_certeza_receta
        (receta ?r)
        (signo si)
        (valor (encadenado 1 0.1))
        (explicacion "es una opcion ligera")))
)

(defrule fc-receta-proteinas-a-favor
    (declare (salience 10))
    (modulo calcular_certezas)
    (or (respuesta_usuario (clave tiempo) (valor rapido))
        (respuesta_usuario (clave dificultad) (valor facil)))
    (receta_interes (nombre ?r))
    (propiedad_receta (receta ?r) (clave rica_en_proteinas))
    =>
    (assert (factor_certeza_receta
        (receta ?r)
        (signo si)
        (valor (encadenado 1 0.1))
        (explicacion "aporta una cantidad interesante de proteinas")))
)

;;; Combina evidencia del mismo signo acumulada para una receta.
(defrule combinar-factores-mismo-signo
    (declare (salience 5))
    (modulo calcular_certezas)
    ?f <- (factor_certeza_receta (receta ?r) (signo ?s) (valor ?fc1) (explicacion ?e1))
    ?g <- (factor_certeza_receta (receta ?r) (signo ?s) (valor ?fc2) (explicacion ?e2))
    (test (< (fact-index ?f) (fact-index ?g)))
    =>
    (retract ?f ?g)
    (assert (factor_certeza_receta
        (receta ?r)
        (signo ?s)
        (valor (combinacion ?fc1 ?fc2))
        (explicacion (str-cat ?e1 "; " ?e2))))
)

;;; Si hay evidencia positiva y negativa, se obtiene una certeza neta.
(defrule certeza-receta-con-signos
    (declare (salience 1))
    (modulo calcular_certezas)
    (receta_interes (nombre ?r))
    (factor_certeza_receta (receta ?r) (signo si) (valor ?fc1))
    (factor_certeza_receta (receta ?r) (signo no) (valor ?fc2))
    (not (certeza_receta (receta ?r) (valor ?)))
    =>
    (assert (certeza_receta (receta ?r) (valor (- ?fc1 ?fc2))))
)

;;; Si solo hay evidencia a favor, la certeza es positiva.
(defrule certeza-receta-solo-positiva
    (declare (salience 1))
    (modulo calcular_certezas)
    (receta_interes (nombre ?r))
    (factor_certeza_receta (receta ?r) (signo si) (valor ?fc))
    (not (factor_certeza_receta (receta ?r) (signo no)))
    (not (certeza_receta (receta ?r) (valor ?)))
    =>
    (assert (certeza_receta (receta ?r) (valor ?fc)))
)

;;; Si solo hay evidencia en contra, la certeza queda negativa.
(defrule certeza-receta-solo-negativa
    (declare (salience 1))
    (modulo calcular_certezas)
    (receta_interes (nombre ?r))
    (factor_certeza_receta (receta ?r) (signo no) (valor ?fc))
    (not (factor_certeza_receta (receta ?r) (signo si)))
    (not (certeza_receta (receta ?r) (valor ?)))
    =>
    (assert (certeza_receta (receta ?r) (valor (- 0 ?fc))))
)

;;; Si ninguna preferencia aporta evidencia, la receta queda con certeza neutra.
(defrule certeza-receta-neutra
    (declare (salience 0))
    (modulo calcular_certezas)
    (receta_interes (nombre ?r))
    (not (factor_certeza_receta (receta ?r) (signo ?)))
    (not (certeza_receta (receta ?r) (valor ?)))
    =>
    (assert (certeza_receta (receta ?r) (valor 0)))
)

;;; Caso de respaldo: si el usuario no ha afinado por ningun criterio opcional,
;;; todas las recetas compatibles parten con certeza neutra.
(defrule certeza-receta-neutra-por-indiferencia-total
    (declare (salience 1))
    (modulo calcular_certezas)
    (respuesta_usuario (clave ingrediente) (valor ninguno))
    (respuesta_usuario (clave tiempo) (valor indiferente))
    (respuesta_usuario (clave dificultad) (valor indiferente))
    (receta_interes (nombre ?r))
    (not (certeza_receta (receta ?r) (valor ?)))
    =>
    (assert (certeza_receta (receta ?r) (valor 0)))
)

;;; Cuando ya no queda ninguna receta candidata sin certeza calculada,
;;; pasamos a la fase de propuesta final.
(defrule cerrar-calculo-certezas
    (declare (salience -10))
    ?m <- (modulo calcular_certezas)
    (not (and
        (receta_interes (nombre ?r))
        (not (certeza_receta (receta ?r) (valor ?)))))
    =>
    (retract ?m)
    (assert (modulo proponer_receta))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; MODULO 1 - PEDIR INFORMACION ESENCIAL
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Inicializa el sistema experto.
;;; Se ejecuta una sola vez al comienzo, marcando el sistema como iniciado
;;; y activando el módulo de bienvenida.
(defrule iniciar-sistema
    (declare (salience 1000))
    (not (sistema_iniciado))

    =>

    ; Añade el hecho sistema_iniciado para indicar que el sistema ya ha arrancado
    ; y evitar que esta regla vuelva a dispararse
    (assert (sistema_iniciado))

    ; Añade el hecho modulo bienvenida para activar el módulo de bienvenida
    ; e iniciar la interacción con el usuario
    (assert (modulo bienvenida))
)

;;; Muestra el mensaje de bienvenida al usuario y presenta el sistema.
;;; Ofrece la opcion de listar todas las recetas disponibles y,
;;; una vez finalizado, pasa al módulo de preparación de candidatas.
(defrule bienvenida

    ; Busca un hecho (modulo bienvenida) en la base de hechos y lo guarda en la variable ?m
    ?m <- (modulo bienvenida)

    =>

    (printout t crlf "Bienvenido a ¿Que cocino hoy?" crlf)
    (printout t "Voy a intentar recomendarte una receta razonable preguntando solo lo necesario." crlf)
    (printout t "Ahora mismo hay " (numero-recetas-disponibles) " recetas disponibles." crlf)

    ; Pregunta al usuario si quiere ver la lista de recetas y guarda la respuesta en ?listar
    (bind ?listar (pregunta-opcion "Quieres que te las liste" si no))

    ; Si el usuario responde "si", muestra todas las recetas disponibles
    (if (eq ?listar si)
        then
            (printout t crlf "Recetas disponibles:" crlf)
            (listar-todas-las-recetas))

    ; Elimina el hecho (modulo bienvenida) para evitar que la regla se vuelva a ejecutar
    (retract ?m)

    ; Activa el siguiente módulo del sistema: preparar_candidatas
    (assert (modulo preparar_candidatas))
)

;;; Inicializa el conjunto de recetas candidatas.
(defrule preparar-candidatas

    ; Comprueba que el sistema está en el módulo preparar_candidatas
    (modulo preparar_candidatas)

    ; Busca una receta y guarda su nombre en la variable ?r
    (receta (nombre ?r))

    ; Asegura que esa receta aún no está marcada como candidata de interés
    (not (receta_interes (nombre ?r)))

    ; Asegura que esa receta no ha sido rechazada previamente
    (not (rechazada (nombre ?r)))

    =>

    ; Marca la receta como candidata de interés añadiendo el hecho correspondiente
    (assert (receta_interes (nombre ?r)))
)

;;; Finaliza la fase de preparación de candidatas.
;;; Una vez añadidas todas las recetas posibles, se cambia al módulo
;;; de recogida de restricciones del usuario.
(defrule fin-preparar-candidatas

    ; Se asigna baja prioridad para que esta regla se ejecute después de generar todas las candidatas
    (declare (salience -10))

    ; Busca el hecho (modulo preparar_candidatas) y lo guarda en la variable ?m
    ?m <- (modulo preparar_candidatas)

    =>

    ; Elimina el módulo actual para evitar que se sigan generando candidatas
    (retract ?m)

    ; Activa el siguiente módulo del sistema: preguntar_restricciones
    (assert (modulo preguntar_restricciones))
)

;;; Solicita al usuario una restricción inicial fuerte sobre el tipo de comida
;;; (vegana, vegetariana, dieta o ninguna) y el número de comensales.
;;; Almacena las respuestas y pasa al módulo de filtrado de recetas compatibles.
(defrule preguntar-restriccion-comida

    ; Busca el hecho (modulo preguntar_restricciones) y lo guarda en ?m
    ?m <- (modulo preguntar_restricciones)

    =>

    (printout t crlf "Primero necesito una o dos restricciones esenciales para descartar rapidamente recetas que claramente no te servirian." crlf)
    (printout t "Te pregunto por el tipo de comida porque puede actuar como filtro fuerte desde el principio." crlf)

    ; Pregunta el tipo de comida (vegana, vegetariana, dieta o ninguna)
    ; y guarda la respuesta como un hecho respuesta_usuario con clave tipo_comida
    (assert (respuesta_usuario
        (clave tipo_comida)
        (valor (pregunta-opcion "Quieres una receta vegana, vegetariana, de dieta o ninguna en especial"
                                        vegana vegetariana dieta ninguna))))

    (printout t "Tambien te pregunto por comensales para evitar proponerte recetas que se queden cortas para vuestro grupo." crlf)
    ; Pregunta el número de comensales 
    (assert (respuesta_usuario
        (clave comensales)
        (valor (pregunta-numero-o-cero "Cuantas personas sois? (0 si te da igual): "))))

    ; Elimina el módulo actual para no repetir las preguntas
    (retract ?m)

    ; Activa el siguiente módulo: filtrar_compatibles
    (assert (modulo filtrar_compatibles))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; MODULO 2 - OBTENER RECETAS COMPATIBLES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Filtra las recetas candidatas para el caso de dieta vegana.
;;; Elimina aquellas recetas que no tienen la propiedad vegana.
(defrule filtrar-compatibles-vegana

    ; Comprueba que el sistema está en el módulo filtrar_compatibles
    (modulo filtrar_compatibles)

    ; Verifica que el usuario ha elegido comida vegana
    (respuesta_usuario (clave tipo_comida) (valor vegana))

    ; Busca una receta candidata y guarda el hecho en ?c y su nombre en ?r
    ?c <- (receta_interes (nombre ?r))

    ; Comprueba que la receta NO tiene la propiedad vegana
    (not (propiedad_receta (receta ?r) (clave vegana)))

    =>

    (registrar-descarte "no cumplir la restriccion vegana")

    ; Elimina la receta de las candidatas por no cumplir la restricción vegana
    (retract ?c)
)

;;; Filtra las recetas candidatas para el caso de dieta vegetariana.
;;; Elimina aquellas recetas que no tienen la propiedad vegetariana.
(defrule filtrar-compatibles-vegetariana

    ; Comprueba que el sistema está en el módulo filtrar_compatibles
    (modulo filtrar_compatibles)

    ; Verifica que el usuario ha elegido comida vegetariana
    (respuesta_usuario (clave tipo_comida) (valor vegetariana))

    ; Busca una receta candidata, guarda el hecho en ?c y su nombre en ?r
    ?c <- (receta_interes (nombre ?r))

    ; Comprueba que la receta NO tiene la propiedad vegetariana
    (not (propiedad_receta (receta ?r) (clave vegetariana)))

    =>

    (registrar-descarte "no cumplir la restriccion vegetariana")

    ; Elimina la receta de las candidatas por no cumplir la restricción vegetariana
    (retract ?c)
)

;;; Filtra las recetas candidatas para el caso de dieta (ligera).
;;; Elimina aquellas recetas que no cumplen la condición de ser ligeras
;;; en calorías por persona.
(defrule filtrar-compatibles-ligera

    ; Comprueba que el sistema está en el módulo filtrar_compatibles
    (modulo filtrar_compatibles)

    ; Verifica que el usuario ha elegido una opción de dieta (comida ligera)
    (respuesta_usuario (clave tipo_comida) (valor dieta))

    ; Busca una receta candidata, guarda el hecho en ?c y su nombre en ?r
    ?c <- (receta_interes (nombre ?r))

    ; Comprueba que la receta NO tiene la propiedad ligera
    (not (propiedad_receta (receta ?r) (clave ligera)))

    =>

    (registrar-descarte "no entrar dentro de las opciones ligeras")

    ; Elimina la receta de las candidatas por no cumplir la restricción de dieta (ligera)
    (retract ?c)
)

;;; Filtra las recetas candidatas según el número de comensales indicado
;;; por el usuario. Elimina aquellas recetas cuyo número de comensales
;;; es inferior al solicitado.
(defrule filtrar-compatibles-comensales

    ; Comprueba que el sistema está en el módulo filtrar_compatibles
    (modulo filtrar_compatibles)

    ; Obtiene el número de comensales indicado por el usuario (?n), asegurando que sea mayor que 0
    (respuesta_usuario (clave comensales) (valor ?n&:(> ?n 0)))

    ; Busca una receta candidata, guarda el hecho en ?c y su nombre en ?r
    ?c <- (receta_interes (nombre ?r))

    ; Comprueba si la receta tiene capacidad para menos comensales que los indicados
    (test (< (dato-valor ?r comensales 0) ?n))

    =>

    (registrar-descarte "no tener suficientes comensales")

    ; Elimina la receta de las candidatas por no tener suficientes comensales
    (retract ?c)
)

;;; Finaliza la fase de filtrado de recetas compatibles.
;;; Una vez aplicadas todas las restricciones iniciales del usuario,
;;; se pasa al módulo de propuesta de tipos de plato.
(defrule cerrar-filtrado-compatible

    ; Se asigna baja prioridad para que esta regla se ejecute después de aplicar todos los filtros
    (declare (salience -10))

    ; Busca el hecho (modulo filtrar_compatibles) y lo guarda en la variable ?m
    ?m <- (modulo filtrar_compatibles)

    =>

    (informar-descartes-resumidos)
    (informar-numero-candidatas "Tras aplicar las restricciones esenciales quedan")
    (limpiar-descartes-resumidos)

    ; Elimina el módulo actual para evitar que se sigan aplicando filtros
    (retract ?m)

    ; Activa el siguiente módulo del sistema: proponer_tipos
    (assert (modulo proponer_tipos))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; MODULO 3 - PROPONER TIPO DE RECETA
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Registra los tipos de plato candidatos a partir de las recetas candidatas.
;;; Para cada receta_interes, obtiene su tipo, lo normaliza y lo añade
;;; como tipo_candidato si todavía no existe.
(defrule registrar-tipo-candidato

    ; Comprueba que el sistema está en el módulo proponer_tipos
    (modulo proponer_tipos)

    ; Toma una receta candidata y guarda su nombre en ?r
    (receta_interes (nombre ?r))

    ; Verifica que ese tipo de receta aún no ha sido registrado como candidato
    (test (not (existe-tipo-candidato (dato-valor ?r tipo principal))))

    =>

    ; Añade el tipo de la receta (normalizado) como tipo candidato
    (assert (tipo_candidato (tipo (normalizar-tipo-plato (dato-valor ?r tipo principal)))))
)

;;; Detecta si no hay recetas compatibles tras el filtrado inicial.
;;; En ese caso, informa al usuario y finaliza el sistema.
(defrule sin-recetas-compatibles

    ; Busca el módulo actual y lo guarda en ?m
    ?m <- (modulo proponer_tipos)

    ; Comprueba que no queda ninguna receta candidata
    (not (receta_interes (nombre ?)))

    =>

    ; Informa al usuario de que no hay recetas compatibles
    (printout t crlf "No he encontrado recetas compatibles con esas restricciones esenciales." crlf)

    ; Elimina el módulo actual
    (retract ?m)

    ; Activa el módulo de finalización
    (assert (modulo finalizar))
)

;;; Muestra al usuario los tipos de receta disponibles entre las candidatas
;;; y le pide que seleccione uno. La respuesta se almacena y se pasa al
;;; módulo de filtrado por tipo.
(defrule proponer-tipos-al-usuario

    ; Baja prioridad para ejecutarse después de registrar tipos
    (declare (salience -10))

    ; Busca el módulo actual
    ?m <- (modulo proponer_tipos)

    ; Asegura que existe al menos un tipo candidato
    (tipo_candidato (tipo ?))

    =>

    ; Obtiene la lista de tipos válidos
    (bind ?tipos-validos (tipos-candidatos-lista))

    ; Muestra los tipos disponibles
    (printout t crlf "Con las restricciones esenciales ya aplicadas, ahora tiene sentido decidir el tipo de plato antes de elegir una receta concreta." crlf)
    (printout t crlf "Con esas condiciones, los tipos de receta compatibles son:" crlf)

    ; Recorre todos los tipos candidatos y los imprime
    (do-for-all-facts ((?t tipo_candidato)) TRUE
        (printout t "- " ?t:tipo crlf))

    ; Pregunta al usuario qué tipo quiere y guarda la respuesta
    (assert (respuesta_usuario
        (clave tipo_aceptado)
        (valor (pregunta-opcion-lista "Que tipo de receta quieres que te sugiera ahora"
                                                (expand$ ?tipos-validos)))))

    ; Elimina el módulo actual
    (retract ?m)

    ; Activa el módulo de filtrado por tipo
    (assert (modulo filtrar_por_tipo))
)


;;; Filtra las recetas candidatas según el tipo elegido por el usuario.
;;; Elimina aquellas cuyo tipo (normalizado) no coincide con el seleccionado.
(defrule filtrar-por-tipo-aceptado

    ; Comprueba que el sistema está en el módulo filtrar_por_tipo
    (modulo filtrar_por_tipo)

    ; Obtiene el tipo elegido por el usuario
    (respuesta_usuario (clave tipo_aceptado) (valor ?t))

    ; Toma una receta candidata
    ?c <- (receta_interes (nombre ?r))

    ; Comprueba que el tipo de la receta es distinto del seleccionado
    (test (neq (normalizar-tipo-plato (dato-valor ?r tipo principal)) ?t))

    =>

    (registrar-descarte "no pertenecer al tipo de receta elegido")

    ; Elimina la receta por no coincidir con el tipo elegido
    (retract ?c)
)

;;; Finaliza la fase de filtrado por tipo de receta.
;;; Una vez aplicado el filtro, se pasa al módulo de selección de preferencias.
(defrule cerrar-filtrado-tipo

    ; Baja prioridad para ejecutarse al final del filtrado
    (declare (salience -10))

    ; Busca el módulo actual
    ?m <- (modulo filtrar_por_tipo)

    =>

    (informar-descartes-resumidos)
    (informar-numero-candidatas "Dentro del tipo elegido quedan")
    (limpiar-descartes-resumidos)

    ; Elimina el módulo actual
    (retract ?m)

    ; Activa el siguiente módulo: pedir preferencias de selección
    (assert (modulo pedir_preferencias_seleccion))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; MODULO 4 - PEDIR PREFERENCIAS DE SELECCION
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Solicita al usuario preferencias adicionales para afinar la selección
;;; de recetas dentro del tipo elegido.
;;; Pregunta opcionalmente por ingrediente, tiempo y dificultad en función
;;; de si existe variedad suficiente entre las recetas candidatas.
;;; Almacena las respuestas del usuario y pasa al módulo de propuesta final.
(defrule preguntar-preferencias-de-seleccion
    
    ; Busca el módulo actual y lo guarda en ?m
    ?m <- (modulo pedir_preferencias_seleccion)

    =>

    (printout t crlf "Ahora solo necesito afinar un poco la seleccion dentro de ese tipo." crlf)

    ; Comprueba si merece la pena preguntar por ingrediente
    (if (merece-pregunta-ingrediente)
        then
            (printout t "Te pregunto por un alimento concreto porque aun quedan varias recetas posibles." crlf)
            (bind ?usar-ingrediente (pregunta-opcion "Quieres que la receta lleve algun alimento concreto" si no))
            (if (eq ?usar-ingrediente si)
                then
                    ; Pide el ingrediente al usuario
                    (printout t "Que alimento quieres que lleve la receta? ")
                    (bind ?ingrediente (lowcase (read)))

                    ; Comprueba si hay alguna receta candidata que contenga ese ingrediente
                    (if (existe-candidata-con-ingrediente ?ingrediente)
                        then
                            ; Guarda el ingrediente como preferencia del usuario
                            (assert (respuesta_usuario (clave ingrediente) (valor ?ingrediente)))
                        else
                            ; Informa de que no hay recetas con ese ingrediente
                            (printout t "Con las condiciones que has dado hasta ahora no encuentro recetas que lleven ese alimento." crlf)
                            (printout t "Voy a seguir buscando la mejor opcion posible sin imponerlo." crlf)
                            (assert (respuesta_usuario (clave ingrediente) (valor ninguno))))
                else
                    (assert (respuesta_usuario (clave ingrediente) (valor ninguno))))
        else
            (printout t "No te pregunto por ingredientes porque ya no hace falta afinar mas por ese criterio." crlf)
            (assert (respuesta_usuario (clave ingrediente) (valor ninguno))))

    ; Comprueba si merece la pena preguntar por tiempo de cocinado
    (if (hay-variedad-tiempo)
        then
            (printout t "Tambien tiene sentido preguntarte por el tiempo porque hay recetas rapidas y otras mas lentas." crlf)
            ; Pregunta preferencia de tiempo y la guarda
            (assert (respuesta_usuario
                (clave tiempo)
                (valor (pregunta-opcion "Quieres algo rapido, normal o te da igual"
                                                rapido normal indiferente))))
        else
            (printout t "No te pregunto por el tiempo porque las recetas que quedan son parecidas en ese aspecto." crlf)
            (assert (respuesta_usuario (clave tiempo) (valor indiferente))))

    ; Comprueba si merece la pena preguntar por dificultad
    (if (hay-variedad-dificultad)
        then
            (printout t "Voy a preguntarte por la dificultad porque entre las candidatas hay recetas mas faciles que otras." crlf)
            ; Pregunta preferencia de dificultad y la guarda
            (assert (respuesta_usuario
                (clave dificultad)
                (valor (pregunta-opcion "Prefieres una receta facil o te da igual"
                                                facil indiferente))))
        else
            (printout t "No te pregunto por la dificultad porque las alternativas restantes son similares en elaboracion." crlf)
            (assert (respuesta_usuario (clave dificultad) (valor indiferente))))

    ; Elimina el módulo actual
    (retract ?m)

    ; Activa el módulo de calculo de certeza antes de proponer receta
    (assert (modulo calcular_certezas))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; MODULO 5 - PROPONER RECETA
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Selecciona la mejor receta disponible entre las candidatas actuales,
;;; la registra como propuesta y pasa al módulo de visualización.
(defrule proponer-mejor-receta

    ; Busca el módulo actual y lo guarda en ?m
    ?m <- (modulo proponer_receta)

    ; Comprueba que existe al menos una receta candidata
    (receta_interes (nombre ?))

    =>

    (printout t crlf "Voy a valorar las recetas que quedan usando factores de certeza para ponderar tus preferencias no esenciales." crlf)

    ; Calcula la mejor receta disponible según los criterios definidos
    ; ** 
    (bind ?mejor (mejor-receta-disponible)) 

    ; Guarda la receta seleccionada como propuesta
    (assert (propuesta (nombre ?mejor)))

    ; Elimina el módulo actual
    (retract ?m)

    ; Activa el módulo para mostrar la propuesta al usuario
    (assert (modulo mostrar_propuesta))
)

;;; Muestra al usuario la receta propuesta, sus características principales
;;; y una justificación personalizada en función de sus restricciones
;;; y preferencias. Permite aceptarla o rechazarla; si se rechaza,
;;; la receta se marca como rechazada y se intenta ofrecer otra.
(defrule mostrar-propuesta

    ; Busca el módulo actual y lo guarda en ?m
    ?m <- (modulo mostrar_propuesta)

    ; Obtiene la receta propuesta y la guarda en ?p, su nombre en ?r
    ?p <- (propuesta (nombre ?r))

    =>

    (printout t crlf "Te propongo la receta: " ?r crlf crlf)

    ; Muestra las características principales de la receta
    (printout t "Caracteristicas principales:" crlf)
    (printout t "- Tipo de plato: " (normalizar-tipo-plato (dato-valor ?r tipo principal)) crlf)
    (printout t "- Dificultad: " (dato-valor ?r dificultad media) crlf)
    (printout t "- Comensales: " (dato-valor ?r comensales 0) crlf)
    (printout t "- Tiempo de cocinado: " (dato-valor ?r tiempo 0) " minutos" crlf)
    (printout t "- Calorias aproximadas por persona: " (calorias-por-persona ?r) crlf)
    (printout t "- Certeza final estimada: " (certeza-valor ?r) crlf)
    (printout t "- Enlace: " (enlace-receta ?r) crlf crlf)

    (printout t "Por que creo que te interesa:" crlf)

    ; Justificación personalizada basada en las restricciones y preferencias del usuario
    (if (and (eq (respuesta-valor tipo_comida ninguna) vegana)
                (tiene-propiedad ?r vegana))
        then (printout t "- Cumple tu restriccion de comida vegana." crlf))

    (if (and (eq (respuesta-valor tipo_comida ninguna) vegetariana)
                (tiene-propiedad ?r vegetariana))
        then (printout t "- Cumple tu restriccion de comida vegetariana." crlf))

    (if (and (eq (respuesta-valor tipo_comida ninguna) dieta)
                (tiene-propiedad ?r ligera))
        then (printout t "- Es una opcion ligera dentro de las disponibles." crlf))

    (printout t "- Es del tipo de receta que has elegido dentro de las opciones compatibles." crlf)

    (if (and (> (respuesta-valor comensales 0) 0)
         (>= (dato-valor ?r comensales 0) (respuesta-valor comensales 0)))
        then (printout t "- Sirve para el numero de personas indicado." crlf))

    (if (and (eq (respuesta-valor tiempo indiferente) rapido)
                (tiene-propiedad ?r rapida))
        then (printout t "- Se prepara rapidamente." crlf))

    (if (and (eq (respuesta-valor tiempo indiferente) normal)
                (<= (dato-valor ?r tiempo 9999) 50))
        then (printout t "- Entre las opciones disponibles, esta receta tiene un tiempo adecuado para lo que buscas." crlf))

    (if (and (eq (respuesta-valor dificultad indiferente) facil)
                (tiene-propiedad ?r facil))
        then (printout t "- Tiene una elaboracion sencilla." crlf))

    (if (receta-contiene-ingrediente ?r (respuesta-valor ingrediente ninguno))
        then (printout t "- Incluye el ingrediente que querias priorizar." crlf))

    (if (tiene-propiedad ?r rica_en_proteinas)
        then (printout t "- Ademas aporta una cantidad interesante de proteinas." crlf))

    (bind ?exp-a-favor (explicacion-factores-receta ?r si))
    (if (neq ?exp-a-favor "")
        then (printout t "- Evidencia a favor: " ?exp-a-favor "." crlf))

    (bind ?exp-en-contra (explicacion-factores-receta ?r no))
    (if (neq ?exp-en-contra "")
        then (printout t "- Evidencia en contra: " ?exp-en-contra "." crlf))

    (printout t "- Entre las recetas que seguian siendo compatibles, esta es la que mejor ha encajado con tus preferencias ponderadas mediante factores de certeza." crlf)

    (bind ?resp (pregunta-opcion "Aceptas esta receta o prefieres otra" aceptar otra))

    ; Si acepta, finaliza el sistema
    (if (eq ?resp aceptar)
        then
            (retract ?m ?p)
            (assert (modulo finalizar))
        else
            ; Si no acepta, elimina la propuesta actual
            (retract ?m ?p)
            
            ; Marca la receta como rechazada
            (assert (rechazada (nombre ?r)))
            
            ; Busca la receta en las candidatas
            (bind ?c (find-all-facts ((?x receta_interes)) (eq ?x:nombre ?r)))
            
            ; Si existe, la elimina de candidatas
            (if (> (length$ ?c) 0)
                then (retract (nth$ 1 ?c)))
            
            ; Activa el módulo para proponer otra receta
            (assert (modulo reofrecer)))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; MODULO 6 - REOFRECER SI EL USUARIO RECHAZA
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Gestiona el caso en el que el usuario rechaza una receta propuesta.
;;; Si aún quedan recetas candidatas, informa al usuario e intenta
;;; proponer una nueva receta dentro del mismo tipo seleccionado.
(defrule reofrecer-receta

    ; Busca el módulo actual y lo guarda en ?m
    ?m <- (modulo reofrecer)

    ; Comprueba que aún queda al menos una receta candidata
    (receta_interes (nombre ?))

    =>

    ; Informa al usuario de que se intentará proponer otra receta
    (printout t crlf "Voy a intentar proponerte otra receta del mismo tipo." crlf)

    ; Elimina el módulo actual
    (retract ?m)

    ; Activa el módulo para proponer otra receta
    (assert (modulo proponer_receta))
) 

;;; Detecta que no quedan más recetas candidatas tras varios rechazos.
;;; Informa al usuario de que no hay más alternativas disponibles
;;; y finaliza el sistema.
(defrule sin-mas-alternativas

    ; Busca el módulo actual y lo guarda en ?m
    ?m <- (modulo reofrecer)

    ; Comprueba que no queda ninguna receta candidata
    (not (receta_interes (nombre ?)))

    =>

    ; Informa al usuario de que no hay más alternativas
    (printout t crlf "No quedan mas recetas compatibles dentro del tipo elegido." crlf)

    ; Elimina el módulo actual
    (retract ?m)

    ; Activa el módulo de finalización
    (assert (modulo finalizar))
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; MODULO 7 - FINALIZAR
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Finaliza la ejecución del sistema experto.
;;; Muestra un mensaje de cierre al usuario y elimina el módulo actual,
;;; indicando que no quedan más acciones por realizar.
(defrule finalizar

    ; Busca el módulo actual y lo guarda en ?m
    ?m <- (modulo finalizar)

    =>

    ; Muestra un mensaje final al usuario indicando que el sistema ha terminado
    (printout t crlf "Fin del sistema. Buen provecho." crlf)

    ; Elimina el módulo actual para terminar completamente la ejecución
    (retract ?m)
)