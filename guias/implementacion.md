# Instalación y validación · Blue Prism 7.6

Laboratorio personal en Hyper-V, 20 y 21 de diciembre de 2026. Requiere medios autorizados, licencia válida, permisos locales y respaldo previo a cambios. Las opciones disponibles pueden variar según la edición.

## 1. Red privada en Hyper-V

Levanté dos máquinas virtuales de generación 2 con 4 vCPU y 8 GB cada una. Separé el tráfico del laboratorio en BP-LAB-PRIVADO, sin puerta de enlace, y reservé el Default Switch para Internet. Tras observar lentitud trasladé los discos virtuales a C: y volví a probar ambas máquinas.

**Verificación.** Desde Windows 11, comprobar que SRV-BP01 resuelva a 192.168.50.10 por la interfaz del laboratorio.

## 2. De LocalDB a SQL Express

La edición Evaluation arrancó con LocalDB. Después de recuperar el entorno, instalé Database Engine Services de SQL Server 2022 Express y validé .\SQLEXPRESS con autenticación de Windows. Desde Connection Configuration creé BP-SQL-EXPRESS y una base nueva, BluePrismLab. Los datos anteriores quedaron separados.

**Verificación.** Probar la conexión, abrir la base correcta y verificar el acceso con la identidad que va a ejecutar el servicio.

<details><summary>Instalación avanzada</summary>

![Instalación avanzada](../docs/img/instalacion.webp)

Selección de componentes de Blue Prism 7.6 en el asistente.

</details>

<details><summary>Motor de datos</summary>

![Motor de datos](../docs/img/motor.webp)

Selección de Database Engine Services en SQL Server 2022.

</details>

<details><summary>Instancia con nombre</summary>

![Instancia con nombre](../docs/img/instancia.webp)

SQLEXPRESS permite identificar la instancia fuera de LocalDB.

</details>

<details><summary>Base de laboratorio</summary>

![Base de laboratorio](../docs/img/base.webp)

Creación de BluePrismLab mediante la conexión BP-SQL-EXPRESS.

</details>

## 3. Identidades y servicio

Asocié el perfil Default a BP-SQL-EXPRESS. Configuré la cuenta local svc_blueprism con inicio como servicio, usuario de base y permisos específicos. Retiré su pertenencia a Administradores locales. Comparé el inicio interactivo de BPServer con el de BPServerService y corregí la ubicación de Automate.config.

**Verificación.** Después del reinicio, SQL y Blue Prism Server aparecieron en Running al cabo de unos tres minutos. El recurso de ejecución se comprueba aparte.

<details><summary>Permisos en SQL</summary>

![Permisos en SQL](../docs/img/tipo.webp)

Selección del tipo dbo.IntIdTableType para revisar el permiso EXECUTE.

</details>

<details><summary>Ruta de configuración</summary>

![Ruta de configuración](../docs/img/ruta.webp)

La consola escribió en una ruta con el texto literal %AppData\%, pista clave del error 1064.

</details>

<details><summary>Servicio iniciado</summary>

![Servicio iniciado](../docs/img/servicio.webp)

Blue Prism Server en Running con inicio automático diferido.

</details>

## 4. Canal cifrado en grupo de trabajo

Elegí WCF: SOAP with Transport Encryption. Vinculé el certificado autofirmado de SRV-BP01 al puerto 8199 y ajusté la reserva de URL con Manage Permissions. Instalé en el cliente la parte pública del certificado y limité el acceso de red al cliente del laboratorio.

**Verificación.** Crear BP-HTTPS en Windows 11 con tipo Blue Prism Server, nombre SRV-BP01, puerto 8199 y el mismo modo WCF. Verificar Connection valid e iniciar sesión.

<details><summary>Transporte HTTPS</summary>

![Transporte HTTPS](../docs/img/wcf.webp)

Etapa previa a la asociación del certificado. WCF indica que falta el vínculo en 8199.

</details>

<details><summary>Reserva en conflicto</summary>

![Reserva en conflicto](../docs/img/conflicto.webp)

El asistente detectó una reserva de URL incompatible con la cuenta del servicio.

</details>

<details><summary>Permisos corregidos</summary>

![Permisos corregidos](../docs/img/reserva.webp)

La marca verde confirma el permiso de escucha. En esta etapa aún falta iniciar el servicio.

</details>

## 5. Recurso independiente

Creé robot01 como usuario nativo con el rol Runtime Resources. Inicié Automate.exe como recurso público en la sesión interactiva del servidor con BP-HTTPS y puerto 8181. Cerré el cliente del servidor y mantuve abierto Resource PC.

**Verificación.** Desde Windows 11, Control Room debe indicar Connected via application server y mostrar SRV-BP01 en Idle.

<details><summary>Runtime Resource</summary>

![Runtime Resource](../docs/img/runtime.webp)

La conexión BP-HTTPS abre el listener 8181 y recibe una conexión local.

</details>

## 6. Prueba y registro de etapas

Creé BP - Infrastructure Health Check en Process Studio. Importé la utilidad de espera de Digital Exchange y conecté Start, la acción Sleep de 30 segundos y End. Activé el registro de la acción y marqué Publish as Enterprise process to Control Room en Process Information.

**Verificación.** Guardar, validar y arrastrar el proceso sobre SRV-BP01. Iniciar la sesión y revisar Session Log Viewer. La segunda prueba manual registró la espera completa.

<details><summary>Registro de etapas</summary>

![Registro de etapas](../docs/img/log.webp)

La acción comenzó a las 02:29:22. End quedó registrado 30 segundos después.

</details>

## 7. Programación acotada

Con Scheduler activo, creé BP - Health Check Automatico y asigné TASK - Health Check como tarea inicial. Vinculé el proceso al recurso en Scheduled Sessions. Configuré cada cinco minutos desde las 03:00 hasta la expiración a las 03:12, hora de Buenos Aires.

**Verificación.** Guardar con Apply Changes, comparar Today & Tomorrow con Session Management y verificar iniciador, hora, estado final e Idle. Para repetir, elegir una fecha futura.

<details><summary>Control Room</summary>

![Control Room](../docs/img/sesiones.webp)

Dos sesiones manuales y tres del Scheduler. El recurso quedó en Idle.

</details>
