
; Define la estructura de una receta con su nombre, tipo de plato,
; dificultad, numero de comensales, tiempo, informacion nutricional y enlace web.
(deftemplate receta 
(slot nombre (type STRING))
(slot tipo-plato (type SYMBOL))
(slot dificultad (type SYMBOL)) 
(slot comensales (type INTEGER)) 
(slot tiempo-cocinado (type INTEGER))
(multislot info-nutricional) 
(slot enlace-web (type STRING))
)

; Define la estructura de un ingrediente asociado a una receta,
; indicando su nombre, cantidad y unidad de medida.
(deftemplate ingrediente 
(slot nombre-receta (type STRING)) ; Enlace con la receta
(slot nombre-ingrediente (type STRING)) 
(slot cantidad (type FLOAT))
(slot unidad (type SYMBOL)) ; g, ml, unidades, pizca... 
)

; Lista ingredientes que se consideran picantes 
(deffacts ingredientes_picantes
   (es_picante_ingrediente guindilla)
   (es_picante_ingrediente chile)
   (es_picante_ingrediente aji)
   (es_picante_ingrediente cayena)
   (es_picante_ingrediente tabasco)
   (es_picante_ingrediente pimenton_picante)
   (es_picante_ingrediente habanero)
   (es_picante_ingrediente jalapeno)
   (es_picante_ingrediente sriracha)
   (es_picante_ingrediente wasabi)
   (es_picante_ingrediente harissa)
)

; Ampliando el sistema!!!!
(deffacts es_un_tipo_de_alimentos_extra
   (es_un_tipo_de pavo carne_blanca)
   (es_un_tipo_de jamon_serrano fiambres)
   (es_un_tipo_de lomo_embuchado fiambres)
   (es_un_tipo_de sobrasada embutidos)
   (es_un_tipo_de fuet embutidos)
   (es_un_tipo_de calamares pescado)
   (es_un_tipo_de sepia pescado)
   (es_un_tipo_de mejillones pescado)
   (es_un_tipo_de almejas pescado)
   (es_un_tipo_de langostinos pescado)
   (es_un_tipo_de gambones pescado)
   (es_un_tipo_de anchoas pescado)
   (es_un_tipo_de nata lacteos)
   (es_un_tipo_de mantequilla lacteos)
   (es_un_tipo_de ricotta lacteos)
   (es_un_tipo_de mozzarella lacteos)
   (es_un_tipo_de parmesano lacteos)
   (es_un_tipo_de queso_fresco lacteos)
   (es_un_tipo_de queso_rallado lacteos)
   (es_un_tipo_de leche_condensada lacteos)
   (es_un_tipo_de leche_evaporada lacteos)
   (es_un_tipo_de espaguetis pasta)
   (es_un_tipo_de macarrones pasta)
   (es_un_tipo_de fideos pasta)
   (es_un_tipo_de tallarines pasta)
   (es_un_tipo_de lasana pasta)
   (es_un_tipo_de canelones pasta)
   (es_un_tipo_de raviolis pasta)
   (es_un_tipo_de noquis pasta)
   (es_un_tipo_de pan_rallado cereales)
   (es_un_tipo_de galletas cereales)
   (es_un_tipo_de bizcocho cereales)
   (es_un_tipo_de hojaldre cereales)
   (es_un_tipo_de pizza cereales)
   (es_un_tipo_de cerveza cereales)
   (es_un_tipo_de avena cereales)
   (es_un_tipo_de cebada cereales)
   (es_un_tipo_de centeno cereales)
   (es_un_tipo_de lentejas legumbres)
   (es_un_tipo_de alubias legumbres)
   (es_un_tipo_de habichuelas legumbres)
   (es_un_tipo_de avellana frutos_secos)
   (es_un_tipo_de pistacho frutos_secos)
   (es_un_tipo_de cacahuete frutos_secos)
   (es_un_tipo_de pinones frutos_secos)
   (es_un_tipo_de limon fruta)
   (es_un_tipo_de lima fruta)
   (es_un_tipo_de fresa fruta)
   (es_un_tipo_de mango fruta)
   (es_un_tipo_de aguacate fruta)
   (es_un_tipo_de coco fruta)
   (es_un_tipo_de melon fruta)
   (es_un_tipo_de calabaza verdura)
   (es_un_tipo_de calabacin verdura)
   (es_un_tipo_de puerro verdura)
   (es_un_tipo_de hinojo verdura)
   (es_un_tipo_de pepino verdura)
   (es_un_tipo_de espinacas verdura)
   (es_un_tipo_de berenjena verdura)
   (es_un_tipo_de esparragos verdura)
   (es_un_tipo_de champinones verdura)
   (es_un_tipo_de curry especies)
   (es_un_tipo_de guindilla especies)
   (es_un_tipo_de cayena especies)
   (es_un_tipo_de aji especies)
   (es_un_tipo_de miel dulces)
   (es_un_tipo_de chocolate dulces)
   (es_un_tipo_de nutella dulces)
   (es_un_tipo_de brownie dulces)
   (es_un_tipo_de natilla dulces)
)

