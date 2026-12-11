# Recursos y lecturas — Semana 1

## Lectura central del eje 1 — Fundamentos cloud

**Mell, P., y Grance, T. (2011).** *The NIST definition of cloud computing* (NIST Special
Publication 800-145). U.S. Department of Commerce.

Siete páginas. Es la fuente primaria de todo lo visto esta semana y la referencia que se
espera ver citada cuando un trabajo del módulo defina computación en la nube o clasifique
modelos de servicio y despliegue.

**Qué leer con atención:** la sección 2 (*Essential Characteristics*) completa. Las
secciones 3 y 4 —modelos de servicio y de despliegue— se trabajan en la Unidad 2, pero
conviene una primera lectura.

**Preguntas que debe poder responder al terminar:**
1. ¿Qué significa exactamente que el autoservicio sea «unilateral»?
2. ¿Qué dice NIST sobre la ubicación de los recursos?
3. ¿Por qué el documento habla de capacidades que «aparecen como ilimitadas» y no de
   capacidades ilimitadas?

---

## Lectura central del eje 2 — Microservicios

**Lewis, J., y Fowler, M. (2014).** *Microservices: a definition of this new architectural
term*. https://martinfowler.com/articles/microservices.html

El artículo que fijó el término. Es la fuente que se espera ver citada cuando un trabajo del
módulo defina microservicios. Se lee en una hora.

**Qué leer con atención:** las nueve características que enumera, y en particular
*Decentralized Data Management* y *Design for failure*. El apartado final, «Are Microservices
the Future?», es deliberadamente prudente: conviene leerlo entero, porque es el antídoto
contra el entusiasmo acrítico que el PAC pide evitar.

**Newman, S. (2021).** *Building Microservices: Designing Fine-Grained Systems* (2.ª ed.).
O'Reilly. **Capítulos 1 y 2.**

El capítulo 1 define el estilo y lo delimita frente a SOA. El capítulo 2 trata el problema
difícil: dónde poner la frontera. Su tratamiento del acoplamiento en cuatro tipos es la
herramienta de análisis más útil de la semana.

**Preguntas que debe poder responder al terminar:**
1. ¿Por qué el despliegue independiente es el criterio decisivo y no el tamaño del servicio?
2. ¿Qué tipo de acoplamiento introduce una base de datos compartida, y por qué es el peor?
3. Si el mismo término significa dos cosas distintas en dos partes del negocio, ¿qué indica eso
   sobre dónde va la frontera?

### Las dos advertencias de Fowler

**Fowler, M. (2015).** *MonolithFirst*.
https://martinfowler.com/bliki/MonolithFirst.html

**Fowler, M. (2014).** *Microservice Prerequisites*.
https://martinfowler.com/bliki/MicroservicePrerequisites.html

Dos textos cortos, de uno de los autores del artículo anterior, que argumentan **cuándo no**
adoptar el estilo. Son la base de la sección 8 de la teoría y del criterio que la Actividad 4
evalúa. Quince minutos cada uno, y de lo más rentable de la semana.

### Fuentes primarias, para consulta

**Conway, M. E. (1968).** How do committees invent? *Datamation, 14*(4), 28–31.

**Rotem-Gal-Oz, A. (2006).** *Fallacies of Distributed Computing Explained*.
https://www.rgoarchitects.com/Files/fallacies.pdf

Las ocho falacias de Deutsch (1994), comentadas una por una. Doce páginas. Se vuelve sobre
ellas en la Semana 6, cuando los fallos de red dejan de ser teoría y se provocan en el
laboratorio.

**Brewer, E. (2012).** CAP twelve years later: how the «rules» have changed. *IEEE Computer,
45*(2), 23–29.

El propio autor del teorema CAP corrige las lecturas simplificadas del «elija dos de tres».
Recomendado a quien le haya quedado la duda tras la sección 7.3 de la teoría.

---

## Lecturas de la unidad (revisión básica)

**Dziak, M. (2022).** Cloud computing. *Cloud Computing-ELL*, 1–4.

Visión panorámica y breve. Útil como primer contacto y para fijar vocabulario.

**Beltrán-López, C. E. (2025).** Cloud computing as an Industry 5.0 enabling technology.
*Revista Ingeniería e Investigación, 45*(2), 1–10. Universidad Nacional de Colombia.
https://revistas.unal.edu.co/index.php/ingeinv/article/view/112793

