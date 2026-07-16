@echo off
setlocal
rem ============================================================================
rem  Acuminator CLI wrapper
rem  Pins MSBuild 17.14 (VS 2022 Build Tools) via --msBuild-path so the
rem  in-process MSBuildWorkspace never touches VS 2026's MSBuild 18.6, which
rem  crashes the net472 BuildHost (TypeInitializationException in XMakeElements).
rem  Requires the Runner built from branch acuminator-cli-run (in-process Roslyn 4.7).
rem
rem  Usage:  acuminator <project-or-solution> [extra Acuminator args]
rem  e.g.:   acuminator "C:\path\to\IncentiveConductor.csproj" --format json -f report.json
rem ============================================================================
set "RUNNER=%~dp0src\Acuminator\Acuminator.Runner.NetFramework\bin\Release\net48\Acuminator.Runner.NetFramework.exe"
set "MSBUILD=C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe"

if not exist "%RUNNER%" goto :norunner
if not exist "%MSBUILD%" goto :nomsbuild
if "%~1"=="" goto :usage

"%RUNNER%" %* --msBuild-path "%MSBUILD%" --non-interactive
exit /b %errorlevel%

:norunner
echo ERROR: Runner not built. Build it with:
echo   dotnet build "%~dp0src\Acuminator\Acuminator.Runner.NetFramework\Acuminator.Runner.NetFramework.csproj" -c Release -p:SolutionDir="%~dp0src\"
exit /b 1

:nomsbuild
echo ERROR: VS 2022 Build Tools MSBuild (17.x) not found at:
echo   "%MSBUILD%"
echo Install VS 2022 Build Tools, or edit MSBUILD in this script to a 17.x MSBuild.exe.
exit /b 1

:usage
echo Usage: acuminator ^<project-or-solution^> [extra Acuminator args]
exit /b 1
