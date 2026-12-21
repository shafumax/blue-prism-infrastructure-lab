# Comprobaciones de operación

## Cliente Windows 11

Comparar el nombre con la IP privada y registrar RemoteAddress, InterfaceAlias y TcpTestSucceeded.

~~~powershell
Test-NetConnection SRV-BP01 -Port 8199
Test-NetConnection 192.168.50.10 -Port 8199
~~~

Si solo responde la IP privada, revisar DNS, hosts y la interfaz elegida. Usar SRV-BP01 en la conexión para que coincida con el certificado. Probar Test Connection e iniciar sesión desde Blue Prism.

## Servidor

~~~powershell
Get-Process -Name Automate,BPServerService -ErrorAction SilentlyContinue |
    Select-Object Name,Id,SessionId
Get-NetTCPConnection -State Listen |
    Where-Object { $_.LocalPort -in 8181,8199 } |
    Select-Object LocalAddress,LocalPort,OwningProcess
~~~

En la prueba, 8199 figuraba con PID 4 y 8181 con el PID de Automate.exe. Los PID cambian al reiniciar. Revisar los eventos de Application y comparar la hora con la prueba. En Process Monitor usar Process Name **is** BPServerService.exe y Path **contains** Automate.config.

## Recuperación de la configuración

La consola del laboratorio escribió en la ruta literal C:\%AppData\%\Blue Prism Limited\Automate V3\. El servicio intentaba leer C:\ProgramData\Blue Prism Limited\Automate V3\Automate.config. Antes de copiar, confirmar ambas rutas en ese equipo, detener el servicio y respaldar los archivos existentes y sus permisos. Copiar la versión válida de Automate.config, revisar el acceso de la cuenta del servicio y volver a iniciar. Si falla, restaurar la copia previa y revisar el registro. Mantener las copias fuera del repositorio.

## Criterio de aceptación

Desde Windows 11, comprobar Connection valid, SRV-BP01 en Idle y una sesión Completed en Control Room. Para probar Scheduler, elegir un horario futuro, verificarlo en Today & Tomorrow y cotejar el iniciador y la duración en Session Management. Conservar la sesión interactiva del recurso durante la prueba.
