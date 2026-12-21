# Operación del laboratorio

| Control | Qué demuestra | Qué verificar después |
|---|---|---|
| Servicio Running | Windows inició el proceso de servicio | Extremo y puerto |
| TCP 8199 accesible | Se establece TCP por la dirección elegida | WCF y certificado |
| Connection valid | La prueba del perfil del cliente tuvo éxito | Ingreso y recurso |
| Recurso Idle | El recurso está disponible para recibir trabajo | Crear e iniciar una sesión |
| Sesión Completed | Esa ejecución llegó a su fin | Iniciador, horario y detalle de etapas |

## Comprobar después de reiniciar

1. En SRV-BP01 abrir services.msc. Comprobar SQL Server (SQLEXPRESS) y Blue Prism Server. En mi entorno el inicio diferido tomó aproximadamente tres minutos.
2. Consultar desde PowerShell del servidor la cuenta de servicio y los listeners. Si falta 8199, seguir el [diagnóstico del servicio](incidentes.md#servicio-1064). Si falta 8181, revisar el [recurso de ejecución](implementacion.md#paso-9).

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

3. Desde Windows 11 probar el puerto por nombre y por IP. Interpretar la diferencia de interfaz antes de modificar el firewall.

~~~powershell
Test-NetConnection SRV-BP01 -Port 8199
Test-NetConnection 192.168.50.10 -Port 8199
~~~

| Destino probado | RemoteAddress | SourceAddress | InterfaceAlias | TcpTestSucceeded |
|---|---|---|---|---|
| SRV-BP01 | 172.30.165.215 | 172.30.164.71 | Ethernet | False |
| IP privada | 192.168.50.10 | 192.168.50.20 | Ethernet 2 | True |

4. En Windows 11 seleccionar BP-HTTPS, Test Connection e ingresar a Control Room. Esperar Idle en SRV-BP01. El arranque automático del recurso público sigue pendiente.

## Ejecutar un proceso publicado

1. Ingresar al cliente Windows 11 con permisos de Control Room. Confirmar el entorno y SRV-BP01 en Idle.
2. En Control seleccionar BP - Infrastructure Health Check y arrastrarlo sobre el recurso. Revisar el nombre del proceso y el recurso en la sesión creada.
3. Usar Start Selected Sessions. Registrar el ID y comprobar Running y luego Completed.
4. Abrir Session Log Viewer. Verificar Start, Esperar 30 segundos y End. Comparar sus horas. Ante una acción ausente consultar [registro incompleto](incidentes.md#registro-incompleto).

<a id="horario"></a>

## Investigar un horario previsto sin sesión

Procedimiento de consulta. En mi prueba las tres sesiones llegaron a Completed.

1. Desde Windows 11 revisar Control → Scheduler → Timetables → Today & Tomorrow. Si falta el horario, revisar fecha, zona horaria, intervalo en minutos, expiración y Apply Changes.
2. Si figura, revisar el entorno en System → System → Scheduler y el perfil Default del servidor. Verificar la tarea inicial y la asignación del proceso al recurso en Scheduled Sessions.
3. En Reports → Recent Activity revisar el resultado del horario. Si hay intento, correlacionar la hora con Session Management. Revisar filtros de fecha y el iniciador [Scheduler]. Para interpretar el informe, consultar la [referencia oficial de Reports, versión 7.4](https://documentation.blueprism.com/bp-7-4/en-us/helpReportsUI.htm).
4. Comprobar disponibilidad del recurso en la ventana programada. Si está Offline, seguir el incidente del puerto 8181. Si existe una sesión terminada con error, abrir su log y registrar la última etapa y su resultado antes de reintentar.
5. Para repetir sin duplicar ejecuciones, revisar primero si ya existe una sesión creada o pendiente. Programar una ventana futura acotada y comprobar una nueva sesión iniciada por [Scheduler].
