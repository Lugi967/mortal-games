@echo off
setlocal
cd /d "%~dp0"
where git >nul 2>nul
if errorlevel 1 goto semgit
git rev-parse --is-inside-work-tree >nul 2>nul
if errorlevel 1 goto semgit
git remote get-url origin | findstr /i /x /c:"https://github.com/Lugi967/mortal-games.git" /c:"git@github.com:Lugi967/mortal-games.git" >nul
if errorlevel 1 goto repositorio
git symbolic-ref --quiet --short HEAD | findstr /x /c:"main" >nul
if errorlevel 1 goto branch
git diff --quiet HEAD --
if errorlevel 1 goto alteracoes
echo Buscando a versao mais recente do Mortal Games...
git fetch origin main
if errorlevel 1 goto falhou
git merge --ff-only origin/main
if errorlevel 1 goto falhou
echo Versao atual:
git log -1 --format="%%h %%s"
if exist "tools\Godot.exe" (
  start "" "tools\Godot.exe" --path "%~dp0."
  exit /b 0
)
where godot >nul 2>nul
if not errorlevel 1 (
  start "" godot --path "%~dp0."
  exit /b 0
)
where godot4 >nul 2>nul
if not errorlevel 1 (
  start "" godot4 --path "%~dp0."
  exit /b 0
)
echo Projeto atualizado. Abra project.godot no Godot 4.5 ou posterior e pressione F5.
pause
exit /b 0
:semgit
echo Para atualizar automaticamente, instale Git e clone https://github.com/Lugi967/mortal-games.git
echo Se baixou um ZIP, baixe a versao mais recente no GitHub e abra project.godot no Godot.
goto fim
:repositorio
echo A origem desta copia e diferente do repositorio oficial. Atualizacao interrompida.
goto fim
:branch
echo Mude para a branch main antes de usar este atalho. Seu trabalho foi preservado.
goto fim
:alteracoes
echo Existem alteracoes locais. Salve-as em um commit ou stash antes de atualizar.
goto fim
:falhou
echo Nao foi possivel atualizar. Confira sua conexao e eventuais divergencias do Git.
:fim
pause
exit /b 1
