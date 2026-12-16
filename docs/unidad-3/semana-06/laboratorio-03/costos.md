# Estimación de costos del despliegue

**Plantilla de trabajo · Laboratorio 03 · Actividad 6**

Esta plantilla se rellena con **sus** datos medidos, no con valores inventados. Cada casilla
que no pueda justificar con una salida de `medir.sh` o de la calculadora del proveedor hay
que dejarla marcada como estimación y decirlo.

> **Sobre los precios.** No se dan precios en este documento, y es a propósito: cambian cada
> pocos meses y varían por región. Tomar un precio de unos apuntes y presentarlo como actual
> es un error de método. Los precios se consultan en la calculadora oficial del proveedor el
> día que se hace la estimación, y se cita la fecha de consulta.

---

## 1. Qué se paga en la nube

Antes de calcular, conviene tener claro **qué** se factura. Casi nunca es lo que uno espera.

| Concepto | Cómo se cobra | El error típico |
|---|---|---|
| **Cómputo** (nodos o pods) | Por hora de existencia, no de uso | Una máquina encendida sin tráfico cuesta igual que una con tráfico |
| **Memoria** | Normalmente incluida en el tipo de máquina | Pedir más memoria obliga a un tipo mayor, y eso sube también la CPU |
| **Almacenamiento persistente** | Por GB **aprovisionado**, no usado | Un disco de 100 GB con 2 GB dentro cuesta 100 GB |
| **Transferencia de salida** | Por GB que sale a internet | La entrada suele ser gratis; la salida, no. Es la factura sorpresa más común |
| **Transferencia entre zonas** | Por GB | Dos servicios que se hablan mucho, en zonas distintas, generan costo por hablar |
| **Balanceador de carga** | Tarifa fija por hora **más** tráfico | Existe aunque no reciba una sola petición |
| **Dirección IP pública** | Por hora, a veces solo si está sin usar | Una IP reservada y olvidada sigue costando |
| **Registro de imágenes** | Por GB almacenado | Las imágenes viejas no se borran solas |
| **Registros y métricas** | Por GB ingerido y por tiempo de retención | Un registro muy verboso puede costar más que el cómputo que lo produce |
| **Plano de control gestionado** | Tarifa fija por clúster y hora | Un clúster de pruebas olvidado cuesta igual que uno de producción |

> **Los dos que más sorprenden** son la transferencia de salida y la retención de registros.
> En este laboratorio, el registro en JSON de cada petición es muy útil para diagnosticar y,
> a escala, es una línea significativa de la factura. La decisión de **qué** registrar y
> **cuánto tiempo** conservarlo es una decisión económica, no solo técnica.

---

## 2. Datos medidos

Rellene con la salida de `bash medir.sh` o `.\medir.ps1`.

**Fecha de la medición:** _______________
**Contexto del clúster** (`kubectl config current-context`): _______________

### 2.1 Consumo observado

| Servicio | Réplicas | CPU real (medida) | Memoria real (medida) | CPU `requests` | Memoria `requests` |
|---|---|---|---|---|---|
| contador | 1 | ____ m | ____ Mi | 25m × 1 = 25m | 48Mi × 1 = 48Mi |
| catalogo | 3 | ____ m | ____ Mi | 50m × 3 = 150m | 64Mi × 3 = 192Mi |
| pedidos | 2 | ____ m | ____ Mi | 50m × 2 = 100m | 64Mi × 2 = 128Mi |
| puerta | 1 | ____ m | ____ Mi | 25m × 1 = 25m | 32Mi × 1 = 32Mi |
| **Total** | **7** | **____ m** | **____ Mi** | **300m** | **400Mi** |

> Las `requests` se multiplican por el número de réplicas: lo que el nodo aparta no es lo
> que pide un pod, sino lo que piden todos. Compruebe las cifras contra sus manifiestos con
> `.\medir.ps1`, que las lee del clúster y no de esta tabla.

### 2.2 El hueco entre lo reservado y lo usado

| | CPU | Memoria |
|---|---|---|
| Reservado (suma de `requests`) | 300 m | 400 Mi |
| Usado de verdad (medido) | ____ m | ____ Mi |
| **Desperdicio** | ____ m | ____ Mi |
| **Porcentaje aprovechado** | ____ % | ____ % |

