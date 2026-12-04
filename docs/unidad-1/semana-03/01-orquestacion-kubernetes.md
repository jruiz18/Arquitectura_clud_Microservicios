# Fundamentos de orquestación de contenedores con Kubernetes

**Semana 3 · Unidad 1 · RAE 1**

---

## 1. El problema: lo que deja de funcionar al pasar de uno a muchos

En el Laboratorio 01 se levantaron tres contenedores con un archivo de Compose. Funcionó, y
en una sola máquina seguiría funcionando con diez. El problema aparece cuando se pregunta
qué ocurre fuera de ese caso cómodo:

| Pregunta | Con contenedores a mano |
|---|---|
| Si el proceso de un contenedor muere, ¿quién lo reinicia? | Nadie, salvo que lo configure |
| Si **la máquina entera** se apaga, ¿quién recoloca sus contenedores? | Nadie |
| Si la carga sube, ¿quién añade copias? | Una persona, despierta y mirando |
| Si hay cinco máquinas, ¿quién decide en cuál va cada contenedor? | Una persona, con una hoja de cálculo |
| Si publico una versión nueva y falla, ¿quién vuelve atrás? | Una persona, a mano, bajo presión |
| ¿A qué dirección le hablan los clientes si los contenedores cambian de sitio? | A ninguna estable |

Ninguna de estas preguntas es difícil por separado. El problema es que **todas ocurren a la
vez, de madrugada y sin avisar**. Un orquestador es el programa que las responde solo.

```mermaid
flowchart LR
    A["<b>Un contenedor</b><br/>docker run"] --> B["<b>Varios en una máquina</b><br/>docker compose"] --> C["<b>Muchos sobre N máquinas</b><br/>orquestador"]
```

> **Kubernetes no es la única respuesta** —existen Docker Swarm, Nomad y los servicios
> gestionados de cada nube— pero es el estándar de hecho, y los conceptos se trasladan.

---

## 2. La idea central: declarar en lugar de ordenar

Es el cambio conceptual de la semana, y todo lo demás se deriva de él.

### 2.1 Imperativo y declarativo

| | Imperativo | Declarativo |
|---|---|---|
| Qué se expresa | Los pasos a ejecutar | El resultado que se quiere |
| Ejemplo | `docker run ... && docker run ... && docker run ...` | `replicas: 3` |
| Cuándo actúa | Una vez, cuando se ejecuta | Continuamente |
| Si algo cambia después | Nada ocurre | El sistema corrige |
| Analogía | «Enciende la calefacción» | «Mantén la casa a 21 grados» |

Un termostato no se ejecuta: **vive**. Mide la temperatura real, la compara con la deseada y
actúa sobre la diferencia, una y otra vez. Kubernetes funciona exactamente así.

### 2.2 El bucle de control

```mermaid
flowchart LR
    D["<b>Estado deseado</b><br/>quiero 3 réplicas"] --> C{"compara"}
    R["<b>Estado real</b><br/>hay 2 réplicas"] --> C
    C -->|"hay diferencia"| A["<b>Actúa</b><br/>crea 1 réplica"]
    A --> R
    C -->|"coinciden"| E["no hace nada"]
```

Este bucle —en la documentación, *reconciliation loop*— se ejecuta permanentemente para cada
objeto del clúster. **No hay un momento en que Kubernetes «termine».**

**Consecuencia práctica.** Si usted borra un pod a mano, no está «rompiendo» nada: está
creando una diferencia que el sistema va a corregir en segundos. Para eliminar algo de
verdad hay que cambiar el estado deseado, no el real.

---

## 3. Arquitectura del clúster

Un clúster son máquinas —físicas o virtuales— con dos papeles.

```mermaid
flowchart TB
    subgraph PC["Plano de control · decide"]
        direction LR
        API["API server<br/>única puerta de entrada"]
        ETCD["etcd<br/>guarda el estado deseado"]
        SCH["Scheduler<br/>elige nodo"]
        CTRL["Controllers<br/>ejecutan los bucles"]
    end
    subgraph N["Nodos · ejecutan"]
        direction LR
        K1["kubelet<br/>+ runtime<br/>+ kube-proxy"]
        K2["kubelet<br/>+ runtime<br/>+ kube-proxy"]
        K3["kubelet<br/>+ runtime<br/>+ kube-proxy"]
    end
    PC --> N
```

### 3.1 Plano de control