; Lista de productos que contienen gluten 
(deffacts productos_con_gluten
   (ingrediente_con_gluten pan_rallado)
   (ingrediente_con_gluten pizza)
   (ingrediente_con_gluten cerveza)
   (ingrediente_con_gluten galletas)
   (ingrediente_con_gluten bizcocho)
   (ingrediente_con_gluten hojaldre)
   (ingrediente_con_gluten chocolate_con_leche)
   (ingrediente_con_gluten croissant)
   (ingrediente_con_gluten magdalenas)
   (ingrediente_con_gluten brownie)
   (ingrediente_con_gluten obleas)
   (ingrediente_con_gluten empanada)
   (ingrediente_con_gluten masa_quebrada)
   (ingrediente_con_gluten masa_de_pizza)
   (ingrediente_con_gluten tortillas_de_trigo)
)

;;; ------------------------------------------------------------
; Devuelve el texto en minusculas y con espacios al principio y al final
; para facilitar comparaciones por palabras y evitar coincidencias parciales.
;;; ------------------------------------------------------------
(deffunction recetas-cadena-bordes (?txt)
   (return (str-cat " " (lowcase (str-cat ?txt)) " "))
)

;;; ------------------------------------------------------------
; Comprueba si un texto contiene alguna de las palabras indicadas
; y devuelve TRUE si encuentra al menos una coincidencia.
;;; ------------------------------------------------------------
(deffunction recetas-contiene-alguno (?txt $?palabras)
   (bind ?cadena (lowcase (str-cat ?txt)))
   (progn$ (?p ?palabras)
      (if (neq (str-index (lowcase (str-cat ?p)) ?cadena) FALSE)
         then (return TRUE)))
   (return FALSE)
)

;;; ------------------------------------------------------------
; Extrae el numero que aparece justo antes de una subcadena dada
; dentro de un texto, por ejemplo antes de " kcal" en "447.5 kcal".
;;; ------------------------------------------------------------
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
               then (bind ?pos-actual (- ?pos-actual 1))
               else (break))))
   (if (neq ?resultado "")
      then (return (string-to-field ?resultado))
      else (return 0))
)

