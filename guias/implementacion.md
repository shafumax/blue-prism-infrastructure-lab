# Implementación de Blue Prism 7.6

Estas instrucciones reproducen un laboratorio en grupo de trabajo. Cada etapa identifica el equipo, la acción y el resultado observado. [Operación diaria](operacion.md) · [Buscar un síntoma](incidentes.md)

<a id="paso-1"></a>

## 1. Preparar las dos máquinas en Hyper-V

**Equipo y herramienta** · Host Hyper-V

1. En Hyper-V Manager, preparar VM-BLUEPRISM-SERVER y VM-BLUEPRISM-CLIENT de generación 2, con 4 vCPU y 8 GB por equipo. Crear un VHDX independiente para cada VM e instalar Windows Server 2022 y Windows 11 respectivamente.
2. En Virtual Switch Manager, crear BP-LAB-PRIVADO de tipo Private. Conectar una interfaz de cada VM al switch privado y usar Default Switch en la segunda interfaz para Internet.
3. En la interfaz privada configurar 192.168.50.10/24 en SRV-BP01 y 192.168.50.20/24 en el cliente. Dejar el gateway de esa interfaz vacío. Si hay que mover discos, usar Move → Move the virtual machine’s storage y verificar los discos asociados antes y después, incluidos los diferenciales.

**Resultado observado.** Usé la red privada para el tráfico entre las VM. Observé lentitud en el almacenamiento y trasladé los discos del laboratorio a C:. El tamaño de 80 GiB registrado para la VM inicial no acredita la capacidad final de ambos discos.

Control Room (Windows 11) → WCF/HTTPS 8199 → Application Server. El servidor guarda el estado en SQL Express y coordina el Runtime Resource, que escucha en 8181. SQL, Scheduler y el recurso comparten SRV-BP01.

<a id="paso-2"></a>

## 2. Instalar Blue Prism Evaluation y recuperar LocalDB

**Equipo y herramienta** · Windows Server 2022

1. En SRV-BP01, ejecutar BluePrismEvaluation7.6.0.msi. En Advanced install seleccionar Blue Prism, revisar Install location y completar la instalación. Las extensiones son componentes opcionales.
2. Abrir Blue Prism. En Create your password, establecer la clave de admin. En Install database, continuar con la creación de la base de Evaluation.
3. Si Building database falla, guardar el mensaje y el errorlog de la instancia. Comprobar la dependencia Visual C++ y la ruta de los archivos que intenta abrir SQL. Antes de reconstruir el entorno, preservar las bases y sus registros. Ver el caso LocalDB en el índice de incidentes.

**Resultado observado.** Vi el error de VCRUNTIME140_1.dll y después el error 50 de LocalDB. El registro mostró 17204, 5120 y 945 con rutas inexistentes para model y msdb. BPTest inició. Respaldé los archivos disponibles, recuperé el servidor desde un estado inicial, reinstalé y pude ingresar. La causa original quedó sin aislar.

<details><summary>Directorio de instalación del producto.</summary>

[![Directorio de instalación del producto.](../docs/img/directorio.webp)](../docs/img/directorio.webp)

</details>

<details><summary>El primer inicio de Evaluation ofrece crear la base local.</summary>

[![El primer inicio de Evaluation ofrece crear la base local.](../docs/img/localdb.webp)](../docs/img/localdb.webp)

</details>

<details><summary>El fallo apareció durante Building database.</summary>

[![El fallo apareció durante Building database.](../docs/img/building.webp)](../docs/img/building.webp)

</details>

<a id="paso-3"></a>

## 3. Validar pedidos en Process Studio

**Equipo y herramienta** · Entorno inicial con LocalDB

1. En Studio crear BP - Procesamiento de Pedidos y una colección Pedidos con producto, cantidad, precio, total y estado. Cargar cuatro filas de prueba.
2. Insertar Loop Start y Loop End sobre Pedidos. Dentro del bucle evaluar [Pedidos.Cantidad] > 0. En la rama válida calcular cantidad por precio y marcar aprobado. En la otra asignar total 0 y estado rechazado.
3. Ejecutar desde Start. Antes de Reset, abrir la colección y revisar Current Values fila por fila. Para exportar, usar la cuenta de Blue Prism con permiso de exportación.

