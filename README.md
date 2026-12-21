# Blue Prism en Hyper-V

Laboratorio personal de Guillermo Becerra. Desplegué Blue Prism 7.6 en dos máquinas virtuales, configuré el acceso desde Windows 11 y validé la ejecución de un proceso en Windows Server 2022. El Scheduler completó tres sesiones a intervalos de cinco minutos.

[Ver el caso en GitHub Pages](https://shafumax.github.io/blue-prism-infrastructure-lab/) · [Instalación y configuración](guias/implementacion.md) · [Diagnóstico de diez incidentes](guias/incidentes.md) · [Operación](guias/operacion.md)

![Tres ejecuciones completadas por el Scheduler en Control Room](docs/img/sesiones.webp)

## Arquitectura

| Equipo | Función | Conexión |
| --- | --- | --- |
| Windows 11 | Cliente interactivo, Studio y Control Room | BP-HTTPS hacia SRV-BP01 por TCP 8199 |
| SRV-BP01 | Application Server y Scheduler | WCF sobre HTTPS con certificado del laboratorio |
| SRV-BP01 | SQL Server 2022 Express | Base BluePrismLab en la instancia SQLEXPRESS |
| SRV-BP01 | Runtime Resource público | Automate.exe en sesión interactiva, puerto 8181 |

## Resultados del 21 de diciembre de 2026

| Sesión | Iniciador | Inicio, Buenos Aires | Duración | Resultado |
| --- | --- | --- | --- | --- |
| 2 | admin | 02:24:38 | 34 s | Completed |
| 3 | admin | 02:29:22 | 30 s | Completed con registro de la acción |
| 4 | Scheduler | 03:00:00 | 31 s | Completed |
| 5 | Scheduler | 03:05:00 | 31 s | Completed |
| 6 | Scheduler | 03:10:00 | 31 s | Completed |

El proceso realiza una espera de 30 segundos para verificar la ejecución remota, el registro de etapas y la programación. El recurso volvió a Idle. El inicio automático del Runtime Resource tras reiniciar Windows quedó pendiente.

## Recorrido para la entrevista

1. Abrir la captura de Control Room. Las filas 4 a 6 identifican al Scheduler como iniciador.
2. Mostrar el [registro de etapas](docs/img/log.webp). La espera empieza a las 02:29:22 y finaliza a las 02:29:52.
3. Explicar el error 1064. La consola arrancaba y el servicio fallaba. Process Monitor mostró que el servicio buscaba Automate.config en una ubicación distinta de la utilizada por la consola.
4. Mostrar el diagnóstico de red. El puerto respondía por la IP privada y fallaba por nombre. Comparar ambas pruebas permitió identificar la interfaz incorrecta.

## Prueba complementaria de pedidos

El ejercicio en Process Studio evaluó cuatro filas de una colección. La referencia de PowerShell usa ocho filas de datos sintéticos para probar validaciones, duplicados y recuperación ante una entrada inválida. Desde la raíz, ejecutar con PowerShell 7.

~~~powershell
./scripts/Referencia.ps1
./scripts/Pruebas.ps1
~~~

La web estática se puede consultar sin conexión abriendo docs/index.html. Las capturas provienen del laboratorio. Para obtener instaladores y objetos de Digital Exchange se requiere el acceso correspondiente del fabricante.
