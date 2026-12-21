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

## Implementación paso a paso

## 1. Preparar las dos máquinas en Hyper-V

**Dónde trabajamos:** Host Hyper-V

Creamos dos VM de generación 2 con 4 vCPU y 8 GB de RAM por equipo. Instalamos Windows Server 2022 en SRV-BP01 y Windows 11 en el cliente. Movimos sus discos virtuales a C: después de observar lentitud y comprobamos que ambas máquinas arrancaran.

Conectamos las dos VM al switch privado BP-LAB-PRIVADO. Asignamos 192.168.50.10 al servidor y 192.168.50.20 al cliente, sin puerta de enlace en esa interfaz. El Default Switch proporcionaba salida a Internet.

**Comprobación.** El cliente alcanzó al servidor por la red privada. Más adelante comprobamos el puerto de la aplicación por separado.

## 2. Instalar Blue Prism Evaluation y recuperar LocalDB

**Dónde trabajamos:** Windows Server 2022

Ejecutamos BluePrismEvaluation7.6.0.msi. En Advanced install seleccionamos Blue Prism, revisamos el directorio de instalación y completamos el asistente. En el primer inicio, Evaluation solicitó crear la contraseña de admin y preparar una base local.

Apareció un error por VCRUNTIME140_1.dll. Revisamos el requisito de Visual C++ y después investigamos un segundo fallo en Building database. LocalDB devolvía error 50. En el registro de SQL aparecían 17204, 5120 y 945, con archivos de model y msdb en una ruta inexistente. Una instancia de prueba llamada BPTest logró iniciar.

**Comprobación.** Recuperamos el servidor desde un estado inicial y repetimos la instalación. Pudimos ingresar como admin y ver el recurso en Control Room. La causa exacta del daño inicial quedó abierta.

<details><summary>Directorio de instalación del producto.</summary>

![Directorio de instalación del producto.](docs/img/directorio.webp)

</details>

<details><summary>El primer inicio de Evaluation ofrece crear la base local.</summary>

![El primer inicio de Evaluation ofrece crear la base local.](docs/img/localdb.webp)

</details>

<details><summary>El fallo apareció durante Building database.</summary>

![El fallo apareció durante Building database.](docs/img/building.webp)

</details>

## 3. Validar pedidos en Process Studio

**Dónde trabajamos:** Entorno inicial con LocalDB

Creamos BP - Procesamiento de Pedidos con datos de cantidad y precio. Probamos el cálculo de importe y después cargamos una colección Pedidos con cuatro filas. Conectamos un Loop y una decisión para evaluar cada cantidad.

Las cuatro filas entraban en la rama de rechazo. Al inspeccionar la expresión vimos que [Cantidad] apuntaba a un dato individual con valor −3. Cambiamos la condición a [Pedidos.Cantidad] > 0 y recorrimos otra vez la colección.

**Comprobación.** Dos filas pasaron la validación y dos fueron rechazadas. Exportamos el proceso a .bpprocess. Al importarlo en el nuevo entorno observamos problemas y construimos una prueba independiente para Control Room.

## 4. Instalar SQL Server Express y crear BluePrismLab

**Dónde trabajamos:** SRV-BP01 · SQL Server 2022

Abrimos el instalador de SQL Server 2022 Express, iniciamos una instalación independiente y seleccionamos Database Engine Services. Configuramos la instancia con nombre SQLEXPRESS, elegimos autenticación de Windows y completamos la instalación del motor.

Primero probamos SRV-BP01\SQLEXPRESS en SQL Server Management Studio. Luego abrimos Connection Configuration en Blue Prism, creamos BP-SQL-EXPRESS con autenticación Windows, indicamos la instancia y BluePrismLab, y usamos Create Database para inicializar el esquema.

**Comprobación.** Probamos la conexión e ingresamos al nuevo entorno. BluePrismLab quedó como base del Application Server. Los datos del ejercicio anterior permanecieron en LocalDB.

<details><summary>Instalador de SQL Server 2022 Express.</summary>

![Instalador de SQL Server 2022 Express.](docs/img/sql-express.webp)

</details>

<details><summary>Selección de Database Engine Services.</summary>

![Selección de Database Engine Services.](docs/img/motor.webp)

</details>

<details><summary>Asignación del nombre SQLEXPRESS.</summary>

![Asignación del nombre SQLEXPRESS.](docs/img/instancia.webp)

</details>

<details><summary>Configuración de autenticación del motor.</summary>

![Configuración de autenticación del motor.](docs/img/autenticacion.webp)

</details>

<details><summary>Resultado del asistente de instalación.</summary>

![Resultado del asistente de instalación.](docs/img/sql-completo.webp)

</details>

<details><summary>Comprobación de la instancia desde SSMS.</summary>

![Comprobación de la instancia desde SSMS.](docs/img/ssms.webp)

</details>

