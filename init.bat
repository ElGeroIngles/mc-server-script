@echo off
rem Setup:
rem 1. Put this script inside the folder you want to create the server
rem 2. Put in the same folder your modpack named as "local.mrpack"
rem    (or a CurseForge modpack in .zip format: it will be converted for you)
rem 3. Double click this script
setlocal DisableDelayedExpansion
cd /d "%~dp0"
setlocal EnableDelayedExpansion

set "JAR=server.jar"

rem Check if Java is installed
java -version >nul 2>&1
if errorlevel 1 (
    echo No Java installation found. Install Java and rerun the script.
    goto fail
)

rem Check that the modpack is in the folder
if not exist "local.mrpack" (
    >&2 echo local.mrpack was not found in this folder.
    >&2 echo Checking if the modpack is a .zip file...

    rem Collect every .zip file of the folder
    set "zip_count=0"
    set "zip_path="
    for %%f in (*.zip) do (
        if /i "%%~xf"==".zip" (
            set /a zip_count+=1
            set "zip_path=%%f"
        )
    )

    if "!zip_count!"=="0" (
        >&2 echo Error: no modpack was found in this folder
        goto fail
    )
    if !zip_count! gtr 1 (
        >&2 echo Error: more than one .zip file was found. Leave only the modpack and rerun the script
        goto fail
    )

    where cursetomod >nul 2>&1
    if errorlevel 1 (
        >&2 echo No cursetomod installation found. Install cursetomod and rerun the script: https://github.com/Arimodu/curseforge-to-modrinth-cli
        goto fail
    )

    >&2 echo Modpack !zip_path! found, converting it into a .mrpack file...
    cursetomod "!zip_path!" local.mrpack
    if errorlevel 1 goto fail

    rem Only delete the old .zip if the conversion really produced the new file
    if not exist "local.mrpack" (
        >&2 echo Error: the conversion failed, keeping the .zip
        goto fail
    )

    >&2 echo Modpack conversion done^^!
    del "!zip_path!"
)

rem Download mrpack4server
set "REPO=Patbox/mrpack4server"
set "API=https://api.github.com/repos/!REPO!/releases/latest"

rem Get latest release
rem Get only the .jar files that start with "mrpack4server-"
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol='Tls12'; (Invoke-RestMethod '!API!').assets | Where-Object { $_.name -like 'mrpack4server-*.jar' } | ForEach-Object { $_.browser_download_url }" > urls.tmp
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
curl.exe -fL -o "!file!.part" "!url!"
if errorlevel 1 (
    if exist "!file!.part" del "!file!.part"
    echo Error: the download failed
    goto fail
)
move /y "!file!.part" "!file!" >nul
if errorlevel 1 goto fail
echo !file! was downloaded successfully
move /y "!file!" "!JAR!" >nul
if errorlevel 1 goto fail

rem Create the server start script
set "RAM="
set /p "RAM=How much RAM do you want to allocate? (Recommended: 4G) "
if not defined RAM set "RAM=4G"

> start.bat echo @echo off
>> start.bat echo cd /d "%%~dp0"
>> start.bat echo java -Xmx!RAM! -Xms!RAM! -jar !JAR! nogui
>> start.bat echo pause

rem Ask for eula confirmation: https://aka.ms/MinecraftEULA
set "answer="
set /p "answer=Do you agree with the EULA (https://aka.ms/MinecraftEULA)? [Y/n] "
if not defined answer goto accept
if /i "!answer!"=="y" goto accept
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