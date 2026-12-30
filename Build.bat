@echo off
cd /d %~dp0
setlocal EnableDelayedExpansion

: Переменные
set src=Source
set ar=Tools\MakeBig.exe
set ct=Tools\CSFTool.exe
set bf=_Build

: Сборка перевода под каждую доступную версию
mkdir %bf% > nul 2> nul
for /f "tokens=*" %%v in ('dir "%src%\" /a:d /b ^| findstr /v /i /x "Maps"') do (
    echo Build translation for version %%v
    mkdir %bf%\%%v     > nul 2> nul
    mkdir %bf%\%%v\csf > nul 2> nul

    set st=%bf%\%%v\csf\cnc3.csf

    : Сборка cnc3.csf
    "%ct%"           -o="!st!" -t="%src%\cnc3.txt"     -l=-1 -a
    "%ct%" -i="!st!" -o="!st!" -t="%src%\%%v\maps.txt" -l=-1 -a
    "%ct%" -i="!st!" -o="!st!" -t="%src%\%%v\mod.txt"  -l=-1 -a

    : Копирование смежных файлов
    copy %src%\%%v\readme.txt                            %bf%\%%v\readme.txt > nul 2> nul
    copy %src%\%%v\TiberiumEssence_%%v.skudef            %bf%\%%v\TiberiumEssence_%%v.skudef > nul 2> nul
    copy %src%\%%v\TiberiumEssence_%%v_WithoutModStr.big %bf%\%%v\TiberiumEssence_%%v_WithoutModStr.big > nul 2> nul

    : Сборка .big файла с переводом
    %ar% -f -o:%bf%\%%v\TiberiumEssence_%%v_Russian.big %bf%\%%v\csf

    rmdir /s /q %bf%\%%v\csf > nul 2> nul

    : Копирование карт
    robocopy "%src%\Maps\%%v" "%bf%\%%v\Maps" /s /xf mapStrings.str *.md .git /xd .github .git /r:1 /w:1 > nul 2> nul

    echo.
)