<details><summary>Creación de BluePrismLab desde la conexión BP-SQL-EXPRESS.</summary>

![Creación de BluePrismLab desde la conexión BP-SQL-EXPRESS.](docs/img/base.webp)

</details>

## 5. Configurar el Application Server y su cuenta de servicio

**Dónde trabajamos:** SRV-BP01 · BPServer y servicios de Windows

Abrimos BPServer, editamos el perfil Default y seleccionamos BP-SQL-EXPRESS como Database Connection. Probamos el inicio interactivo antes de configurar el arranque del servicio Blue Prism Server, cuyo ejecutable es BPServerService.exe.

Creamos la cuenta local SRV-BP01\svc_blueprism, configuramos el inicio como servicio y su acceso a BluePrismLab. Revisamos lectura, escritura, ejecución de procedimientos y el permiso EXECUTE sobre el tipo dbo.IntIdTableType. En las propiedades del servicio comprobamos la identidad y el inicio automático diferido.

**Comprobación.** BPServer inició de forma interactiva. Al iniciar el servicio desde Windows apareció el error 1064, que investigamos en el paso siguiente.

<details><summary>Perfil Default en Blue Prism Server Configuration.</summary>

![Perfil Default en Blue Prism Server Configuration.](docs/img/perfil.webp)

</details>

<details><summary>Selección de dbo.IntIdTableType durante la revisión de permisos SQL.</summary>

![Selección de dbo.IntIdTableType durante la revisión de permisos SQL.](docs/img/tipo.webp)

</details>

## 6. Resolver el error 1064 al iniciar el servicio

**Dónde trabajamos:** SRV-BP01 · Application log y Process Monitor

Windows registró .NET Runtime 1026 con InvalidValueException en OnStart. Aunque las comprobaciones de permisos SQL devolvían 1, el servicio continuaba fallando. En Process Monitor filtramos Process Name is BPServerService.exe y Path contains Automate.config.

El servicio buscaba C:\ProgramData\Blue Prism Limited\Automate V3\Automate.config y recibía PATH NOT FOUND. La consola había guardado el archivo en la ruta literal C:\%AppData\%\Blue Prism Limited\Automate V3\Automate.config. Respaldamos la configuración y copiamos el archivo válido a la ubicación que leía el servicio.

**Comprobación.** Blue Prism Server inició. Retiramos svc_blueprism de Administradores locales. Tras reiniciar el servidor, SQL y Blue Prism aparecieron en Running al cabo de unos tres minutos. En los cambios posteriores de HTTPS volvimos a comprobar la copia efectiva.

<details><summary>Ubicación observada al inspeccionar Automate.config.</summary>

![Ubicación observada al inspeccionar Automate.config.](docs/img/ruta.webp)

</details>

<details><summary>Servicio Blue Prism Server iniciado con arranque diferido.</summary>

![Servicio Blue Prism Server iniciado con arranque diferido.](docs/img/servicio.webp)

</details>

## 7. Asociar el certificado HTTPS y autorizar la escucha

**Dónde trabajamos:** SRV-BP01 · perfil Default

En Details configuramos WCF: SOAP with Transport Encryption, host SRV-BP01 y puerto 8199. Creamos un certificado autofirmado para ese nombre. En Certificate asociamos el certificado al extremo SRV-BP01:8199 y exportamos la parte pública para el cliente.

En Server Services vimos un conflicto de reservas y una advertencia sobre svc_blueprism. Usamos Manage Permissions para corregir el permiso de escucha sobre https://SRV-BP01:8199/bpserver/. Guardamos el perfil y comprobamos el arranque del servicio con la configuración actualizada.

**Comprobación.** Certificate mostró el vínculo y URL Permissions pasó a verde. La prueba desde Windows 11 permitió verificar el canal completo.

<details><summary>Estado inicial después de elegir el transporte HTTPS.</summary>

![Estado inicial después de elegir el transporte HTTPS.](docs/img/wcf.webp)

</details>

<details><summary>Certificado asociado al extremo del servidor.</summary>

![Certificado asociado al extremo del servidor.](docs/img/certificado.webp)

</details>

<details><summary>Advertencias antes de ajustar la reserva.</summary>

![Advertencias antes de ajustar la reserva.](docs/img/conflicto.webp)

</details>

<details><summary>Marca verde después de corregir el permiso.</summary>

![Marca verde después de corregir el permiso.](docs/img/reserva.webp)

</details>

## 8. Instalar Blue Prism en Windows 11 y conectar el cliente

**Dónde trabajamos:** Windows 11 · 192.168.50.20

Copiamos el MSI al escritorio de Windows 11. En Advanced install elegimos el componente Blue Prism. Evaluation mostró nuevamente el asistente de contraseña y base local. Desde Connection Configuration seleccionamos una conexión nueva de tipo Blue Prism Server, le dimos el nombre BP-HTTPS e indicamos SRV-BP01, puerto 8199 y el mismo modo WCF que en el servidor. Instalamos la parte pública del certificado en el cliente.