; Relaciona ingredientes compuestos o expresiones concretas de la base
; con su ingrediente base  
(deffacts ingredientes_compuestos
   (compuesto_fundamentalmente_por "coco rallado" "coco")
   (compuesto_fundamentalmente_por "queso rallado" "queso")
   (compuesto_fundamentalmente_por "queso fresco" "queso")
   (compuesto_fundamentalmente_por "queso mozzarella rallado" "queso")
   (compuesto_fundamentalmente_por "queso parmesano" "queso")
   (compuesto_fundamentalmente_por "queso ricotta" "queso")
   (compuesto_fundamentalmente_por "queso mozzarella" "queso")
   (compuesto_fundamentalmente_por "arroz cocido" "arroz")
   (compuesto_fundamentalmente_por "huevos duros" "huevo")
   (compuesto_fundamentalmente_por "huevos" "huevo")
   (compuesto_fundamentalmente_por "salmon ahumado" "salmon")
   (compuesto_fundamentalmente_por "pan rallado" "pan")
   (compuesto_fundamentalmente_por "pan duro" "pan")
   (compuesto_fundamentalmente_por "caldo de pollo" "pollo")
   (compuesto_fundamentalmente_por "magret de pato" "pato")
   (compuesto_fundamentalmente_por "diente de ajo" "ajo")
   (compuesto_fundamentalmente_por "dientes de ajo" "ajo")
   (compuesto_fundamentalmente_por "ajos" "ajo")
   (compuesto_fundamentalmente_por "bacalao salado" "bacalao")
   (compuesto_fundamentalmente_por "bacalao desalado" "bacalao")
   (compuesto_fundamentalmente_por "contramuslo de pollo" "pollo")
   (compuesto_fundamentalmente_por "alitas de pollo" "pollo")
   (compuesto_fundamentalmente_por "solomillo de ternera" "ternera")
   (compuesto_fundamentalmente_por "solomillo de cerdo" "cerdo")
   (compuesto_fundamentalmente_por "chorizo fresco" "chorizo")
   (compuesto_fundamentalmente_por "panceta fresca" "panceta")
   (compuesto_fundamentalmente_por "patatas" "patata")
   (compuesto_fundamentalmente_por "patatas grandes" "patata")
   (compuesto_fundamentalmente_por "patatas pequenas" "patata")
   (compuesto_fundamentalmente_por "manzanas" "manzana")
   (compuesto_fundamentalmente_por "naranjas" "naranja")
   (compuesto_fundamentalmente_por "fresas" "fresa")
   (compuesto_fundamentalmente_por "almendras" "almendra")
   (compuesto_fundamentalmente_por "nueces peladas" "nueces")
   (compuesto_fundamentalmente_por "pinones" "pinones")
   (compuesto_fundamentalmente_por "leche condensada" "leche")
   (compuesto_fundamentalmente_por "leche evaporada" "leche")
   (compuesto_fundamentalmente_por "crema de leche" "leche")
   (compuesto_fundamentalmente_por "pulpo cocido" "pulpo")
   (compuesto_fundamentalmente_por "cocochas de merluza" "merluza")
   (compuesto_fundamentalmente_por "salmorejo" "tomate")
   (compuesto_fundamentalmente_por "gazpacho" "tomate")
)

;;;EJERCICIO: Añadir reglas para  deducir tal y como tú lo harias (usando razonamiento basado en conocimiento):
;;;  1) cual o cuales son los ingredientes relevantes de una receta
;;;  2) Si una receta no incluye el tipo de plato, que deduzca y añada, modificando la receta, el tipo de plato que le correspondería (plato principal, postre, entrante, merienda, …)
;;;  3) si una receta es: vegana, vegetariana, picante, sin gluten o sin lactosa, o, si en cuanto a calorías es ligera, normal o calórica o si es de digestión ligera, normal o pesada (teniendo en cuenta en estos últimos casos el tipo de plato que es) 

;;; ------------------------------------------------------------
;;; 1) DETECCION DE INGREDIENTES RELEVANTES
;;; ------------------------------------------------------------

;;; ------------------------------------------------------------
; Marca como ingrediente relevante aquel cuyo nombre aparece
; dentro del nombre de la receta.
;;; ------------------------------------------------------------
(defrule ingrediente_relevante_por_nombre
   
   (declare (salience 900))
   
   ; Toma un ingrediente ?a que pertenece a la receta ?r
   (ingrediente (nombre-receta ?r) (nombre-ingrediente ?a))
   
   ; Comprueba si el nombre del ingrediente aparece dentro del nombre de la receta
   (test (str-index (recetas-cadena-bordes ?a) (recetas-cadena-bordes ?r)))
   
   ; Evita insertar el mismo ingrediente relevante más de una vez
   (not (propiedad_receta ingrediente_relevante ?r ?a))
   
   =>

   ; Guarda que ?a es un ingrediente relevante de la receta ?r
   (assert (propiedad_receta ingrediente_relevante ?r ?a))
)

