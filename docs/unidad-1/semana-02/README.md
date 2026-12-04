# Semana 2 — Laboratorio: contenerización con Docker

**Unidad 1 · RAE 1 · Semana de laboratorio · 6 h HTD + 12 h HTI**

## Propósito de la semana

Llevar a la práctica la teoría de la Semana 1. Se contenedoriza un servicio, se ejecuta en
tres réplicas y se comprueba con datos propios que **un servicio que guarda estado
conversacional en memoria no puede replicarse sin alterar su comportamiento**.

## Material

El laboratorio y su código viven en la carpeta de la Semana 1, junto a la teoría que
sustentan:

| Documento | Tipo |
|---|---|
| [Laboratorio 01 — Preparación del entorno y primer contenedor](../semana-01/03-laboratorio-01-entorno.md) | Práctica guiada |
| [Código, Dockerfile y scripts](../semana-01/laboratorio-01/) | Archivos de trabajo |

## Qué se evalúa esta semana

**Actividad 1 · Cuestionario 1** (individual, autocalificable).
Ver [ficha](../../actividades/actividad-1-cuestionario-1.md).

El cuestionario evalúa el **RAE 1 completo**: fundamentos de la nube, contenedores,
orquestación y principios de microservicios.

## Conexión con lo que sigue

El laboratorio deja una pregunta abierta: si un contenedor muere, ¿quién lo reinicia? ¿Y si
muere la máquina entera? La **Semana 3** la responde con la orquestación, y la **Semana 4**
despliega este mismo servicio en un clúster.
