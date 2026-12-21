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

## Localizar un problema

- [Servicio 1064](guias/incidentes.md#servicio-1064)
- [Timeout en 8199](guias/incidentes.md#timeout-8199)
- [Conflicto de certificado o URL ACL](guias/incidentes.md#reserva-https)
- [Acceso SQL por identidad](guias/incidentes.md#permisos-sql)
- [Recurso Offline](guias/incidentes.md#recurso-offline)
- [Registro de sesión incompleto](guias/incidentes.md#registro-incompleto)
- [Fallo al crear LocalDB](guias/incidentes.md#localdb)
- [Pedidos rechazados](guias/incidentes.md#pedidos)
- [Import y Export en gris](guias/incidentes.md#import-export)
- [El Scheduler no ejecutó](guias/incidentes.md#scheduler)

## Reconstruir el laboratorio

1. [Preparar las dos máquinas en Hyper-V](guias/implementacion.md#paso-1)
2. [Instalar Blue Prism Evaluation y recuperar LocalDB](guias/implementacion.md#paso-2)
3. [Validar pedidos en Process Studio](guias/implementacion.md#paso-3)
4. [Instalar SQL Server Express y crear BluePrismLab](guias/implementacion.md#paso-4)
5. [Configurar el Application Server y su cuenta de servicio](guias/implementacion.md#paso-5)
6. [Resolver el error 1064 al iniciar el servicio](guias/implementacion.md#paso-6)
7. [Asociar el certificado HTTPS y autorizar la escucha](guias/implementacion.md#paso-7)
8. [Instalar Blue Prism en Windows 11 y conectar el cliente](guias/implementacion.md#paso-8)
9. [Iniciar un Runtime Resource público](guias/implementacion.md#paso-9)
10. [Publicar un proceso y ejecutarlo desde Control Room](guias/implementacion.md#paso-10)
11. [Programar tres ejecuciones y comprobar sus resultados](guias/implementacion.md#paso-11)
12. [Publicar la documentación y comprobar la web](guias/implementacion.md#paso-12)

## Operar el entorno

[Comprobaciones después de reiniciar, ejecución manual y revisión de horarios](guias/operacion.md). Los ejemplos de PowerShell y el CSV ilustran el tratamiento de ocho filas de prueba. El proceso de Studio se verificó con una colección manual de cuatro filas.