| Componente | Qué hace |
|---|---|
| **API server** | Única puerta de entrada. Todo —`kubectl`, los controladores, los nodos— habla con el clúster a través de él. Valida y autoriza cada petición. |
| **etcd** | Base de datos que guarda el estado deseado y el observado. Es la única fuente de verdad del clúster. |
| **Scheduler** | Decide en qué nodo va cada pod nuevo, según recursos pedidos, restricciones y disponibilidad. |
| **Controller manager** | Ejecuta los bucles de control: el que mantiene las réplicas, el que vigila los nodos, y varios más. |

### 3.2 Nodos

| Componente | Qué hace |
|---|---|
| **kubelet** | El agente del nodo. Recibe qué pods le tocan y se asegura de que sus contenedores corran. |
| **Runtime** | Quien realmente ejecuta contenedores: containerd o CRI-O. Es la pieza que en el Laboratorio 01 era Docker. |
| **kube-proxy** | Programa las reglas de red que hacen que un Service tenga una dirección estable. |

> **Lo que conviene retener:** `kubectl` nunca habla con los nodos. Escribe el estado
> deseado en el API server, y a partir de ahí todo ocurre por bucles de control. Por eso un
> comando devuelve el control de inmediato aunque el despliegue tarde minutos.

---

## 4. Los objetos fundamentales

### 4.1 Pod

La unidad mínima de despliegue. **No es un contenedor: es un envoltorio** que contiene uno
—a veces varios— contenedores que comparten red y almacenamiento, y que siempre viven y
mueren juntos en el mismo nodo.

Dos propiedades que lo definen:

- **Es efímero.** Un pod no se repara ni se mueve: se destruye y se crea otro. Nunca
  conserva nada entre una encarnación y la siguiente.
- **Tiene identidad propia.** Nombre e IP únicos, que cambian con cada pod nuevo.

> **Enlace con la Semana 1.** Si un pod es efímero y su IP cambia, cualquier estado guardado
> en su memoria se pierde sin aviso. Es la misma conclusión del Laboratorio 01, ahora como
> propiedad declarada de la plataforma.

En la práctica **casi nunca se crea un pod directamente**: se declara un Deployment y él los
crea.

### 4.2 ReplicaSet

El controlador que mantiene un número de pods idénticos. Es quien ejecuta el bucle «¿hay
tres? si no, créalos». Rara vez se escribe a mano.

### 4.3 Deployment

El objeto que sí se escribe. Gestiona ReplicaSets y añade lo que hace falta para actualizar
sin interrumpir el servicio.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalogo
spec:
  replicas: 3                 # el estado deseado
  selector:
    matchLabels:
      app: catalogo           # qué pods me pertenecen
  template:                   # el molde con que se crean
    metadata:
      labels:
        app: catalogo
    spec:
      containers:
        - name: catalogo
          image: servicio-catalogo:1.0
```

```mermaid
flowchart LR
    D["Deployment<br/>actualizaciones"] --> RS["ReplicaSet<br/>mantiene N"] --> P1["Pod"]
    RS --> P2["Pod"]
    RS --> P3["Pod"]
```

### 4.4 Service

Los pods van y vienen y sus IP cambian. Un **Service** es una dirección estable por delante
de un conjunto cambiante de pods, y reparte el tráfico entre ellos.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: catalogo
spec:
  selector:
    app: catalogo             # a qué pods, por etiqueta
  ports:
    - port: 8000
      targetPort: 8000
```

**Cómo sabe a qué pods apunta:** no guarda una lista. Guarda un **selector de etiquetas**, y
un controlador mantiene al día el conjunto de pods que la cumplen. Si aparecen o desaparecen
pods, el Service se entera solo.

| Tipo | Alcance | Uso |
|---|---|---|
| `ClusterIP` | Solo dentro del clúster | Comunicación entre servicios. Es el valor por defecto |
| `NodePort` | Un puerto en cada nodo | Clúster local de práctica |
| `LoadBalancer` | Balanceador del proveedor cloud | Exposición pública en producción |

> **Este es el «repartidor de carga»** de las láminas de la Semana 1, ahora con nombre
> propio y con una definición precisa.

### 4.5 ConfigMap y Secret

La configuración externalizada que exige el entorno cloud. **ConfigMap** para valores no
sensibles, **Secret** para credenciales. Ambos se inyectan en el pod como variables de
entorno o como archivos.

> **Advertencia honesta:** un Secret está codificado en base64, que **no es cifrado**.
> Protegerlo de verdad exige activar el cifrado en reposo de etcd y restringir los permisos.
> Se retoma en el módulo de Seguridad de la ruta formativa.