> Este cuadro es el corazón del uso responsable de recursos. El nodo cuenta las `requests`
> como ocupadas y **no las puede dar a otro pod**, se usen o no. Reservar de más no es
> prudencia: es capacidad pagada que nadie aprovecha.
>
> Y hay un segundo efecto, menos obvio: unas `requests` infladas hacen que el nodo parezca
> lleno antes de tiempo, lo que dispara el escalado del clúster y añade nodos innecesarios.
> El desperdicio se multiplica.

### 2.3 Comportamiento bajo carga

De sus propias mediciones de los pasos 7 y 8, no de una herramienta externa:

| Dato | De dónde sale | Valor medido |
|---|---|---|
| Código de `/api/productos` con el contador caído | Paso 7.1 | ____ |
| Código de `/api/visitas` con el contador caído | Paso 7.1 | ____ |
| Código de `/api/pedidos` con el contador caído | Paso 7.1 | ____ |
| Tiempo de `/api/visitas` con el contador lento | Paso 8.2 | ____ s |
| Tiempo de `/api/visitas` con la espera subida a 10 s | Paso 8.3 | ____ s |
| Pedidos duplicados sin clave de idempotencia | Paso 9.2 | ____ |
| Pedidos duplicados con clave de idempotencia | Paso 9.3 | ____ |

> **Por qué estas siete filas y no unas gráficas bonitas.** Cada una es un número que usted
> midió y puede defender, y cada una sostiene una afirmación del informe: que el sistema se
> degrada en vez de caerse, que el tiempo de espera más corto de la cadena es el que manda,
> y que la idempotencia evita el cargo duplicado. Una gráfica sin un experimento detrás no
> demuestra nada.

> **Una observación sobre el tráfico que no se ve.** Las peticiones a `/health` suelen ser
> las más numerosas del sistema, por encima del tráfico real: con `periodSeconds: 5`, cada
> pod recibe 12 por minuto, 17 280 al día. No es un error, pero conviene saberlo. En un
> sistema con muchos pods las sondas son tráfico, consumen CPU y, si se registran, generan
> volumen de registros que se paga. Por eso en la puerta están con `access_log off`.

---

## 3. Estimación

### 3.1 Método

No estime «el costo de la aplicación». Estime **cada concepto por separado** y súmelos:

```
costo mensual =  cómputo
              +  almacenamiento
              +  transferencia de salida
              +  balanceador
              +  plano de control del clúster
              +  registros y métricas
```

### 3.2 Hoja de cálculo

Consulte los precios en la calculadora oficial del proveedor que elija y anote la fecha.

**Proveedor:** _______________
**Región:** _______________
**Fecha de consulta de precios:** _______________
**Enlace a la calculadora usada:** _______________

| Concepto | Cantidad (de sus datos) | Precio unitario | Costo mensual |
|---|---|---|---|
| Nodos de cómputo | ____ nodos de tipo ______ | ______ / hora | ______ |
| Plano de control gestionado | 1 clúster | ______ / hora | ______ |
| Balanceador de carga | 1 | ______ / hora | ______ |
| Dirección IP pública | ____ | ______ / hora | ______ |
| Almacenamiento de imágenes | ____ GB | ______ / GB·mes | ______ |
| Transferencia de salida | ____ GB/mes | ______ / GB | ______ |
| Ingesta de registros | ____ GB/mes | ______ / GB | ______ |
| **TOTAL** | | | **______** |

### 3.3 Cómo estimar el tamaño del nodo con sus datos

Las `requests` totales de su sistema son el mínimo que el nodo debe ofrecer:

```
CPU necesaria    = suma de requests de CPU     + margen del sistema (~10 %)
Memoria necesaria = suma de requests de memoria + margen del sistema (~20 %)
```

El sistema de Kubernetes (kubelet, kube-proxy, DNS) consume recursos del nodo antes de que
quede algo para sus pods. Un nodo de 2 vCPU y 4 GiB **no** ofrece 2000m y 4096Mi a sus
aplicaciones.

Compruébelo en su propio clúster:

```bash
kubectl describe node
```

Busque las secciones `Capacity` y `Allocatable`. La diferencia entre las dos es lo que se
queda el sistema.

---