;;; ------------------------------------------------------------
; Marca como ingrediente relevante la base de un ingrediente compuesto
; cuando ese ingrediente compuesto aparece en una receta.
; Si una receta tiene "queso rallado" maraca "queso" como ingrediente relevante.
;;; ------------------------------------------------------------
(defrule ingrediente_base_de_compuesto_relevante

   ; Da a la regla una prioridad alta para ejecutarse pronto
   (declare (salience 800))

   ; Toma un ingrediente ?a que pertenece a la receta ?r
   (ingrediente (nombre-receta ?r) (nombre-ingrediente ?a))

   ; Comprueba si ese ingrediente compuesto se considera formado
   ; fundamentalmente por un ingrediente base ?base
   (compuesto_fundamentalmente_por ?a ?base)

   ; Evita insertar el mismo ingrediente relevante más de una vez
   (not (propiedad_receta ingrediente_relevante ?r ?base))

   =>

   (assert (propiedad_receta ingrediente_relevante ?r ?base))
)

;;; ------------------------------------------------------------
; Si un ingrediente compuesto tiene una base que aparece en el nombre
; de la receta, entonces el ingrediente compuesto tambien es relevante.
; Ejemplo:
; receta = "Pato a la naranja"
; ingrediente = "magret de pato"
; base = "pato"
; Como "pato" aparece en el nombre de la receta,
; "magret de pato" tambien se marca como relevante.
;;; ------------------------------------------------------------
(defrule ingrediente_compuesto_relevante_si_base_aparece_en_nombre

   (declare (salience 750))

   ; Toma un ingrediente ?a que pertenece a la receta ?r
   (ingrediente (nombre-receta ?r) (nombre-ingrediente ?a))

   ; Comprueba si ese ingrediente compuesto tiene una base ?base
   (compuesto_fundamentalmente_por ?a ?base)

   ; Comprueba si la base aparece en el nombre de la receta
   (test (str-index (recetas-cadena-bordes ?base) (recetas-cadena-bordes ?r)))

   ; Evita duplicados
   (not (propiedad_receta ingrediente_relevante ?r ?a))

   =>

   ; Marca el ingrediente compuesto como relevante
   (assert (propiedad_receta ingrediente_relevante ?r ?a))
)

;;; ------------------------------------------------------------
;;; 2) DEDUCCION Y MODIFICACION DEL TIPO DE PLATO
;;; ------------------------------------------------------------

;;; ------------------------------------------------------------
; Clasifica una receta como plato principal si todavia no tiene tipo asignado
; y tiene algun ingrediente relevante que sea carne o pescado.
;;; ------------------------------------------------------------
(defrule es_plato_principal 

   ; Da prioridad a esta regla para deducir pronto el tipo de plato
   (declare (salience 10))

   ; Toma una receta ?r con su nombre ?nombre y su tipo actual ?tipo
   ?r <- (receta (nombre ?nombre) (tipo-plato ?tipo))

   ; Comprueba que la receta aun no tenga tipo de plato asignado
   (test (or (eq ?tipo nil) (eq ?tipo FALSE)))

   ; Toma un ingrediente relevante de esa receta
   (propiedad_receta ingrediente_relevante ?nombre ?ingrediente)

   ; Comprueba si ese ingrediente es carne o pescado
   (or
      (es_un_tipo_de ?ingrediente carne)
      (es_un_tipo_de ?ingrediente pescado)
   )

   =>

   ; Modifica la receta y le asigna el tipo principal
   (modify ?r (tipo-plato principal))
)

;;; ------------------------------------------------------------
; Clasifica una receta como postre si no tiene tipo asignado
; y contiene ingredientes propios de postres o meriendas dulces.
;;; ------------------------------------------------------------
(defrule deducir_postres

   (declare (salience 10))

   ; Toma una receta ?receta con su nombre ?nombre y su tipo actual ?tipo
   ?receta <- (receta (nombre ?nombre) (tipo-plato ?tipo))

   ; Comprueba que la receta aun no tenga tipo asignado
   (test (or (eq ?tipo nil) (eq ?tipo FALSE)))

   ; Toma un ingrediente relevante de esa receta
   (propiedad_receta ingrediente_relevante ?nombre ?ingrediente)

   ; Comprueba si el ingrediente o el nombre de la receta
   ; encajan con un perfil tipico de postre
   (or
      (es_un_tipo_de ?ingrediente fruta)
      (es_un_tipo_de ?ingrediente dulces)
      (es_un_tipo_de ?ingrediente cereales)
      (test (neq (str-index "ostada" (lowcase ?nombre)) FALSE))
      (and
         (es_un_tipo_de ?ingrediente lacteos)
         (test (neq ?ingrediente queso))
         (not (es_un_tipo_de ?ingrediente queso))
      )
      (test (eq ?ingrediente cafe))
      (test (eq ?ingrediente colacao))
   )

   =>

   (modify ?receta (tipo-plato postre))
)