**Resultado observado.** En Current Values encontré cantidades 3, −4, 100 y 0. Todas se rechazaban porque [Cantidad] conservaba −3. Corregí la decisión para leer la fila actual. Confirmé Cemento 22.500 y Ladrillo 20.000 aprobados, Arena y Cal rechazados con total 0. La suma de referencia fue 42.500. Exporté el proceso. Tras observar problemas con su importación en el entorno nuevo, creé otro proceso para la prueba remota.

<a id="paso-4"></a>

## 4. Instalar SQL Server Express y crear BluePrismLab

**Equipo y herramienta** · SRV-BP01 · SQL Server 2022

1. En el servidor iniciar SQL Server 2022 Express Setup. Elegir una instalación independiente, seleccionar Database Engine Services y definir la instancia con nombre SQLEXPRESS.
2. En Database Engine Configuration elegir autenticación de Windows, designar el administrador de SQL del laboratorio y finalizar. En SSMS conectar por Windows Authentication a SRV-BP01\SQLEXPRESS.
3. Desde la pantalla de ingreso de Blue Prism abrir Configure connection → New Connection. Nombrarla BP-SQL-EXPRESS, seleccionar SQL Server con autenticación Windows e indicar la instancia y BluePrismLab. Comprobar el destino antes de usar Create Database.
4. Al terminar, usar Test Connection y completar el primer ingreso y la activación que corresponda al entorno. Conservar el perfil previo para regresar a LocalDB.

**Resultado observado.** Conecté SSMS a la instancia y creé BluePrismLab como una base nueva. El ejercicio inicial quedó en LocalDB. El perfil BP-SQL-EXPRESS se convirtió en la conexión de datos del Application Server.

<details><summary>Instalador de SQL Server 2022 Express.</summary>

[![Instalador de SQL Server 2022 Express.](../docs/img/sql-express.webp)](../docs/img/sql-express.webp)

</details>

<details><summary>Selección de Database Engine Services.</summary>

[![Selección de Database Engine Services.](../docs/img/motor.webp)](../docs/img/motor.webp)

</details>

<details><summary>Asignación del nombre SQLEXPRESS.</summary>

[![Asignación del nombre SQLEXPRESS.](../docs/img/instancia.webp)](../docs/img/instancia.webp)

</details>

<details><summary>Configuración de autenticación del motor.</summary>

[![Configuración de autenticación del motor.](../docs/img/autenticacion.webp)](../docs/img/autenticacion.webp)

</details>

<details><summary>Resultado del asistente de instalación.</summary>

[![Resultado del asistente de instalación.](../docs/img/sql-completo.webp)](../docs/img/sql-completo.webp)

</details>

<details><summary>Comprobación de la instancia desde SSMS.</summary>

[![Comprobación de la instancia desde SSMS.](../docs/img/ssms.webp)](../docs/img/ssms.webp)

</details>

<details><summary>Creación de BluePrismLab desde la conexión BP-SQL-EXPRESS.</summary>

[![Creación de BluePrismLab desde la conexión BP-SQL-EXPRESS.](../docs/img/base.webp)](../docs/img/base.webp)

</details>

<a id="paso-5"></a>

## 5. Configurar el Application Server y su cuenta de servicio

**Equipo y herramienta** · SRV-BP01 · BPServer y servicios de Windows

1. En BPServer.exe seleccionar el perfil Default → Edit → Details. En Database Connection elegir BP-SQL-EXPRESS. Guardar y probar Start de forma interactiva. Cerrar esa instancia antes de levantar el servicio con el mismo extremo.
2. En el servidor preparar la cuenta local svc_blueprism. En SSMS crear el login Windows y mapear su usuario a BluePrismLab. Revisar roles de lectura/escritura y ejecución de procedimientos de Blue Prism, incluido EXECUTE sobre TYPE::dbo.IntIdTableType.
3. En services.msc → Blue Prism Server → Properties revisar el ejecutable BPServerService.exe, Log On y el derecho Log on as a service. Configurar .\svc_blueprism y Automatic (Delayed Start). Registrar cuenta y modo previos antes del cambio.

**Resultado observado.** Con el perfil interactivo vi Server startup sequence complete. Después de iniciar sesión con el perfil local de prueba, el contador Connections pasó a 1. La cuenta original LocalSystem tenía HAS_DBACCESS = 0. Configuré el usuario SQL de la cuenta dedicada y verifiqué sus permisos. El arranque como servicio siguió fallando con 1064.