La primera conexión agotaba el tiempo tras unos diez segundos. Test-NetConnection SRV-BP01 -Port 8199 resolvía a 172.30.165.215 por Ethernet y daba False. Test-NetConnection 192.168.50.10 -Port 8199 usaba Ethernet 2 desde 192.168.50.20 y daba True. Esto permitió localizar el problema en la resolución del nombre hacia la red privada.

**Comprobación.** Con el nombre apuntando a la dirección correcta, Test Connection devolvió Connection valid. Ingresamos desde Windows 11 y Control Room indicó Connected via application server: SRV-BP01.

<details><summary>Componente Blue Prism en Advanced install. La función de cliente se configura al crear BP-HTTPS.</summary>

![Componente Blue Prism en Advanced install. La función de cliente se configura al crear BP-HTTPS.](docs/img/instalacion.webp)

</details>

## 9. Iniciar un Runtime Resource público

**Dónde trabajamos:** SRV-BP01 · verificación desde Windows 11

El recurso personal figuraba Online Private y pasaba a Offline al cerrar el cliente del servidor. BPServerService seguía activo en la sesión 0 y el puerto 8199 permanecía en escucha. En cambio, Automate.exe y el listener 8181 desaparecían.

Creamos el usuario nativo robot01 con el rol Runtime Resources. En la sesión interactiva del servidor iniciamos Automate.exe con /resourcepc, /public, puerto 8181, conexión BP-HTTPS y las credenciales del robot. Dejamos la ventana Resource PC abierta mediante Hide.

**Comprobación.** Vimos Listener started, Automate.exe en la sesión 2 y SRV-BP01 en Idle desde Windows 11. El inicio automático del recurso después de cerrar sesión o reiniciar quedó pendiente.

<details><summary>Resource PC confirma el inicio del listener en 8181.</summary>

![Resource PC confirma el inicio del listener en 8181.](docs/img/runtime.webp)

</details>

## 10. Publicar un proceso y ejecutarlo desde Control Room

**Dónde trabajamos:** Windows 11 · ejecución en SRV-BP01

Creamos BP - Infrastructure Health Check en Process Studio. Importamos la utilidad de Digital Exchange, conectamos Start, la acción Esperar 30 segundos y End. En Process Information marcamos Publish as Enterprise process to Control Room, validamos y guardamos.

Desde el cliente asignamos el proceso a SRV-BP01 e iniciamos la sesión. La sesión 2 pasó de Running a Completed en 34 segundos. El log mostraba Start y End porque la acción tenía Stage logging en Errors only. Habilitamos el registro de la etapa y repetimos la prueba.

**Comprobación.** En la sesión 3, Start y Esperar 30 segundos figuran a las 02:29:22. End figura a las 02:29:52. Esta prueba comprueba la ejecución remota y el registro de etapas.

<details><summary>Session Log Viewer de la segunda prueba manual.</summary>

![Session Log Viewer de la segunda prueba manual.](docs/img/log.webp)

</details>

## 11. Programar tres ejecuciones y comprobar sus resultados

**Dónde trabajamos:** Scheduler · 21 de diciembre de 2026, Buenos Aires

Verificamos Activate the scheduler for this environment. En Control, Scheduler, Schedules creamos BP - Health Check Automatico con la tarea inicial TASK - Health Check. Asignamos el proceso a SRV-BP01 en Scheduled Sessions.

Elegimos un intervalo de cinco minutos desde las 03:00, con expiración a las 03:12. Guardamos mediante Apply Changes y revisamos Today & Tomorrow. Figuraban las ejecuciones de las 03:00, 03:05 y 03:10.

**Comprobación.** Session Management registró las sesiones 4, 5 y 6 con iniciador [Scheduler]. Las tres terminaron en Completed a los 31 segundos y el recurso volvió a Idle.

<details><summary>Control Room muestra el iniciador, las horas de inicio y fin y el estado de cada sesión.</summary>

![Control Room muestra el iniciador, las horas de inicio y fin y el estado de cada sesión.](docs/img/sesiones.webp)

</details>

## 12. Publicar la documentación y comprobar la web

**Dónde trabajamos:** GitHub · GitHub Pages

Reunimos las capturas de instalación, configuración y operación. Documentamos los incidentes y los comandos de comprobación en el repositorio blue-prism-infrastructure-lab.

Publicamos la web estática desde la rama main y la carpeta docs. Verificamos la portada, los estilos y las imágenes desde la URL pública.

**Comprobación.** El caso puede recorrerse desde el README o desde GitHub Pages. Las sesiones manuales y programadas quedan identificadas por sus registros.

## Material complementario

[Diagnóstico de incidentes](guias/incidentes.md) · [Comandos de operación](guias/operacion.md) · [Validación de pedidos en PowerShell](scripts/Pruebas.ps1)