## 4. Tres reducciones concretas

La Actividad 6 pide **proponer acciones concretas**, no generalidades. Cada una con su
número, su efecto y su contrapartida.

### Reducción 1 — Ajustar las `requests` a lo medido

| | |
|---|---|
| **Qué se cambia** | `requests` de CPU y memoria de cada servicio, usando los valores de §2.1 |
| **Cuánto ahorra** | ____ m de CPU y ____ Mi de memoria liberados por nodo |
| **Qué se arriesga** | Si se ajusta demasiado fino, un pico hace que el pod no encuentre hueco o se quede sin memoria |
| **Cómo se verifica** | `bash medir.sh` después del cambio; que ningún pod aparezca como `OOMKilled` |

### Reducción 2 — _______________________________

| | |
|---|---|
| **Qué se cambia** | |
| **Cuánto ahorra** | |
| **Qué se arriesga** | |
| **Cómo se verifica** | |

### Reducción 3 — _______________________________

| | |
|---|---|
| **Qué se cambia** | |
| **Cuánto ahorra** | |
| **Qué se arriesga** | |
| **Cómo se verifica** | |

> **Candidatos para las reducciones 2 y 3**, por si ayuda a pensar. No las copie: elija las
> que tengan sentido en **su** medición y justifíquelas con sus números.
>
> - Reducir las réplicas del catálogo si la latencia medida no lo justifica.
> - Subir `periodSeconds` de las sondas, que son la mayoría del tráfico.
> - No registrar las peticiones a `/health`, que no aportan nada al diagnóstico.
> - Bajar la retención de registros de 30 días a 7.
> - Apagar el entorno de práctica fuera del horario de clase.
> - Usar una imagen base más pequeña: `python:3.12-alpine` frente a `slim`.
> - Reducir `maxReplicas` del autoescalado, que es un techo de gasto.

---

## 5. Uso responsable: lo que no se mide en pesos

El RAE 3 habla de **responsabilidad** en el manejo de recursos, no solo de costo. Hay un
componente que la factura no refleja.

| Dimensión | Pregunta que se responde | Su respuesta |
|---|---|---|
| **Capacidad ociosa** | ¿Cuántas horas al día corre el sistema sin atender tráfico? | |
| **Huella energética** | ¿Cuánta de la capacidad reservada se convierte en calor sin hacer trabajo? | |
| **Región del centro de datos** | ¿La región elegida usa energía de bajas emisiones? ¿Se consultó? | |
| **Ciclo de vida** | ¿Qué se borra y cuándo? ¿Hay recursos de prácticas anteriores vivos ahora mismo? | |
| **Proporcionalidad** | ¿El tamaño del despliegue corresponde al problema, o se sobredimensionó «por si acaso»? | |

### Compruébelo ahora mismo

Busque recursos olvidados en su propio clúster, de este laboratorio y de los anteriores:

```bash
kubectl get all --all-namespaces
```

```bash
docker images
```

```bash
docker ps -a
```

> Si encuentra contenedores parados de los Laboratorios 01 y 02, o imágenes que ya no usa,
> ahí tiene el primer dato de esta sección. **Apagar lo que no se usa es la acción de uso
> responsable más barata y la que menos se hace.**

Para limpiar lo que ya no sirve:

```bash
docker container prune
```

```bash
docker image prune -a
```

> El segundo comando borra **todas** las imágenes que ningún contenedor use. Si va a seguir
> con el laboratorio, no lo ejecute todavía.

---

## 6. Qué entregar

De esta plantilla, el informe de la Actividad 6 debe llevar:

- [ ] La tabla de §2.1 completa, con los valores medidos.
- [ ] El cuadro de desperdicio de §2.2, con el porcentaje aprovechado.
- [ ] La hoja de §3.2, con el proveedor, la región y la fecha de consulta de precios.
- [ ] Las tres reducciones de §4, cada una con su número y su contrapartida.
- [ ] La tabla de §5 respondida, incluida la comprobación de recursos olvidados.
- [ ] La captura de pantalla de la salida de `medir.sh` que respalda los números.

> **Un informe sin la captura no puntúa.** Un número sin la medición que lo produjo es una
> afirmación, no una evidencia, y distinguir las dos cosas es parte de lo que se evalúa.
