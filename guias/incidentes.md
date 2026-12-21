# Diagnóstico por síntoma

- [Servicio 1064](#servicio-1064)
- [Timeout en 8199](#timeout-8199)
- [Conflicto de certificado o URL ACL](#reserva-https)
- [Acceso SQL por identidad](#permisos-sql)
- [Recurso Offline](#recurso-offline)
- [Registro de sesión incompleto](#registro-incompleto)
- [Fallo al crear LocalDB](#localdb)
- [Pedidos rechazados](#pedidos)
- [Import y Export en gris](#import-export)
- [El Scheduler no ejecutó](#scheduler)
- [Horario previsto sin sesión registrada](operacion.md#horario)

<a id="servicio-1064"></a>

## 1064 al iniciar Blue Prism Server

SRV-BP01 · Servicios y Visor de eventos

**Evidencia inicial.** La consola arrancaba. El servicio fallaba en OnStart con InvalidValueException y evento .NET 1026.

**Hipótesis.** Permisos SQL insuficientes o configuración distinta entre el arranque interactivo y el servicio.

**Prueba.** En Process Monitor filtré Process Name is BPServerService.exe y Path contains Automate.config. Encontré cinco PATH NOT FOUND en ProgramData. La consola escribía en otra carpeta.

**Intervención.** Respaldé la configuración. Con el servicio detenido copié solo Automate.config a la ruta que intentaba leer y reinicié. Repetí la sincronización al configurar HTTPS.

**Aceptación.** Running y conexión remota válida. La causa de la divergencia de rutas sigue abierta.

[Procedimiento y capturas](implementacion.md#paso-6)

~~~powershell
$consoleConfig = 'C:\%AppData\%\Blue Prism Limited\Automate V3\Automate.config'
$serviceConfig = 'C:\ProgramData\Blue Prism Limited\Automate V3\Automate.config'
foreach ($config in @($consoleConfig, $serviceConfig)) {
    if (Test-Path -LiteralPath $config) {
        Get-Item -LiteralPath $config | Select-Object FullName, Length, LastWriteTime
    } else {
        Write-Output "Ausente: $config"
    }
}
~~~

<a id="timeout-8199"></a>

## WCF agotaba el tiempo en 10 segundos

Windows 11 · PowerShell

**Evidencia inicial.** La conexión por nombre fallaba desde Windows 11.

**Hipótesis.** Nombre resuelto por otra interfaz o listener inaccesible.

**Prueba.** Test-NetConnection al puerto 8199 resolvía SRV-BP01 a 172.30.165.215 por Ethernet. Con 192.168.50.10 y Ethernet 2 devolvía True.

**Intervención.** Dirigir la resolución del nombre a la IP privada. Para un laboratorio aislado se puede usar hosts. Mantener el nombre del certificado en BP-HTTPS.

**Aceptación.** Connection valid e ingreso remoto. Aumentar SendTimeout habría demorado el diagnóstico.

[Procedimiento y capturas](implementacion.md#paso-8)

~~~powershell
Test-NetConnection SRV-BP01 -Port 8199
Test-NetConnection 192.168.50.10 -Port 8199
~~~

| Destino probado | RemoteAddress | SourceAddress | InterfaceAlias | TcpTestSucceeded |
|---|---|---|---|---|
| SRV-BP01 | 172.30.165.215 | 172.30.164.71 | Ethernet | False |
| IP privada | 192.168.50.10 | 192.168.50.20 | Ethernet 2 | True |

<a id="reserva-https"></a>

## Conflicto de URL y certificado ausente

SRV-BP01 · Server Configuration Details

**Evidencia inicial.** Server Services advertía sobre la cuenta y las reservas. La pestaña Details indicaba que faltaba certificado en 8199.

**Hipótesis.** Certificado sin asociar al puerto o reserva asignada a otra identidad.

**Prueba.** Revisé por separado el vínculo del certificado y el permiso de escucha para https://SRV-BP01:8199/bpserver/.

**Intervención.** Asocié el certificado en Certificate y corregí la reserva de esta aplicación en Manage Permissions para svc_blueprism.

**Aceptación.** URL Permissions pasó a verde y el servicio inició. El HTTP 400 del navegador por sí solo no valida la operación WCF.

[Procedimiento y capturas](implementacion.md#paso-7)

<a id="permisos-sql"></a>

## La identidad del servicio no accedía a la base

SRV-BP01 · SSMS

**Evidencia inicial.** La sesión del administrador conectaba. La comprobación de SYSTEM devolvía HAS_DBACCESS = 0.

**Hipótesis.** La sesión administrativa y el servicio podían llegar a SQL con identidades diferentes.

**Prueba.** Separé el inicio de sesión de SQL del usuario en BluePrismLab y revisé roles y EXECUTE sobre dbo.IntIdTableType.

**Intervención.** Asigné permisos a la cuenta dedicada y repetí las comprobaciones bajo esa identidad.

**Aceptación.** Los controles devolvieron 1. El error 1064 persistió hasta resolver la ruta.

[Procedimiento y capturas](implementacion.md#paso-5)

En SSMS, conectado con autorización para suplantar el login del laboratorio, usar la misma ventana para comprobar y restablecer el contexto.

~~~sql
USE [BluePrismLab];
EXECUTE AS LOGIN = N'SRV-BP01\svc_blueprism';
SELECT SUSER_SNAME() AS identidad, HAS_DBACCESS(N'BluePrismLab') AS acceso,
       IS_ROLEMEMBER(N'db_datareader') AS lectura,
       IS_ROLEMEMBER(N'db_datawriter') AS escritura,
       HAS_PERMS_BY_NAME(N'dbo.IntIdTableType', N'TYPE', N'EXECUTE') AS ejecutar_tipo;
SELECT name FROM sys.database_principals
WHERE type = 'R' AND IS_ROLEMEMBER(name) = 1;
REVERT;
~~~

Leer los permisos en el contexto de la cuenta del servicio. Un 1 confirma el control consultado. Comparar los roles de ejecución con los definidos en la base del entorno.

<a id="recurso-offline"></a>

## Online Private y luego Offline

Ambos equipos · Control Room y PowerShell

**Evidencia inicial.** Al cerrar Blue Prism en el servidor desaparecía el recurso.

**Hipótesis.** Podía haber caído el servidor o únicamente el recurso personal.

**Prueba.** BPServerService seguía en sesión 0 y 8199 estaba activo. Faltaban Automate.exe y el listener 8181.

**Intervención.** Inicié Resource PC público con robot01 en una sesión interactiva. Dejé el proceso abierto mediante Hide.

**Aceptación.** Automate en sesión 2, puerto 8181 en escucha e Idle desde Windows 11. El arranque tras cerrar sesión queda pendiente.

[Procedimiento y capturas](implementacion.md#paso-9)

~~~powershell
Get-CimInstance Win32_Service |
    Where-Object DisplayName -eq 'Blue Prism Server' |
    Select-Object DisplayName, State, StartName, StartMode
Get-Process -Name Automate,BPServerService -ErrorAction SilentlyContinue |
    Select-Object Name, Id, SessionId
Get-NetTCPConnection -State Listen |
    Where-Object LocalPort -in 8181,8199 |
    Select-Object LocalAddress, LocalPort, OwningProcess
~~~

<a id="registro-incompleto"></a>

## El log omitía la espera

Windows 11 · Session Log Viewer

**Evidencia inicial.** La sesión 2 terminó en 34 segundos pero solo mostraba Start y End.

**Hipótesis.** La acción podía haberse omitido o haberse ejecutado sin registro de éxito.

**Prueba.** La acción tenía Stage logging en Errors only.

**Intervención.** Habilité el registro de esa etapa, guardé y repetí el proceso sin parámetros sensibles.

**Aceptación.** La sesión 3 incluyó Esperar 30 segundos y finalizó a las 02:29:52.

[Procedimiento y capturas](implementacion.md#paso-10)

<a id="localdb"></a>

## Falta VCRUNTIME140_1.dll y LocalDB falla

SRV-BP01 · Evaluation y errorlog de LocalDB

**Evidencia inicial.** El asistente se detenía en Building database. Después apareció el error 50 de LocalDB.

**Hipótesis.** Fallo de la instancia existente o del motor LocalDB en general.

**Prueba.** Separé el requisito Visual C++ de los errores SQL 17204, 5120 y 945. El registro apuntaba a archivos de model y msdb en una ruta inexistente. Una instancia limpia BPTest inició.

**Intervención.** Revisé el redistribuible Visual C++ y recuperé el entorno de prueba desde un estado inicial. Reinstalé y verifiqué el acceso.

**Aceptación.** La conexión funcionó. No se aisló una causa única. Preservar datos antes de reconstruir una instancia.

[Procedimiento y capturas](implementacion.md#paso-2)

<a id="pedidos"></a>

## Se rechazaban los cuatro pedidos

Process Studio · colección Pedidos

**Evidencia inicial.** El bucle recorría la colección pero nunca tomaba la rama válida.

**Hipótesis.** La decisión podía usar una variable fija en lugar de la fila recorrida.

**Prueba.** La decisión evaluaba [Cantidad] > 0 con un valor fijo de −3 en cada vuelta.

**Intervención.** Cambié la expresión a [Pedidos.Cantidad] > 0 para evaluar la fila actual.

**Aceptación.** Dos cantidades positivas aceptadas y dos rechazadas. Esta prueba fue independiente del Scheduler.

[Procedimiento y capturas](implementacion.md#paso-3)

<a id="import-export"></a>

## Import y Export deshabilitados

Windows 11 · menú File

**Evidencia inicial.** Las opciones aparecían en gris con la cuenta de ejecución.

**Hipótesis.** Diferencia de permisos entre el usuario de operación y el de administración.

**Prueba.** Comparé los menús en el mismo entorno con admin y robot01.

**Intervención.** Usé la cuenta autorizada para importar. Mantuve separado el rol del robot.

**Aceptación.** Los menús quedaron disponibles. El proceso importado de pedidos no se validó y la prueba final se construyó desde cero.

[Procedimiento y capturas](implementacion.md#paso-3)

<a id="scheduler"></a>

## No aparecía la nueva programación

Windows 11 · Control y System

**Evidencia inicial.** El entorno tenía Scheduler activo y el usuario contaba con permisos.

**Hipótesis.** Permiso, activación o selección del nodo equivocado. El síntoma observado fue la dificultad para crear el horario.

**Prueba.** Distinguí el nodo Scheduler de su carpeta Schedules y revisé la tarea inicial.

**Intervención.** Creé el horario en Schedules, vinculé proceso y recurso, elegí minutos en lugar de horas y guardé.

**Aceptación.** Tres horarios previstos y tres sesiones completadas. No se confirmó un problema de licencia.

[Procedimiento y capturas](implementacion.md#paso-11)

Para investigar una ejecución ausente, consultar el [procedimiento de operación](operacion.md#horario). En el laboratorio las tres ejecuciones sí se registraron.