;;; ------------------------------------------------------------
; Clasifica una receta como entrante si no tiene tipo asignado
; y su nombre contiene palabras tipicas de ese tipo de plato.
;;; ------------------------------------------------------------
(defrule deducir_entrante_por_nombre

   (declare (salience 260))

   ; Toma una receta ?r con su nombre ?nombre y su tipo actual ?t
   ?r <- (receta (nombre ?nombre) (tipo-plato ?t))

   ; Comprueba que la receta aun no tenga tipo asignado
   (test (or (eq ?t nil) (eq ?t FALSE)))

   ; Comprueba si el nombre de la receta contiene palabras tipicas de entrante
   (test (or
      (neq (str-index "ensalada" (lowcase ?nombre)) FALSE)
      (neq (str-index "sopa" (lowcase ?nombre)) FALSE)
      (neq (str-index "crema" (lowcase ?nombre)) FALSE)
      (neq (str-index "gazpacho" (lowcase ?nombre)) FALSE)
      (neq (str-index "salmorejo" (lowcase ?nombre)) FALSE)
   ))

   =>

   (modify ?r (tipo-plato entrante))
)

;;; ------------------------------------------------------------
; Clasifica una receta como desayuno o merienda si no tiene tipo
; asignado y contiene ingredientes o palabras tipicas de ese contexto.
;;; ------------------------------------------------------------
(defrule deducir_desayuno_o_merienda

   (declare (salience 10))

   ; Toma una receta ?receta con su nombre ?nombre y su tipo actual ?tipo
   ?receta <- (receta (nombre ?nombre) (tipo-plato ?tipo))

   ; Comprueba que la receta aun no tenga tipo asignado
   (test (or (eq ?tipo nil) (eq ?tipo FALSE)))

   ; Toma un ingrediente relevante de esa receta
   (propiedad_receta ingrediente_relevante ?nombre ?ingrediente)

   ; Comprueba si el ingrediente o el nombre de la receta
   ; encajan con un perfil tipico de desayuno o merienda
   (or
      (es_un_tipo_de ?ingrediente fruta)
      (es_un_tipo_de ?ingrediente dulces)
      (es_un_tipo_de ?ingrediente cereales)
      (test (neq (str-index "ostada" (lowcase ?nombre)) FALSE))
      (and
         (es_un_tipo_de ?ingrediente lacteos)
         (test (neq ?ingrediente queso))
         (not (es_un_tipo_de ?ingrediente queso))
      )
      (test (eq ?ingrediente cafe))
      (test (eq ?ingrediente colacao))
   )

   =>

   (modify ?receta (tipo-plato desayuno_merienda))
)

;;; ------------------------------------------------------------
;;; 3) PROPIEDADES NUTRICIONALES Y DIETETICAS
;;; ------------------------------------------------------------

;;; ------------------------------------------------------------
; Marca las recetas que contienen carne, pescado o derivados animales
; como embutidos y fiambres.
;;; ------------------------------------------------------------
(defrule receta_tiene_carne_o_pescado

   (declare (salience -1))

   ; Toma un ingrediente ?ingrediente de la receta ?receta
   (ingrediente (nombre-receta ?receta) (nombre-ingrediente ?ingrediente))

   ; Evita duplicar el hecho si ya se habia detectado
   (not (propiedad_receta lleva_carne_o_pescado ?receta))

   ; Comprueba si el ingrediente pertenece a algun grupo de origen animal carnico
   (or
      (es_un_tipo_de ?ingrediente carne)
      (es_un_tipo_de ?ingrediente carne_roja)
      (es_un_tipo_de ?ingrediente pescado)
      (es_un_tipo_de ?ingrediente embutidos)
      (es_un_tipo_de ?ingrediente fiambres)
   )

   =>

   ; Marca que la receta contiene carne o pescado
   (assert (propiedad_receta lleva_carne_o_pescado ?receta))
)

