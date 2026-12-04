@echo off
rem Setup:
rem 1. Put this script inside the folder you want to create the server
rem 2. Put in the same folder your modpack named as "local.mrpack"
rem 3. Double click this script
setlocal DisableDelayedExpansion
cd /d "%~dp0"
setlocal EnableDelayedExpansion

rem Check if Java is installed
java -version >nul 2>&1
if errorlevel 1 (
    echo No Java installation found. Install Java and rerun the script.
    goto fail
)

rem Check that the modpack is in the folder
if not exist "local.mrpack" (
    echo Error: local.mrpack was not found in this folder
    goto fail
)

rem Get the .jar files of the latest mrpack4server release
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol='Tls12'; (Invoke-RestMethod 'https://api.github.com/repos/Patbox/mrpack4server/releases/latest').assets | Where-Object { $_.name -like 'mrpack4server-*.jar' } | ForEach-Object { $_.browser_download_url }" > urls.tmp
if errorlevel 1 (
    del urls.tmp
    echo Error: couldn't access GitHub
    goto fail
)

rem Ask for what file to download
echo Select server installation:
set "count=0"
for /f "usebackq delims=" %%u in ("urls.tmp") do (
    set /a count+=1
    set "url!count!=%%u"
    for %%f in ("%%u") do echo   !count!^) %%~nxf
)
del urls.tmp

if "!count!"=="0" (
    echo Error: no .jar file was found
    goto fail
)

rem Ask until a valid answer is found
:ask_file
set "option="
set "url="
set /p "option=Enter the number of the file to download: "
for /l %%i in (1,1,!count!) do if "!option!"=="%%i" set "url=!url%%i!"
if not defined url (
    echo Not a valid option
    goto ask_file
)

rem Download the file
for %%f in ("!url!") do set "file=%%~nxf"
echo Downloading !file!...
curl.exe -fL -o "server.jar.part" "!url!"
if errorlevel 1 (
    if exist "server.jar.part" del "server.jar.part"
    echo Error: the downloaded failed
    goto fail
)
move /y "server.jar.part" "server.jar" >nul
if errorlevel 1 goto fail
echo !file! was downloaded successfully

rem Ask for the RAM amount (Enter = 4G) until the format is valid
:ask_ram
set "RAM="
set /p "RAM=How much RAM do you want to allocate? (Recommended: 4G) "
if not defined RAM set "RAM=4G"
set RAM| findstr /r /i /x "RAM=[1-9][0-9]*[GM]" >nul
if errorlevel 1 (
    echo Not a valid amount. Examples: 4G, 6G, 4096M
    goto ask_ram
)

rem Create the server start script
> start.bat echo @echo off
>> start.bat echo cd /d "%%~dp0"
>> start.bat echo java -Xmx!RAM! -Xms!RAM! -jar server.jar nogui
>> start.bat echo pause

rem Ask for eula confirmation: https://aka.ms/MinecraftEULA
set "answer="
set /p "answer=Do you agree with the EULA (https://aka.ms/MinecraftEULA)? [Y/n] "
if not defined answer goto accept
if /i "!answer!"=="y" goto accept
if /i "!answer!"=="s" goto accept
if /i "!answer!"=="n" exit /b 0
echo Something unexpected happened
goto fail

:accept
> eula.txt echo eula=true

rem Start server
call start.bat
exit /b 0

:fail
pause
exit /b 1