| Identidad | Ámbito | Función |
|---|---|---|
| svc_blueprism | Windows y SQL | Servicio Windows y acceso a BluePrismLab |
| admin | Blue Prism | Configuración, Studio e importación |
| robot01 | Blue Prism | Autenticación del Runtime Resource público |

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

<details><summary>Perfil Default en Blue Prism Server Configuration.</summary>

[![Perfil Default en Blue Prism Server Configuration.](../docs/img/perfil.webp)](../docs/img/perfil.webp)

</details>

<details><summary>Selección de dbo.IntIdTableType durante la revisión de permisos SQL.</summary>

[![Selección de dbo.IntIdTableType durante la revisión de permisos SQL.](../docs/img/tipo.webp)](../docs/img/tipo.webp)

</details>

<a id="paso-6"></a>

## 6. Resolver el error 1064 al iniciar el servicio

**Equipo y herramienta** · SRV-BP01 · Application log y Process Monitor

1. En Event Viewer → Windows Logs → Application correlacionar el intento de inicio con el evento 1026, InvalidValueException en OnStart. Registrar hora, identidad y perfil.
2. En Process Monitor abrir Filter. Agregar Process Name | is | BPServerService.exe | Include y Path | contains | Automate.config | Include. Limpiar la captura, iniciar la captura, intentar Start una vez y detenerla. Revisar Path y Result.
3. Comparar el archivo buscado con el modificado al guardar el perfil. Con el servicio detenido, respaldar la versión de origen y, si existe, la de destino con sus permisos. Crear el directorio esperado si falta y copiar únicamente Automate.config.
4. Iniciar desde services.msc, comprobar Running y probar la conexión. Si hay que revertir, detener el servicio y restituir la copia previa del destino con sus permisos. Si antes no había archivo, retirar únicamente la copia agregada. Conservar los respaldos fuera del repositorio.

**Resultado observado.** Registré cinco PATH NOT FOUND en C:\ProgramData\Blue Prism Limited\Automate V3\Automate.config. La consola guardaba en la ruta literal C:\%AppData\%\Blue Prism Limited\Automate V3\Automate.config. Tras respaldar y copiar el archivo, el servicio inició. Retiré svc_blueprism de Administradores locales. Después del reinicio vi SQL y Blue Prism en Running tras unos tres minutos. Al guardar HTTPS volvió a cambiar la copia literal. La causa de esa divergencia quedó abierta. El error 740 de runas correspondió al intento de elevación interactiva.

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

<details><summary>Ubicación observada al inspeccionar Automate.config.</summary>

[![Ubicación observada al inspeccionar Automate.config.](../docs/img/ruta.webp)](../docs/img/ruta.webp)

</details>

<details><summary>Servicio Blue Prism Server iniciado con arranque diferido.</summary>

[![Servicio Blue Prism Server iniciado con arranque diferido.](../docs/img/servicio.webp)](../docs/img/servicio.webp)

</details>

<a id="paso-7"></a>

## 7. Asociar el certificado HTTPS y autorizar la escucha

**Equipo y herramienta** · SRV-BP01 · perfil Default

1. En SRV-BP01, con el servicio detenido y el perfil respaldado, configurar Details → Connection Mode → WCF: SOAP with Transport Encryption, Host Name SRV-BP01 y Port 8199.
2. Preparar un certificado de servidor para SRV-BP01 en el almacén personal del equipo, con clave privada disponible en el servidor. En Certificate → New asociarlo al extremo SRV-BP01:8199. Comprobar nombre, vigencia y almacén My. Exportar solo el certificado público .cer.
3. En Server Services → Manage Permissions revisar la reserva de https://SRV-BP01:8199/bpserver/ para svc_blueprism. Registrar las asociaciones previas, resolver el conflicto del extremo del laboratorio y verificar la marca verde. Guardar el perfil, verificar la copia que lee el servicio y reiniciar. Para revertir restituir perfil, asociación y reserva anteriores.

**Resultado observado.** Verifiqué el vínculo con CN=SRV-BP01 en Certificate. En Server Services observé las advertencias y luego la marca verde de URL Permissions. Comprobé el arranque del servicio después de guardar.

<details><summary>Estado inicial después de elegir el transporte HTTPS.</summary>

[![Estado inicial después de elegir el transporte HTTPS.](../docs/img/wcf.webp)](../docs/img/wcf.webp)