### 4.6 Resumen

| Objeto | Responde a |
|---|---|
| **Pod** | ¿Qué se ejecuta? |
| **ReplicaSet** | ¿Cuántas copias hay que mantener? |
| **Deployment** | ¿Cómo se actualiza sin cortar el servicio? |
| **Service** | ¿A qué dirección estable le hablan los clientes? |
| **ConfigMap / Secret** | ¿De dónde sale la configuración? |

---

## 5. Sondas de salud

Sin sondas, el clúster solo sabe si el proceso existe. Un proceso vivo puede estar
bloqueado, sin conexión a su base de datos o sin terminar de arrancar.

| Sonda | Pregunta | Si falla |
|---|---|---|
| **startup** | ¿Terminó de arrancar? | Se reinicia; mientras tanto, las otras no corren |
| **readiness** | ¿Puede atender tráfico? | **Se retira del Service**, pero no se reinicia |
| **liveness** | ¿Sigue sano? | **Se reinicia el contenedor** |

La distinción entre *readiness* y *liveness* es la que más se confunde y la que más daño
hace mal puesta:

- Una aplicación que tarda 40 segundos en arrancar, con una *liveness* de 10 segundos, entra
  en un ciclo de reinicios del que nunca sale. Para eso existe la sonda *startup*.
- Una aplicación saturada que falla la *readiness* deja de recibir tráfico, se recupera y
  vuelve sola. Si eso mismo se pone como *liveness*, se la reinicia justo cuando estaba
  recuperándose.

> **Regla práctica:** *readiness* significa «apártame del tráfico un momento»; *liveness*
> significa «estoy roto, mátame». Son decisiones muy distintas.

---

## 6. Actualizar sin interrumpir

La estrategia por defecto de un Deployment es la **actualización progresiva**: se crean pods
de la versión nueva y se retiran los de la vieja poco a poco, manteniendo el servicio arriba.

```mermaid
flowchart LR
    A["v1 v1 v1"] --> B["v1 v1 v2"] --> C["v1 v2 v2"] --> D["v2 v2 v2"]
```

Dos parámetros la gobiernan: `maxUnavailable`, cuántos pueden faltar, y `maxSurge`, cuántos
de más se permiten temporalmente.

**Volver atrás** es un comando:

```bash
kubectl rollout undo deployment/catalogo
```

Esto es posible porque la imagen es inmutable y está versionada —la propiedad que se vio en
la Semana 1—. Sin imágenes inmutables, «volver a la versión anterior» no significaría nada.

---

## 7. Recursos: `requests` y `limits`

```yaml
resources:
  requests:            # lo que el scheduler reserva
    cpu: "50m"
    memory: "64Mi"
  limits:              # el tope que no puede superar
    cpu: "200m"
    memory: "128Mi"
```

- **`requests`** es lo que el planificador usa para decidir dónde cabe el pod. Un pod sin
  `requests` se coloca a ciegas.
- **`limits`** es el tope. Superar el límite de memoria mata el contenedor con `OOMKilled`;
  superar el de CPU solo lo ralentiza.

> **Por qué importa para la evaluación.** No declarar recursos es la causa más frecuente de
> que un nodo se sature y arrastre a servicios que no tenían ningún problema. El RAE 3 evalúa
> la responsabilidad en el manejo de la infraestructura, y la Actividad 6 pide analizar
> consumo y proponer optimizaciones. Esta es la herramienta con la que se hace.

---

## 8. Qué resuelve un orquestador y qué no

Un informe de maestría tiene que distinguir ambas columnas.

| Resuelve | No resuelve |
|---|---|
| Reiniciar lo que muere | Que la aplicación guarde estado en memoria |
| Recolocar los pods de un nodo caído | Que una transacción abarque dos servicios |
| Repartir el tráfico entre réplicas | Que el diseño de la API sea coherente |
| Escalar según una regla | Decidir cuál es la regla correcta |
| Actualizar sin cortar y volver atrás | Que la versión nueva sea compatible con la anterior |
| Colocar pods según recursos pedidos | Que los números pedidos sean los correctos |

**La frase que conviene retener:** Kubernetes resuelve problemas de *operación*. Los
problemas de *arquitectura* siguen siendo suyos. El Laboratorio 02 lo demuestra: el mismo
contador que fallaba en el Laboratorio 01 seguirá fallando en el clúster.