Sitúa la computación en la nube como tecnología habilitadora en el contexto de la Industria
5.0. Aporta el marco de transformación digital que el PAC invoca en su justificación.

**Mamani-Rodríguez, Z., del Pino-Rodríguez, L., y Gonzales-Suarez, J. C. (2020).**
Arquitectura basada en microservicios y DevOps para una ingeniería de software continua.
*Industrial Data, 23*(2), 141–149.
https://www.redalyc.org/journal/816/81665362014/81665362014.pdf

Lectura puente entre los dos ejes de esta semana y la Semana 2. Conecta microservicios,
contenedores y prácticas DevOps en un ciclo de entrega continua.

---

## Lecturas complementarias

**Guzmán-Valle, E. (2021).** *Computación en la nube o Cloud Computing* [Monografía].
Universidad Nacional de Educación, Lima, Perú.

**Hernández-Quintero, N. L., y Flórez-Fuente, A. S. (2014).** Computación en la nube.
*Revista Mundo FESC*, (8), 46–51.

**Kim, W. (2009).** Cloud computing: Today and tomorrow. *Journal of Object Technology,
8*(1), 65–72. https://www.jot.fm/issues/issue_2009_01/column4.pdf

> Texto de 2009. Léalo con mirada histórica: es interesante contrastar qué anticipó
> correctamente y qué no. Ese contraste es en sí mismo un buen ejercicio crítico.

**Evans, E. (2003).** *Domain-Driven Design: Tackling Complexity in the Heart of Software*.
Addison-Wesley.

> Origen del concepto de contexto acotado. Es un libro extenso; para esta semana basta la
> parte IV, sobre diseño estratégico.

**Richardson, C. (2018).** *Microservices Patterns*. Manning.

> Catálogo de patrones: descomposición, saga, consistencia. Referencia de consulta, no de
> lectura lineal. Su versión en línea, https://microservices.io/patterns/, es gratuita.

**Skelton, M., y Pais, M. (2019).** *Team Topologies*. IT Revolution.

> Desarrolla la condición organizativa de la sección 9 de la teoría: la Ley de Conway como
> instrumento de diseño y no como fatalidad.

---

## Documentación técnica para el laboratorio

| Recurso | Para qué |
|---|---|
| [Docker — Get started](https://docs.docker.com/get-started/) | Instalación y primeros pasos |
| [Docker — Dockerfile reference](https://docs.docker.com/reference/dockerfile/) | Referencia de instrucciones |
| [Docker — Compose file reference](https://docs.docker.com/reference/compose-file/) | Sintaxis de `compose.yaml` |
| [The Twelve-Factor App](https://12factor.net/es/) | Principios de diseño de aplicaciones cloud (disponible en español) |

De *The Twelve-Factor App*, esta semana son directamente pertinentes los factores
**III. Configuraciones**, **VI. Procesos** (sin estado) y **XI. Logs**.

---

## Dónde encontrar la bibliografía

Los recursos del PAC están en el aula virtual, en la sección **Recursos bibliográficos** de
cada unidad. Varios se consultan a través de las bases de datos de la IBERO y requieren
autenticación institucional.

---

## Checklist de la semana

- [ ] Leer Mell y Grance (2011), secciones 1 y 2.
- [ ] Leer Lewis y Fowler (2014) completo, incluido el apartado final.
- [ ] Leer Newman (2021), capítulos 1 y 2.
- [ ] Leer las dos entradas cortas de Fowler: *MonolithFirst* y *Microservice Prerequisites*.
- [ ] Completar el [Laboratorio 01](03-laboratorio-01-entorno.md) hasta el paso 7.
- [ ] Resolver el ejercicio de clasificación de infraestructuras ([§9 del eje 1](01-fundamentos-cloud.md)).
- [ ] Resolver el ejercicio de decisión arquitectónica ([§12 del eje 2](02-microservicios.md)).
- [ ] Verificar el acceso al aula virtual y a las bases de datos.
- [ ] Empezar a pensar con quién conformará equipo para las tareas colaborativas (la primera
      cierra en la Semana 4).

---

| ← | Semana 1 | → |
|---|---|---|
| [Laboratorio 01](03-laboratorio-01-entorno.md) | **Recursos** | [Guion de clase](06-guion-de-clase.md) |