</details>

<details><summary>Certificado asociado al extremo del servidor.</summary>

[![Certificado asociado al extremo del servidor.](../docs/img/certificado.webp)](../docs/img/certificado.webp)

</details>

<details><summary>Advertencias antes de ajustar la reserva.</summary>

[![Advertencias antes de ajustar la reserva.](../docs/img/conflicto.webp)](../docs/img/conflicto.webp)

</details>

<details><summary>Marca verde después de corregir el permiso.</summary>

[![Marca verde después de corregir el permiso.](../docs/img/reserva.webp)](../docs/img/reserva.webp)

</details>

<a id="paso-8"></a>

## 8. Instalar Blue Prism en Windows 11 y conectar el cliente

**Equipo y herramienta** · Windows 11 · 192.168.50.20

1. En Windows 11 ejecutar el MSI y seleccionar Blue Prism en Advanced install. Evaluation mostró el asistente de contraseña y base local. Abrir Connection Configuration desde la pantalla de ingreso.
2. Importar el .cer público en Windows 11 y comprobar la cadena para SRV-BP01. Para reproducir la confianza del certificado autofirmado en todo el equipo, revisar certlm.msc → Trusted Root Certification Authorities → Certificates. Verificar la huella con la del servidor antes de confiar.
3. Crear BP-HTTPS de tipo Blue Prism Server, con SRV-BP01, 8199 y WCF: SOAP with Transport Encryption. Probar primero el puerto por nombre y por IP y luego Test Connection por el nombre del certificado.
4. Elegir BP-HTTPS al ingresar como admin. Abrir Control y comprobar Connected via application server: SRV-BP01. Para revertir una prueba de resolución restaurar el registro DNS o la entrada hosts previa.

**Resultado observado.** Instalé el certificado público en Windows 11. La evidencia conservada confirma la instalación y la conexión, pero no identifica el almacén exacto elegido en el cliente. El nombre resolvía inicialmente a la interfaz equivocada. Pude ingresar mediante BP-HTTPS después de corregir el acceso por nombre. El mecanismo final de resolución quedó sin registrar.

~~~powershell
Test-NetConnection SRV-BP01 -Port 8199
Test-NetConnection 192.168.50.10 -Port 8199
~~~

| Destino probado | RemoteAddress | SourceAddress | InterfaceAlias | TcpTestSucceeded |
|---|---|---|---|---|
| SRV-BP01 | 172.30.165.215 | 172.30.164.71 | Ethernet | False |
| IP privada | 192.168.50.10 | 192.168.50.20 | Ethernet 2 | True |

<details><summary>Componente Blue Prism en Advanced install. La función de cliente se configura al crear BP-HTTPS.</summary>

[![Componente Blue Prism en Advanced install. La función de cliente se configura al crear BP-HTTPS.](../docs/img/instalacion.webp)](../docs/img/instalacion.webp)

</details>

<a id="paso-9"></a>

## 9. Iniciar un Runtime Resource público

**Equipo y herramienta** · SRV-BP01 · verificación desde Windows 11

1. En System → Security → Users crear el usuario nativo robot01 con el rol Runtime Resources. En Control observar el recurso al cerrar el cliente interactivo del servidor.
2. En SRV-BP01 comprobar por separado los procesos y listeners. Desde una sesión interactiva iniciar Automate.exe con /resourcepc /public /port 8181 /dbconname "BP-HTTPS" y la identidad Blue Prism robot01. El ensayo usó /user con credenciales en tiempo de ejecución. Evitar persistir la clave en scripts o accesos directos: los argumentos pueden quedar visibles.
3. Mantener Resource PC abierto con Hide. Desde Windows 11 verificar SRV-BP01 en Idle antes de enviar sesiones. Para detener el recurso, terminar las sesiones de proceso y salir de Resource PC.

**Resultado observado.** Cuando cerré el cliente personal vi Offline y desapareció el listener 8181. Al iniciar el recurso público observé Listener started. Automate.exe escuchaba en 8181 con PID 4976 en sesión 2. BPServerService.exe seguía en sesión 0 con PID 7460 y 8199 figuraba con PID 4. Desde Windows 11 vi Idle.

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

<details><summary>Resource PC confirma el inicio del listener en 8181.</summary>