### 8.1 El costo de adoptarlo

| Costo | Descripción |
|---|---|
| Curva de aprendizaje | Es una plataforma, no una herramienta. Hay decenas de objetos. |
| Complejidad operativa | Un clúster propio hay que actualizarlo, asegurarlo y vigilarlo |
| Recursos base | El plano de control consume aunque no haya aplicaciones |
| Sobreingeniería | Para tres servicios y un equipo, suele ser desproporcionado |

> Para un sistema pequeño y estable, contenedores sobre una máquina o un servicio gestionado
> de contenedores suelen ser la decisión correcta. Afirmarlo con criterios es lo que se
> espera en la Actividad 4.

---

## 9. Glosario de la semana

| Término | Definición |
|---|---|
| **Orquestación** | Gestión automatizada del ciclo de vida de contenedores sobre un conjunto de máquinas, a partir de un estado deseado declarado. |
| **Estado deseado** | Descripción del resultado que se quiere. Vive en etcd. |
| **Estado real** | Lo que de hecho está ocurriendo en el clúster. |
| **Bucle de control** | Ciclo permanente que compara ambos y corrige la diferencia. |
| **Clúster** | Conjunto de máquinas gestionadas como una sola. |
| **Nodo** | Cada máquina del clúster que ejecuta cargas. |
| **Plano de control** | Componentes que deciden: API server, etcd, scheduler, controladores. |
| **Pod** | Unidad mínima de despliegue: uno o más contenedores que comparten red y viven juntos. |
| **ReplicaSet** | Controlador que mantiene N pods idénticos. |
| **Deployment** | Objeto que gestiona ReplicaSets y las actualizaciones progresivas. |
| **Service** | Dirección estable y reparto de tráfico ante un conjunto cambiante de pods. |
| **Selector de etiquetas** | Criterio por el que un objeto encuentra a los pods que le corresponden. |
| **ConfigMap** | Configuración no sensible inyectada en el pod. |
| **Secret** | Igual, para datos sensibles. Codificado, no cifrado por defecto. |
| **readiness** | Sonda que decide si el pod recibe tráfico. |
| **liveness** | Sonda que decide si el contenedor se reinicia. |
| **requests / limits** | Recursos reservados y tope máximo por contenedor. |
| **Actualización progresiva** | Sustitución gradual de pods de una versión por los de otra. |

---

## 10. Ejercicio (trabajo independiente, 1 h)

Responda por escrito. Son el puente al Laboratorio 02 y material para la Actividad 2.

1. Un compañero dice: «borré un pod y Kubernetes lo volvió a crear; es un error, yo quería
   borrarlo». Explique por qué no es un error y qué debería haber hecho.

2. Una aplicación tarda 45 segundos en arrancar. El equipo configura una *liveness* con
   `initialDelaySeconds: 10` y `periodSeconds: 5`. Describa qué va a ocurrir y cómo se
   corrige.

3. ¿Por qué un Service no guarda la lista de IP de sus pods? ¿Qué problema evita esa
   decisión de diseño?

4. Un equipo despliega sin declarar `requests` ni `limits`. Describa dos problemas concretos
   que pueden aparecer, y relaciónelos con el uso responsable de la infraestructura.

5. Para el caso empresarial que su equipo va a elegir en la Actividad 2, indique **una razón
   a favor y una en contra** de adoptar Kubernetes. Ninguna de las dos puede ser «es lo que
   se usa ahora».

---

## 11. Referencias

Giraldo-Mejia, J. C., et al. (2025). Arquitectura de microservicios en Azure para la
recuperación automatizada de incidentes. *Salud, Ciencia y Tecnología, 5*, 1–8.

Mamani-Rodríguez, Z., del Pino-Rodríguez, L., y Gonzales-Suarez, J. C. (2020). Arquitectura
basada en microservicios y DevOps para una ingeniería de software continua. *Industrial
Data, 23*(2), 141–149. Universidad Nacional Mayor de San Marcos.

Ortega-Leonato, A. (2024). *Diseño y despliegue de una solución CI/CD y microservicios con
AWS* [Trabajo de pregrado]. Universidad Politécnica de Madrid.

Documentación oficial de Kubernetes — https://kubernetes.io/es/docs/concepts/

---

| ← | Semana 3 | → |
|---|---|---|
| [Guía de la semana](README.md) | **Teoría** | [Laboratorio 02 · Semana 4](../semana-04/03-laboratorio-02-kubernetes.md) |
