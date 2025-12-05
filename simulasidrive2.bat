@echo off
setlocal enabledelayedexpansion

echo MEMULAI PROSES DATA RECOVERY (TUGAS 2)...
echo ================================

set sumber=%USERPROFILE%\Desktop\simulasidriveD
set tujuan=%USERPROFILE%\Desktop\SimulasiDrive_C

:: Membuat folder backup dengan timestamp sederhana
set backup_folder=DataRecovery_%date:/=-%_%time::=-%
mkdir "%tujuan%\%backup_folder%"

echo Sumber  : %sumber%
echo Tujuan  : %tujuan%\%backup_folder%
echo.

set dest=%tujuan%\%backup_folder%

:: ==================================================
:: BAGIAN 1 — HITUNG TOTAL FILE PDF & DOCX
:: ==================================================
set total=0
for /R "%sumber%" %%F in (*.pdf) do set /A total+=1
for /R "%sumber%" %%F in (*.docx) do set /A total+=1

echo Total file PDF + DOCX yang ditemukan: %total%
echo.

if %total%==0 (
    echo TIDAK ADA FILE PDF/DOCX untuk di-backup!
    pause
    exit /b
)

:: ==================================================
:: BAGIAN 2 — PROGRESS COUNTER + COPY FILE
:: ==================================================
echo Memulai proses backup...
set count=0

echo LOG RECOVERY %date% %time% > "%dest%\recovery_log.txt"

for /R "%sumber%" %%F in (*.pdf) do (
    set /A count+=1
    echo [!count! / %total%] Menyalin %%~nxF
    echo %%F >> "%dest%\recovery_log.txt"
    copy "%%F" "%dest%\" >nul
)

for /R "%sumber%" %%F in (*.docx) do (
    set /A count+=1
    echo [!count! / %total%] Menyalin %%~nxF
    echo %%F >> "%dest%\recovery_log.txt"
    copy "%%F" "%dest%\" >nul
)

echo.
echo BACKUP SELESAI. Total tersalin: %count%
echo.

:: ==================================================
:: BAGIAN 3 — SIZE REPORT
:: ==================================================
echo Membuat file size report...
dir "%dest%" /S > "%dest%\size_report.txt"

:: ==================================================
:: BAGIAN 4 — ZIP OTOMATIS
:: ==================================================
echo Mengarsipkan hasil ke ZIP...
powershell -Command "Compress-Archive -Path '%dest%' -DestinationPath '%dest%.zip' -Force"

:: ==================================================
:: BAGIAN 5 — CHECKSUM SEDERHANA
:: ==================================================
echo Membuat checksum ZIP...
certutil -hashfile "%dest%.zip" SHA256 > "%dest%\checksum_zip.txt"

echo ================================
echo     RECOVERY SELESAI (TUGAS 2)
echo ================================
echo Log file       : recovery_log.txt
echo Size Report    : size_report.txt
echo ZIP Backup     : %backup_folder%.zip
echo Checksum       : checksum_zip.txt
echo.

start "" "%dest%"
pause

endlocal