;;; ------------------------------------------------------------
; Marca las recetas que contienen productos animales como lacteos
; o ingredientes basados en huevo.
;;; ------------------------------------------------------------
(defrule receta_tiene_producto_animal

   (declare (salience -1))

   ; Toma un ingrediente ?ingrediente de la receta ?receta
   (ingrediente (nombre-receta ?receta) (nombre-ingrediente ?ingrediente))

   ; Evita duplicar el hecho si ya se habia detectado
   (not (propiedad_receta lleva_producto_animal ?receta))

   ; Comprueba si el ingrediente es un lacteo o si es huevo
   (or
      (es_un_tipo_de ?ingrediente lacteos)
      (test (eq ?ingrediente huevos))
      (test (eq ?ingrediente huevo))
   )

   =>

   (assert (propiedad_receta lleva_producto_animal ?receta))
)

;;; ------------------------------------------------------------
; Clasifica una receta como vegetariana si no contiene carne,
; pescado, embutidos ni fiambres.
;;; ------------------------------------------------------------
(defrule receta_es_vegetariana

   (declare (salience -2))

   ; Toma una receta por su nombre
   (receta (nombre ?nombre))

   ; Comprueba que no se haya detectado carne o pescado en la receta
   (not (propiedad_receta lleva_carne_o_pescado ?nombre))

   =>

   ; Marca la receta como vegetariana
   (assert (propiedad_receta es_vegetariana ?nombre))
)

;;; ------------------------------------------------------------
; Clasifica una receta como vegana si no contiene carne, pescado
; ni otros productos animales como lacteos o huevo.
;;; ------------------------------------------------------------
(defrule receta_es_vegana

   (declare (salience -2))

   (receta (nombre ?nombre))

   ; Comprueba que no tenga carne ni pescado
   (not (propiedad_receta lleva_carne_o_pescado ?nombre))

   ; Comprueba que no tenga otros productos animales
   (not (propiedad_receta lleva_producto_animal ?nombre))

   =>

   (assert (propiedad_receta es_vegana ?nombre))
)

;;; ------------------------------------------------------------
; Marca las recetas que contienen algun ingrediente con gluten
; a partir de una lista de productos conocidos.
;;; ------------------------------------------------------------
(defrule marca_con_gluten

   (declare (salience 180))

   ; Toma un ingrediente ?ing de la receta ?nombre
   (ingrediente (nombre-receta ?nombre) (nombre-ingrediente ?ing))

   ; Toma un producto conocido que contiene gluten
   (ingrediente_con_gluten ?g)

   ; Comprueba si ese producto aparece en el nombre del ingrediente
   (test (neq (str-index (lowcase (str-cat ?g)) (lowcase ?ing)) FALSE))

   ; Evita duplicar el hecho si ya se habia detectado gluten
   (not (tiene_gluten ?nombre))

   =>

   ; Marca que la receta contiene gluten
   (assert (tiene_gluten ?nombre))
)

;;; ------------------------------------------------------------
; Clasifica una receta como sin gluten si no se ha detectado
; ningun ingrediente con gluten.
;;; ------------------------------------------------------------
(defrule es_sin_gluten

   (declare (salience -50))

   ; Toma una receta por su nombre
   (receta (nombre ?nombre))

   ; Comprueba que no se haya detectado gluten en la receta
   (not (tiene_gluten ?nombre))

   ; Evita duplicar el hecho si ya existe
   (not (propiedad_receta es_sin_gluten ?nombre))

   =>

   ; Marca la receta como sin gluten
   (assert (propiedad_receta es_sin_gluten ?nombre))
)

;;; ------------------------------------------------------------
; Marca las recetas que contienen algun ingrediente lacteo.
;;; ------------------------------------------------------------
(defrule receta_tiene_lactosa

   (declare (salience -1))

   ; Toma un ingrediente ?ingrediente de la receta ?receta
   (ingrediente (nombre-receta ?receta) (nombre-ingrediente ?ingrediente))

   ; Evita duplicar el hecho si ya se habia detectado lactosa
   (not (propiedad_receta con_lactosa ?receta))

   ; Comprueba si el ingrediente pertenece al grupo de los lacteos
   (es_un_tipo_de ?ingrediente lacteos)

   =>

   (assert (propiedad_receta con_lactosa ?receta))
)