[![Resource PC confirma el inicio del listener en 8181.](../docs/img/runtime.webp)](../docs/img/runtime.webp)

</details>

<a id="paso-10"></a>

## 10. Publicar un proceso y ejecutarlo desde Control Room

**Equipo y herramienta** · Windows 11 · ejecución en SRV-BP01

1. En Studio crear BP - Infrastructure Health Check. Importar la utilidad Utility - General de Digital Exchange con una cuenta autorizada. Agregar una etapa Action que ejecute Sleep por 30 segundos y enlazar Start → Esperar 30 segundos → End.
2. En Main Page abrir el recuadro Process Information y marcar Publish as Enterprise process to Control Room. Guardar y validar el proceso.
3. En Control arrastrar el proceso al recurso SRV-BP01, seleccionar la sesión e iniciar con Start Selected Sessions. Abrir Session Log Viewer. Para registrar la espera exitosa, habilitar Stage logging en esa acción, guardar y repetir.

**Resultado observado.** La sesión manual 2 duró 34 s, de 02:24:38 a 02:25:12. La acción tenía Errors only y el log mostraba Start y End. Después de habilitar el registro vi Esperar 30 segundos a las 02:29:22 y End a las 02:29:52 en la sesión 3.

<details><summary>Session Log Viewer de la segunda prueba manual.</summary>

[![Session Log Viewer de la segunda prueba manual.](../docs/img/log.webp)](../docs/img/log.webp)

</details>

<a id="paso-11"></a>

## 11. Programar tres ejecuciones y comprobar sus resultados

**Equipo y herramienta** · Scheduler · 21 de diciembre de 2026, Buenos Aires

1. En System → System → Scheduler comprobar Activate the scheduler for this environment. Si se cambia esta configuración, aplicar y atender la indicación de reinicio del servicio.
2. En Control → Scheduler → Schedules crear BP - Health Check Automatico. Crear TASK - Health Check, asociar el proceso con SRV-BP01 en Scheduled Sessions y establecerla como Initial Task.
3. Seleccionar Hourly / Minutely → Every 5 minute(s). Para repetir, elegir una fecha futura, la zona de Buenos Aires y una ventana equivalente a 03:00–03:12. Guardar con Apply Changes.
4. Comparar Today & Tomorrow con Session Management. Revisar iniciador, recurso, inicio, fin y estado. Retirar o hacer expirar el horario de prueba para evitar ejecuciones posteriores.

**Resultado observado.** Verifiqué las tres entradas previstas el 21/12/2026 y las cotejé con las sesiones 4, 5 y 6. El recurso volvió a Idle. El Runtime Resource estaba iniciado durante toda la prueba.

| Sesión | Previsto | Inicio real | Fin | Iniciador | Resultado |
|---|---|---|---|---|---|
| 4 | 03:00 | 03:00:00 | 03:00:31 | [Scheduler] | Completed · 31 s |
| 5 | 03:05 | 03:05:00 | 03:05:31 | [Scheduler] | Completed · 31 s |
| 6 | 03:10 | 03:10:00 | 03:10:31 | [Scheduler] | Completed · 31 s |

<details><summary>Control Room muestra el iniciador, las horas de inicio y fin y el estado de cada sesión.</summary>

[![Control Room muestra el iniciador, las horas de inicio y fin y el estado de cada sesión.](../docs/img/sesiones.webp)](../docs/img/sesiones.webp)

</details>

<a id="paso-12"></a>

## 12. Publicar la documentación y comprobar la web

**Equipo y herramienta** · GitHub · GitHub Pages

1. Para reconstruir el entorno, seguir esta guía. Para un incidente activo, abrir incidentes.md. Para operar el robot, consultar operacion.md. Los scripts de referencia y samples/ordenes.csv reproducen una prueba complementaria con ocho filas.
2. Al modificar una etapa actualizar su resultado y la captura en docs/img. Revisar nombres, pies, legibilidad y datos visibles. Mantener la navegación web en docs/index.html y los enlaces de entrada en README.md.
3. Publicar en main. En Settings → Pages verificar main y /docs. Esperar el despliegue y abrir la web y las imágenes desde su URL pública.

**Resultado observado.** Comprobé la operación de un único servidor en grupo de trabajo y la programación con el recurso disponible. Quedaron pendientes el arranque automático del recurso al iniciar Windows y una prueba de recuperación completa de la base.
