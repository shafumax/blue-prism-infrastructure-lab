# Diagnóstico por síntomas

Antes de modificar el entorno, anotar hora, identidad, perfil, equipo y mensaje exacto. [Comandos y recuperación](operacion.md).

## 1. 1064 al iniciar Blue Prism Server

**Síntoma.** La consola arrancaba. El servicio fallaba en OnStart con InvalidValueException y evento .NET 1026.

**Diagnóstico.** En Process Monitor filtré Process Name is BPServerService.exe y Path contains Automate.config. Encontré cinco PATH NOT FOUND en ProgramData. La consola escribía en otra carpeta.

**Intervención.** Respaldé la configuración. Con el servicio detenido copié solo Automate.config a la ruta que intentaba leer y reinicié. Repetí la sincronización al configurar HTTPS.

**Resultado.** Running y conexión remota válida. La causa de la divergencia de rutas sigue abierta.

## 2. WCF agotaba el tiempo en 10 segundos

**Síntoma.** La conexión por nombre fallaba desde Windows 11.

**Diagnóstico.** Test-NetConnection al puerto 8199 resolvía SRV-BP01 a 172.30.165.215 por Ethernet. Con 192.168.50.10 y Ethernet 2 devolvía True.

**Intervención.** Dirigir la resolución del nombre a la IP privada. Para un laboratorio aislado se puede usar hosts. Mantener el nombre del certificado en BP-HTTPS.

**Resultado.** Connection valid e ingreso remoto. Aumentar SendTimeout habría demorado el diagnóstico.

## 3. Conflicto de URL y certificado ausente

**Síntoma.** Server Services advertía sobre la cuenta y las reservas. La pestaña Details indicaba que faltaba certificado en 8199.

**Diagnóstico.** Revisé por separado el vínculo del certificado y el permiso de escucha para https://SRV-BP01:8199/bpserver/.

**Intervención.** Asocié el certificado en Certificate y corregí la reserva de esta aplicación en Manage Permissions para svc_blueprism.

**Resultado.** URL Permissions pasó a verde y el servicio inició. El HTTP 400 del navegador por sí solo no valida la operación WCF.

## 4. La identidad del servicio no accedía a la base

**Síntoma.** La sesión del administrador conectaba. La comprobación de SYSTEM devolvía HAS_DBACCESS = 0.

**Diagnóstico.** Separé el inicio de sesión de SQL del usuario en BluePrismLab y revisé roles y EXECUTE sobre dbo.IntIdTableType.

**Intervención.** Asigné permisos a la cuenta dedicada y repetí las comprobaciones bajo esa identidad.

**Resultado.** Los controles devolvieron 1. El error 1064 persistió hasta resolver la ruta.

## 5. Online Private y luego Offline

**Síntoma.** Al cerrar Blue Prism en el servidor desaparecía el recurso.

**Diagnóstico.** BPServerService seguía en sesión 0 y 8199 estaba activo. Faltaban Automate.exe y el listener 8181.

**Intervención.** Inicié Resource PC público con robot01 en una sesión interactiva. Dejé el proceso abierto mediante Hide.

**Resultado.** Automate en sesión 2, puerto 8181 en escucha e Idle desde Windows 11. El arranque tras cerrar sesión queda pendiente.

## 6. El log omitía la espera

**Síntoma.** La sesión 2 terminó en 34 segundos pero solo mostraba Start y End.

**Diagnóstico.** La acción tenía Stage logging en Errors only.

**Intervención.** Habilité el registro de esa etapa, guardé y repetí el proceso sin parámetros sensibles.

**Resultado.** La sesión 3 incluyó Esperar 30 segundos y finalizó a las 02:29:52.

## 7. Falta VCRUNTIME140_1.dll y LocalDB falla

**Síntoma.** El asistente se detenía en Building database. Después apareció el error 50 de LocalDB.

**Diagnóstico.** Separé el requisito Visual C++ de los errores SQL 17204, 5120 y 945. El registro apuntaba a archivos de model y msdb en una ruta inexistente. Una instancia limpia BPTest inició.

**Intervención.** Revisé el redistribuible Visual C++ y recuperé el entorno de prueba desde un estado inicial. Reinstalé y verifiqué el acceso.

**Resultado.** La conexión funcionó. No se aisló una causa única. Preservar datos antes de reconstruir una instancia.

## 8. Se rechazaban los cuatro pedidos

**Síntoma.** El bucle recorría la colección pero nunca tomaba la rama válida.

**Diagnóstico.** La decisión evaluaba [Cantidad] > 0 con un valor fijo de −3 en cada vuelta.

**Intervención.** Cambié la expresión a [Pedidos.Cantidad] > 0 para evaluar la fila actual.

**Resultado.** Dos cantidades positivas aceptadas y dos rechazadas. Esta prueba fue independiente del Scheduler.

## 9. Import y Export deshabilitados

**Síntoma.** Las opciones aparecían en gris con la cuenta de ejecución.

**Diagnóstico.** Comparé los menús en el mismo entorno con admin y robot01.

**Intervención.** Usé la cuenta autorizada para importar. Mantuve separado el rol del robot.

**Resultado.** Los menús quedaron disponibles. El proceso importado de pedidos no se validó y la prueba final se construyó desde cero.

## 10. No aparecía la nueva programación

**Síntoma.** El entorno tenía Scheduler activo y el usuario contaba con permisos.

**Diagnóstico.** Distinguí el nodo Scheduler de su carpeta Schedules y revisé la tarea inicial.

**Intervención.** Creé el horario en Schedules, vinculé proceso y recurso, elegí minutos en lugar de horas y guardé.

**Resultado.** Tres horarios previstos y tres sesiones completadas. No se confirmó un problema de licencia.
