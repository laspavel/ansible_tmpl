# Плейбук для управления (разворачивание удаление запуск остановка) агента BugFix

deploy_onprem.yml - манифест
hosts0 - инвентори для разворачивания
install.sh - запуск плейбука установки
start.sh - запуск плейбука для старта службы агента
status.sh - запуск плейбука для проверки статуса службы агента
stop.sh - запуск плейбука для остановки службы плейбука
uninstall.sh - запуск плейбука для удаления агента

!!! В папку files нужно положить файл с сертификатом подключения к серверу (masthead.afxm)

----
Download Agent:
https://support.bigfix.com/bes/release/10.0/patch9/

Uninstall Agent:
https://help.hcltechsw.com/bigfix/9.5/platform/Platform/Installation/c_uninstalling_the_client_on_Linux.html

InstallAgent:
https://help.hcltechsw.com/bigfix/10.0/platform/Platform/Installation/c_installing_the_client_manually_linux.html