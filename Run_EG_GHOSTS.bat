@echo off
rem Unblocks the script (removes the "downloaded from internet" mark) and runs it as Administrator.
rem No hidden window, no Bypass flag: the script is plain readable text.
powershell -NoProfile -Command "Unblock-File -LiteralPath '%~dp0EG_GHOSTS.ps1'; Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy RemoteSigned -File \"%~dp0EG_GHOSTS.ps1\"'"