;;; ------------------------------------------------------------
; Clasifica una receta como sin lactosa si no contiene
; ingredientes lacteos.
;;; ------------------------------------------------------------
(defrule receta_es_sin_lactosa

   (declare (salience -2))

   ; Toma una receta por su nombre
   (receta (nombre ?nombre))

   ; Comprueba que no se haya detectado lactosa en la receta
   (not (propiedad_receta con_lactosa ?nombre))

   =>

   ; Marca la receta como sin lactosa
   (assert (propiedad_receta es_sin_lactosa ?nombre))
)

;;; ------------------------------------------------------------
; Umbrales para clasificar las calorias de una receta
;;; ------------------------------------------------------------
(deffacts umbrales_calorias
   (umbral_calorias ligera 180)
   (umbral_calorias calorica 450)
)

;;; ------------------------------------------------------------
; Extrae las kcal de la informacion nutricional de cada receta
;;; ------------------------------------------------------------
(defrule extraer_calorias_desde_info_nutricional
   (declare (salience 190))
   (receta (nombre ?nombre) (info-nutricional $? ?valor $?))
   (test (str-index "kcal" (lowcase (sym-cat ?valor))))
   (not (calorias_receta ?nombre ?c))
   =>
   (assert (calorias_receta ?nombre (obtener-numero-previo (sym-cat ?valor) " kcal")))
)

;;; ------------------------------------------------------------
; Clasifica una receta como calorica si sus calorias extraidas
; superan el umbral maximo definido para esa categoria.
;;; ------------------------------------------------------------
(defrule es_calorica

   (declare (salience 25))

   ; Toma las calorias calculadas de una receta
   (calorias_receta ?nombre ?kcal)

   ; Toma el umbral a partir del cual una receta se considera calorica
   (umbral_calorias calorica ?max)

   ; Comprueba si las kcal de la receta superan o igualan ese umbral
   (test (>= ?kcal ?max))

   ; Evita duplicar el hecho si ya existe
   (not (propiedad_receta calorias calorica ?nombre))

   =>

   ; Marca la receta como calorica
   (assert (propiedad_receta calorias calorica ?nombre))
)

;;; ------------------------------------------------------------
; Clasifica una receta como ligera si sus calorias extraidas
; son positivas y no superan el umbral bajo definido.
;;; ------------------------------------------------------------
(defrule es_ligera_calorias

   (declare (salience 15))

   ; Toma las calorias calculadas de una receta
   (calorias_receta ?nombre ?kcal)

   ; Toma el umbral maximo para considerar una receta ligera
   (umbral_calorias ligera ?max)

   ; Comprueba que la receta tenga un valor positivo de kcal
   (test (> ?kcal 0))

   ; Comprueba que las kcal no superen el umbral de receta ligera
   (test (<= ?kcal ?max))

   ; Evita clasificarla como ligera si ya es calorica
   (not (propiedad_receta calorias calorica ?nombre))

   ; Evita duplicar el hecho si ya existe
   (not (propiedad_receta calorias ligera ?nombre))

   =>

   (assert (propiedad_receta calorias ligera ?nombre))
)

;;; ------------------------------------------------------------
; Elimina la clasificacion de ligera si la receta ya ha sido
; clasificada tambien como calorica.
;;; ------------------------------------------------------------
(defrule retractar_calorias_ligeras_si_es_calorica

   (declare (salience 14))

   ; Toma el hecho que clasifica la receta como ligera
   ?f <- (propiedad_receta calorias ligera ?nombre)

   ; Comprueba que la misma receta tambien ha sido clasificada como calorica
   (propiedad_receta calorias calorica ?nombre)

   =>

   ; Elimina la clasificacion ligera para evitar contradicciones
   (retract ?f)
)

