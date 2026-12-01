<p align="center">
  <img src="https://img.shields.io/badge/CLIPS-6.4-0ea5e9?style=for-the-badge" alt="CLIPS">
  <img src="https://img.shields.io/badge/Prot%C3%A9g%C3%A9-Ontolog%C3%ADas-b91c1c?style=for-the-badge" alt="Protégé">
  <img src="https://img.shields.io/badge/Factores%20de%20certeza-L%C3%B3gica%20difusa-7c3aed?style=for-the-badge" alt="Incertidumbre">
  <img src="https://img.shields.io/badge/UGR-Inform%C3%A1tica%20y%20Mates-0f766e?style=for-the-badge" alt="UGR">
</p>

<h1 align="center">🧠 Ingeniería del Conocimiento · UGR</h1>

<p align="center">
  Sistemas basados en el conocimiento, ontologías y razonamiento con incertidumbre.<br>
  Prácticas de la asignatura del Doble Grado en Informática y Matemáticas (Universidad de Granada).
</p>

---

## 🗂️ Prácticas

| | Práctica | Qué hace | Tecnología |
|:-:|---|---|---|
| 🥗 | [**P1**](./P1) · Dieta cardiosaludable | Sistema experto que recomienda la cantidad a tomar de un alimento según la pirámide alimentaria | CLIPS · reglas y hechos |
| 🍳 | [**P2**](./P2) · Recetas e ingredientes | Representa recetas y deduce propiedades (picante, origen animal, lácteos…) | CLIPS · plantillas y reglas |
| 🍽️ | [**P3**](./P3) · Recomendador de recetas | Recomienda recetas a partir de las preferencias y el perfil del usuario | CLIPS |
| 🧬 | [**P4**](./P4) · Ontología de nutrición | Ontología de un centro de nutrición web con perfiles de clientes y razonador | Protégé · OWL |
| ⚖️ | [**P5**](./P5) · Razonamiento con incertidumbre | Cuatro sistemas: factores de certeza, lógica por defecto, lógica difusa y razonamiento bayesiano | CLIPS |
| 🏁 | [**P6**](./P6) · Práctica final | Sistema experto de recetas que pregunta lo justo, usa factores de certeza y explica sus decisiones | CLIPS |

---

## 🏁 P6 · Sistema experto de recetas

Parte del sistema de las primeras prácticas y lo extiende: en lugar de interrogar al usuario con un cuestionario fijo, **solo pregunta lo que de verdad ayuda a decidir** y justifica cada paso.

<p align="center">
  <img src="assets/flujo.png" alt="Flujo de razonamiento del sistema experto de recetas" width="90%">
</p>

- 🔍 Filtra las recetas incompatibles y resume cuántas descarta en cada fase.
- ❓ Evita preguntas innecesarias: por ejemplo, no pregunta por el tiempo si todas las candidatas tardan lo mismo.
- 🎯 Elige la receta final con **factores de certeza**.
- 🔁 Si rechazas la propuesta, busca otra del mismo tipo de plato sin repetir la descartada.

## ⚖️ P5 · Razonamiento con incertidumbre

| Sistema | Técnica | Qué resuelve |
|---|---|---|
| 🚗 Recomendación de coches | **Factores de certeza** | Aconseja el tipo de coche (diésel, gasolina, híbrido, eléctrico…) según el uso |
| 🏦 Intereses de préstamos | **Lógica por defecto** | Decide si los intereses de un préstamo son deducibles |
| ❤️ Riesgo de infarto | **Lógica difusa** | Estima el riesgo de 0 a 10 a partir de edad, IMC y colesterol |
| 🍝 Gustos de pasta | **Razonamiento bayesiano** | Calcula la probabilidad de que guste la pasta según edad y comidas previas |

---

## 🚀 Cómo ejecutarlo

Necesitas [CLIPS](https://www.clipsrules.net/) (probado con la versión 6.4). Por ejemplo, para la práctica final:

```clips
(load "SE_clasificar_alimentos.clp")
(load "practica_final.clp")
(load "BDrecetas_100.clp")
(reset)
(run)
```

El orden de carga importa. Cada carpeta explica en su memoria cómo lanzar su práctica.

---