;;; ------------------------------------------------------------
; Elimina la clasificacion de calorias normal si la receta ya ha sido
; clasificada como ligera o calorica.
;;; ------------------------------------------------------------
(defrule retractar_calorias_normales_si_hay_otra_clase

   (declare (salience -55))

   ; Toma el hecho que clasifica la receta como normal
   ?f <- (propiedad_receta calorias normal ?nombre)

   ; Comprueba si la receta ya tiene otra clasificacion de calorias
   (or
      (propiedad_receta calorias ligera ?nombre)
      (propiedad_receta calorias calorica ?nombre)
   )

   =>

   ; Elimina la clasificacion normal para evitar contradicciones
   (retract ?f)
)

;;; ------------------------------------------------------------
; Clasifica una receta como normal si tiene calorias extraidas
; y no ha sido clasificada ni como ligera ni como calorica.
;;; ------------------------------------------------------------
(defrule es_normal_calorias

   (declare (salience -60))

   ; Toma las calorias calculadas de una receta
   (calorias_receta ?nombre ?kcal)

   ; Comprueba que la receta tenga un valor positivo de kcal
   (test (> ?kcal 0))

   ; Comprueba que no haya sido clasificada como calorica
   (not (propiedad_receta calorias calorica ?nombre))

   ; Comprueba que no haya sido clasificada como ligera
   (not (propiedad_receta calorias ligera ?nombre))

   ; Evita duplicar el hecho si ya existe
   (not (propiedad_receta calorias normal ?nombre))

   =>

   ; Marca la receta como normal en calorias
   (assert (propiedad_receta calorias normal ?nombre))
)

;;; ------------------------------------------------------------
; Clasifica una receta como de digestion ligera si es un entrante,
; postre o desayuno-merienda no calorico, o si ya ha sido marcada
; como ligera en calorias.
;;; ------------------------------------------------------------
(defrule digestion_ligera

   (declare (salience 8))

   ; Comprueba si la receta cumple alguna condicion de digestion ligera
   (or
      (and
         (or
            (receta (nombre ?nombre) (tipo-plato entrante))
            (receta (nombre ?nombre) (tipo-plato postre))
            (receta (nombre ?nombre) (tipo-plato desayuno_merienda))
         )
         (not (propiedad_receta calorias calorica ?nombre))
      )
      (propiedad_receta calorias ligera ?nombre)
   )

   ; Evita duplicar el hecho si ya existe
   (not (propiedad_receta digestion ligera ?nombre))

   =>

   ; Marca la receta como de digestion ligera
   (assert (propiedad_receta digestion ligera ?nombre))
)

;;; ------------------------------------------------------------
; Clasifica una receta como de digestion pesada si es plato principal
; y ademas es calorica o contiene productos animales.
;;; ------------------------------------------------------------
(defrule digestion_pesada

   (declare (salience 8))

   ; Toma una receta clasificada como plato principal
   (receta (nombre ?nombre) (tipo-plato principal))

   ; Comprueba si ademas es calorica o contiene carne, pescado
   ; u otros productos animales
   (or
      (propiedad_receta calorias calorica ?nombre)
      (propiedad_receta lleva_carne_o_pescado ?nombre)
      (propiedad_receta lleva_producto_animal ?nombre)
   )

   ; Evita duplicar el hecho si ya existe
   (not (propiedad_receta digestion pesada ?nombre))

   =>

   ; Marca la receta como de digestion pesada
   (assert (propiedad_receta digestion pesada ?nombre))
)

;;; ------------------------------------------------------------
; Clasifica una receta como de digestion normal si no ha sido
; clasificada ni como ligera ni como pesada.
;;; ------------------------------------------------------------
(defrule digestion_normal

   (declare (salience -70))

   ; Toma una receta por su nombre
   (receta (nombre ?nombre))

   ; Comprueba que no haya sido clasificada como ligera
   (not (propiedad_receta digestion ligera ?nombre))

   ; Comprueba que no haya sido clasificada como pesada
   (not (propiedad_receta digestion pesada ?nombre))

   ; Evita duplicar el hecho si ya existe
   (not (propiedad_receta digestion normal ?nombre))

   =>

   ; Marca la receta como de digestion normal
   (assert (propiedad_receta digestion normal ?nombre))
)