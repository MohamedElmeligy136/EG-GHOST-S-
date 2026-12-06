Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:adb = $null
$script:serial = $null
$script:info = $null
$script:lang = 'en'
$cfgFile  = Join-Path $env:APPDATA 'EG_GHOSTS.cfg'
$langFile = Join-Path $env:APPDATA 'EG_GHOSTS.lang'
$backupRoot = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'EG_GHOSTS_Backups'
$startBackupDir = Join-Path $env:APPDATA 'EG_GHOSTS_startup_disabled'
$logDir   = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'EG_GHOSTS_Logs'
$profDir  = Join-Path $env:APPDATA 'EG_GHOSTS\profiles'
$script:logFile = $null
$emuProcs = @('aow_exe','AndroidEmulatorEx','AndroidEmulator','androidemulatorenv','AppMarket')
$protected = @('system','idle','explorer','csrss','winlogon','svchost','services','lsass','wininit','dwm','smss','powershell',
               'audiodg','fontdrvhost','aow_exe','androidemulator','androidemulatorex','androidemulatoren','androidemulatorenv',
               'appmarket','txgameassistant','claude',
               'tersafe','tprotect','tssafeedit','aceservice','anticheatexpert','acetray','easyanticheat','eac','beservice','battleye',
               'vgc','vgtray','faceitclient','xigncode','xigncodesvc','npggnt','gameguard','gamemon','presentmon')

# ================= Languages =================
$S = @{}
$S['en'] = @{
 title='EG GHOST''S'; lang='Language'; pkg='Package:'; port='ADB port:'; chooseFolder='Choose GameLoop folder'
 tabTools='Tools'; tabInfo='System info'; tabTest='Full health test'
 b1='1) Clean cache'; b2='2) Backup game files'; b3='3) Restore last backup'; b4='4) Replace Active.sav'
 b5='5) Suggest emulator settings'; b6='6) Speed up Windows'; b7='7) Close frozen apps'; b8='8) Show heavy apps'; closeSel='Close selected app'
 refresh='Refresh'; runTest='Run full test'; saveReport='Save report'
 ready='Ready. Run as Administrator for full results. Start GameLoop before using backup/restore.'
 cleaning='Cleaning temp files...'; cleaned='Windows temp cleaned (~{0:N0} MB checked; files in use were skipped).'; trimmed='Emulator app cache trimmed.'
 adbNone='adb.exe not found. Use "Choose GameLoop folder" at the top.'; autoFail='GameLoop folder not found automatically.'
 trying='Trying port {0} ...'; connected='Connected: {0}'
 noEmu='Could not reach the emulator on any port. Start GameLoop and open the game once, then try again.'
 backingUp='Backing up {0} ...'; backupSaved='Backup saved to: {0}'; noBackup='No backups found.'; restored='Restored from {0}. Restart the game.'
 warnTitle='Warning'; savWarn='Modifying game files may violate the game rules and can risk your account. A backup will be taken first. Continue?'
 savDone='Done. Original copy is in: {0}'
 noFrozen='No frozen apps.'; closing='Closing: {0}'; powerSet='Power plan set to High performance.'
 startupHdr='Startup programs (disable unneeded ones in Task Manager > Startup):'; closedSel='Closed: {0}'
 sugHdr='RAM: {0} GB | CPU: {1} ({2} threads) | GPU: {3}'
 sugLow='Emulator RAM 1.5-2 GB, 2 cores, resolution 960x540, low graphics'
 sugMid='Emulator RAM 3 GB, 4 cores, resolution 1280x720, medium graphics'
 sugHigh='Emulator RAM 4 GB, 4-6 cores, resolution 1920x1080, high graphics'
 sugRender='Render: {0}'; modeFast='Fast mode (DirectX+)'; modeCompat='Compatible mode (OpenGL+)'
 sugNote='(Suggestions only. Change them yourself in GameLoop > Settings > Engine.)'
 iDevice='Device type'; iLaptop='Laptop'; iDesktop='Desktop PC'; iAio='All-in-one PC'; iVm='Virtual machine'
 iModel='Model'; iOS='Windows'; iUptime='Uptime'; iCpu='Processor'; iRam='Memory'; iGpu='Graphics'; iDisk='Storage'
 iScreen='Display'; iBattery='Battery'; iVirt='Virtualization'; iBoard='Motherboard'; iNet='Network'
 iOn='Enabled'; iOff='Disabled / unknown'; iNone='None'; iFree='free'; iWear='wear'
 tStart='Running full test (about 20 seconds). Please do not use the PC meanwhile...'
 tCpu1='CPU single-core score'; tCpuM='CPU multi-core score'; tMem='Memory copy speed'
 tDiskW='Disk write speed'; tDiskR='Disk read speed (approx.)'; tPing='Internet latency'; tPingFail='Internet test failed'
 tDiskSkip='Disk test skipped (not enough free space)'
 tHealth='--- Health checks ---'; tDiskHealth='Disk health'; tBatWear='Battery wear'; tErrors='System errors (last 7 days)'
 tWhea='Hardware errors (WHEA, last 7 days)'; tCrash='Unexpected shutdowns (last 7 days)'
 tReady='--- GameLoop readiness ---'; tDone='Test finished.'
 spExc='Excellent'; spGood='Good'; spSlow='Slow'
 rVirt='Virtualization enabled in BIOS'; rRam='RAM 8 GB or more'; rCpu='4 or more CPU threads'; rSsd='System drive is an SSD'
 rGpu='Dedicated graphics card'; rSpace='20 GB or more free on system drive'; rPower='High performance power plan'; rFree='Free RAM right now: {0} GB'
 reportSaved='Report saved: {0}'
}
$S['ar'] = @{
 title='EG GHOST''S'; lang='اللغة'; pkg='الحزمة:'; port='منفذ ADB:'; chooseFolder='اختيار مجلد GameLoop'
 tabTools='الأدوات'; tabInfo='معلومات الجهاز'; tabTest='فحص شامل'
 b1='1) تنظيف الكاش'; b2='2) نسخ احتياطي للعبة'; b3='3) استرجاع آخر نسخة'; b4='4) استبدال Active.sav'
 b5='5) اقتراح إعدادات المحاكي'; b6='6) تسريع ويندوز'; b7='7) إغلاق البرامج المعلّقة'; b8='8) عرض البرامج الثقيلة'; closeSel='إغلاق البرنامج المحدد'
 refresh='تحديث'; runTest='بدء الفحص الشامل'; saveReport='حفظ التقرير'
 ready='جاهز. شغّل الأداة كمسؤول للحصول على نتائج كاملة. شغّل GameLoop قبل النسخ الاحتياطي أو الاسترجاع.'
 cleaning='جاري تنظيف الملفات المؤقتة...'; cleaned='تم تنظيف ملفات ويندوز المؤقتة (حوالي {0:N0} ميجابايت، والملفات المستخدمة تم تخطيها).'; trimmed='تم تنظيف كاش تطبيقات المحاكي.'
 adbNone='لم يتم العثور على adb.exe. استخدم زر "اختيار مجلد GameLoop" بالأعلى.'; autoFail='لم يتم العثور على مجلد GameLoop تلقائيًا.'
 trying='جاري تجربة المنفذ {0} ...'; connected='تم الاتصال: {0}'
 noEmu='تعذّر الوصول للمحاكي على أي منفذ. شغّل GameLoop وافتح اللعبة مرة ثم حاول مجددًا.'
 backingUp='جاري نسخ {0} ...'; backupSaved='تم حفظ النسخة في: {0}'; noBackup='لا توجد نسخ احتياطية.'; restored='تم الاسترجاع من {0}. أعد تشغيل اللعبة.'
 warnTitle='تحذير'; savWarn='تعديل ملفات اللعبة قد يخالف قوانينها وقد يعرّض حسابك للخطر. سيتم أخذ نسخة احتياطية أولًا. هل تريد المتابعة؟'
 savDone='تم. النسخة الأصلية في: {0}'
 noFrozen='لا توجد برامج معلّقة.'; closing='جاري الإغلاق: {0}'; powerSet='تم ضبط خطة الطاقة على الأداء العالي.'
 startupHdr='برامج بدء التشغيل (عطّل غير الضروري من مدير المهام > بدء التشغيل):'; closedSel='تم إغلاق: {0}'
 sugHdr='الرام: {0} جيجا | المعالج: {1} ({2} خيط) | الكارت: {3}'
 sugLow='رام المحاكي 1.5-2 جيجا، 2 نواة، الدقة 960x540، رسومات منخفضة'
 sugMid='رام المحاكي 3 جيجا، 4 نوى، الدقة 1280x720، رسومات متوسطة'
 sugHigh='رام المحاكي 4 جيجا، 4-6 نوى، الدقة 1920x1080، رسومات عالية'
 sugRender='وضع العرض: {0}'; modeFast='الوضع السريع (DirectX+)'; modeCompat='وضع التوافق (OpenGL+)'
 sugNote='(اقتراحات فقط. غيّرها بنفسك من GameLoop > الإعدادات > المحرك.)'
 iDevice='نوع الجهاز'; iLaptop='لابتوب'; iDesktop='كمبيوتر مكتبي'; iAio='كمبيوتر الكل في واحد'; iVm='جهاز افتراضي'
 iModel='الطراز'; iOS='ويندوز'; iUptime='مدة التشغيل'; iCpu='المعالج'; iRam='الذاكرة'; iGpu='كارت الشاشة'; iDisk='التخزين'
 iScreen='الشاشة'; iBattery='البطارية'; iVirt='المحاكاة الافتراضية'; iBoard='اللوحة الأم'; iNet='الشبكة'
 iOn='مفعّلة'; iOff='معطّلة / غير معروف'; iNone='لا يوجد'; iFree='فاضي'; iWear='تآكل'
 tStart='جاري الفحص الشامل (حوالي 20 ثانية). من فضلك لا تستخدم الجهاز أثناء ذلك...'
 tCpu1='أداء المعالج (نواة واحدة)'; tCpuM='أداء المعالج (كل الأنوية)'; tMem='سرعة نسخ الذاكرة'
 tDiskW='سرعة كتابة القرص'; tDiskR='سرعة قراءة القرص (تقريبية)'; tPing='زمن استجابة الإنترنت'; tPingFail='فشل اختبار الإنترنت'
 tDiskSkip='تم تخطي اختبار القرص (المساحة الفارغة غير كافية)'
 tHealth='--- فحص السلامة ---'; tDiskHealth='صحة القرص'; tBatWear='تآكل البطارية'; tErrors='أخطاء النظام (آخر 7 أيام)'
 tWhea='أخطاء العتاد WHEA (آخر 7 أيام)'; tCrash='إغلاقات مفاجئة (آخر 7 أيام)'
 tReady='--- جاهزية GameLoop ---'; tDone='انتهى الفحص.'
 spExc='ممتاز'; spGood='جيد'; spSlow='بطيء'
 rVirt='المحاكاة الافتراضية مفعّلة في البايوس'; rRam='رام 8 جيجا أو أكثر'; rCpu='4 خيوط معالج أو أكثر'; rSsd='قرص النظام SSD'
 rGpu='كارت شاشة منفصل'; rSpace='20 جيجا أو أكثر فاضية على قرص النظام'; rPower='خطة طاقة الأداء العالي'; rFree='الرام الفاضية الآن: {0} جيجا'
 reportSaved='تم حفظ التقرير: {0}'
}
$S['fr'] = @{
 title='EG GHOST''S'; lang='Langue'; pkg='Paquet :'; port='Port ADB :'; chooseFolder='Choisir le dossier GameLoop'
 tabTools='Outils'; tabInfo='Infos système'; tabTest='Test complet'
 b1='1) Vider le cache'; b2='2) Sauvegarder le jeu'; b3='3) Restaurer la dernière sauvegarde'; b4='4) Remplacer Active.sav'
 b5='5) Suggérer les réglages'; b6='6) Accélérer Windows'; b7='7) Fermer les applis bloquées'; b8='8) Applis gourmandes'; closeSel='Fermer l''appli sélectionnée'
 refresh='Actualiser'; runTest='Lancer le test complet'; saveReport='Enregistrer le rapport'
 ready='Prêt. Lancez en administrateur pour des résultats complets. Démarrez GameLoop avant sauvegarde/restauration.'
 cleaning='Nettoyage des fichiers temporaires...'; cleaned='Fichiers temporaires nettoyés (~{0:N0} Mo analysés ; fichiers utilisés ignorés).'; trimmed='Cache des applis de l''émulateur nettoyé.'
 adbNone='adb.exe introuvable. Utilisez « Choisir le dossier GameLoop » en haut.'; autoFail='Dossier GameLoop introuvable automatiquement.'
 trying='Essai du port {0} ...'; connected='Connecté : {0}'
 noEmu='Émulateur injoignable sur tous les ports. Lancez GameLoop, ouvrez le jeu une fois, puis réessayez.'
 backingUp='Sauvegarde de {0} ...'; backupSaved='Sauvegarde enregistrée dans : {0}'; noBackup='Aucune sauvegarde trouvée.'; restored='Restauré depuis {0}. Relancez le jeu.'
 warnTitle='Attention'; savWarn='Modifier les fichiers du jeu peut enfreindre ses règles et mettre votre compte en danger. Une sauvegarde sera faite avant. Continuer ?'
 savDone='Terminé. L''original est dans : {0}'
 noFrozen='Aucune appli bloquée.'; closing='Fermeture : {0}'; powerSet='Mode d''alimentation : Performances élevées.'
 startupHdr='Programmes au démarrage (désactivez les inutiles dans le Gestionnaire des tâches > Démarrage) :'; closedSel='Fermé : {0}'
 sugHdr='RAM : {0} Go | CPU : {1} ({2} threads) | GPU : {3}'
 sugLow='RAM émulateur 1,5-2 Go, 2 cœurs, résolution 960x540, graphismes bas'
 sugMid='RAM émulateur 3 Go, 4 cœurs, résolution 1280x720, graphismes moyens'
 sugHigh='RAM émulateur 4 Go, 4-6 cœurs, résolution 1920x1080, graphismes élevés'
 sugRender='Rendu : {0}'; modeFast='Mode rapide (DirectX+)'; modeCompat='Mode compatible (OpenGL+)'
 sugNote='(Suggestions uniquement. Modifiez-les vous-même dans GameLoop > Paramètres > Moteur.)'
 iDevice='Type d''appareil'; iLaptop='Ordinateur portable'; iDesktop='PC de bureau'; iAio='PC tout-en-un'; iVm='Machine virtuelle'
 iModel='Modèle'; iOS='Windows'; iUptime='Durée de fonctionnement'; iCpu='Processeur'; iRam='Mémoire'; iGpu='Graphismes'; iDisk='Stockage'
 iScreen='Écran'; iBattery='Batterie'; iVirt='Virtualisation'; iBoard='Carte mère'; iNet='Réseau'
 iOn='Activée'; iOff='Désactivée / inconnue'; iNone='Aucune'; iFree='libre'; iWear='usure'
 tStart='Test complet en cours (environ 20 secondes). N''utilisez pas le PC pendant ce temps...'
 tCpu1='Score CPU (un cœur)'; tCpuM='Score CPU (tous les cœurs)'; tMem='Vitesse de copie mémoire'
 tDiskW='Vitesse d''écriture disque'; tDiskR='Vitesse de lecture disque (approx.)'; tPing='Latence Internet'; tPingFail='Échec du test Internet'
 tDiskSkip='Test disque ignoré (espace libre insuffisant)'
 tHealth='--- Contrôles de santé ---'; tDiskHealth='Santé du disque'; tBatWear='Usure de la batterie'; tErrors='Erreurs système (7 derniers jours)'
 tWhea='Erreurs matérielles WHEA (7 derniers jours)'; tCrash='Arrêts inattendus (7 derniers jours)'
 tReady='--- Compatibilité GameLoop ---'; tDone='Test terminé.'
 spExc='Excellent'; spGood='Bon'; spSlow='Lent'
 rVirt='Virtualisation activée dans le BIOS'; rRam='8 Go de RAM ou plus'; rCpu='4 threads CPU ou plus'; rSsd='Le disque système est un SSD'
 rGpu='Carte graphique dédiée'; rSpace='20 Go ou plus libres sur le disque système'; rPower='Mode Performances élevées'; rFree='RAM libre actuellement : {0} Go'
 reportSaved='Rapport enregistré : {0}'
}
$S['es'] = @{
 title='EG GHOST''S'; lang='Idioma'; pkg='Paquete:'; port='Puerto ADB:'; chooseFolder='Elegir carpeta de GameLoop'
 tabTools='Herramientas'; tabInfo='Info del sistema'; tabTest='Prueba completa'
 b1='1) Limpiar caché'; b2='2) Copia de seguridad'; b3='3) Restaurar última copia'; b4='4) Reemplazar Active.sav'
 b5='5) Sugerir ajustes del emulador'; b6='6) Acelerar Windows'; b7='7) Cerrar apps bloqueadas'; b8='8) Apps que consumen más'; closeSel='Cerrar app seleccionada'
 refresh='Actualizar'; runTest='Ejecutar prueba completa'; saveReport='Guardar informe'
 ready='Listo. Ejecute como administrador para resultados completos. Inicie GameLoop antes de copiar/restaurar.'
 cleaning='Limpiando archivos temporales...'; cleaned='Temporales de Windows limpiados (~{0:N0} MB revisados; se omitieron archivos en uso).'; trimmed='Caché de apps del emulador limpiada.'
 adbNone='No se encontró adb.exe. Use «Elegir carpeta de GameLoop» arriba.'; autoFail='No se encontró la carpeta de GameLoop automáticamente.'
 trying='Probando puerto {0} ...'; connected='Conectado: {0}'
 noEmu='No se pudo acceder al emulador en ningún puerto. Inicie GameLoop, abra el juego una vez e inténtelo de nuevo.'
 backingUp='Copiando {0} ...'; backupSaved='Copia guardada en: {0}'; noBackup='No hay copias de seguridad.'; restored='Restaurado desde {0}. Reinicie el juego.'
 warnTitle='Advertencia'; savWarn='Modificar archivos del juego puede violar sus reglas y poner en riesgo su cuenta. Primero se hará una copia. ¿Continuar?'
 savDone='Listo. La copia original está en: {0}'
 noFrozen='No hay apps bloqueadas.'; closing='Cerrando: {0}'; powerSet='Plan de energía: Alto rendimiento.'
 startupHdr='Programas de inicio (desactive los innecesarios en Administrador de tareas > Inicio):'; closedSel='Cerrado: {0}'
 sugHdr='RAM: {0} GB | CPU: {1} ({2} hilos) | GPU: {3}'
 sugLow='RAM del emulador 1,5-2 GB, 2 núcleos, resolución 960x540, gráficos bajos'
 sugMid='RAM del emulador 3 GB, 4 núcleos, resolución 1280x720, gráficos medios'
 sugHigh='RAM del emulador 4 GB, 4-6 núcleos, resolución 1920x1080, gráficos altos'
 sugRender='Renderizado: {0}'; modeFast='Modo rápido (DirectX+)'; modeCompat='Modo compatible (OpenGL+)'
 sugNote='(Solo sugerencias. Cámbielas usted en GameLoop > Ajustes > Motor.)'
 iDevice='Tipo de equipo'; iLaptop='Portátil'; iDesktop='PC de escritorio'; iAio='PC todo en uno'; iVm='Máquina virtual'
 iModel='Modelo'; iOS='Windows'; iUptime='Tiempo encendido'; iCpu='Procesador'; iRam='Memoria'; iGpu='Gráficos'; iDisk='Almacenamiento'
 iScreen='Pantalla'; iBattery='Batería'; iVirt='Virtualización'; iBoard='Placa base'; iNet='Red'
 iOn='Activada'; iOff='Desactivada / desconocida'; iNone='Ninguna'; iFree='libres'; iWear='desgaste'
 tStart='Ejecutando prueba completa (unos 20 segundos). No use el equipo mientras tanto...'
 tCpu1='Puntuación CPU (un núcleo)'; tCpuM='Puntuación CPU (todos los núcleos)'; tMem='Velocidad de copia de memoria'
 tDiskW='Velocidad de escritura del disco'; tDiskR='Velocidad de lectura del disco (aprox.)'; tPing='Latencia de Internet'; tPingFail='Falló la prueba de Internet'
 tDiskSkip='Prueba de disco omitida (poco espacio libre)'
 tHealth='--- Comprobaciones de salud ---'; tDiskHealth='Salud del disco'; tBatWear='Desgaste de la batería'; tErrors='Errores del sistema (últimos 7 días)'
 tWhea='Errores de hardware WHEA (últimos 7 días)'; tCrash='Apagados inesperados (últimos 7 días)'
 tReady='--- Preparación para GameLoop ---'; tDone='Prueba finalizada.'
 spExc='Excelente'; spGood='Bueno'; spSlow='Lento'
 rVirt='Virtualización activada en la BIOS'; rRam='8 GB de RAM o más'; rCpu='4 o más hilos de CPU'; rSsd='El disco del sistema es SSD'
 rGpu='Tarjeta gráfica dedicada'; rSpace='20 GB o más libres en el disco del sistema'; rPower='Plan de alto rendimiento'; rFree='RAM libre ahora: {0} GB'
 reportSaved='Informe guardado: {0}'
}

# ---- emulator settings strings ----
$S['en'] += @{
 sMem='Memory (GB)'; sCores='Processor (cores)'; sRes='Emulator resolution'; sDpi='Screen DPI'; sRender='Rendering engine'
 sAA='Anti-aliasing'; sGameRes='Game resolution'; sQuality='Graphics quality'
 sGpu='Prioritize discrete graphics card'; sVsync='Vertical sync'
 sChecklist='Show / copy my settings'; sWm='Apply display size (Android)'; sWmReset='Reset display size'; sShader='Delete shader cache'
 sYes='Yes'; sNo='No'
 sRecDone='Recommended settings were filled in for this PC (RAM {0} GB, {1} threads). Change anything you like, then press "Show / copy my settings".'
 sChkHdr='Enter these in GameLoop > Settings (three-bar icon, top right), then restart GameLoop:'
 sCopied='(Copied to the clipboard.)'
 sApplyNote='Note: GameLoop keeps these values inside its own settings and I could not confirm where, so this tool does not write hidden files. It gives you the exact values to enter.'
 sWmDone='Android display set to {0} at {1} dpi. GameLoop may reset it when it restarts.'
 sWmResetDone='Android display size reset to default.'
 sShaderNoDir='GameLoop folder not found. Use "Choose GameLoop folder" first.'
 sShaderNone='No ShaderCache folder found.'
 sShaderRun='GameLoop is running. Close it completely first, then try again.'
 sShaderAsk='The GameLoop guide suggests deleting this folder on low-end PCs:\n{0}\nDelete it?'
 sShaderDone='Deleted: {0}'
}
$S['ar'] += @{
 sMem='الذاكرة (جيجا)'; sCores='المعالج (عدد الأنوية)'; sRes='دقة المحاكي'; sDpi='كثافة الشاشة DPI'; sRender='محرك العرض'
 sAA='تنعيم الحواف'; sGameRes='دقة اللعبة'; sQuality='جودة الرسومات'
 sGpu='أولوية كارت الشاشة المنفصل'; sVsync='المزامنة الرأسية'
 sChecklist='عرض / نسخ إعداداتي'; sWm='تطبيق حجم الشاشة (أندرويد)'; sWmReset='إعادة حجم الشاشة للأصل'; sShader='حذف كاش الشيدر'
 sYes='نعم'; sNo='لا'
 sRecDone='تم ملء الإعدادات المقترحة لجهازك (رام {0} جيجا، {1} خيط). عدّل ما تشاء ثم اضغط "عرض / نسخ إعداداتي".'
 sChkHdr='أدخل هذه القيم في GameLoop > الإعدادات (أيقونة الثلاث شرطات أعلى اليمين) ثم أعد تشغيل GameLoop:'
 sCopied='(تم النسخ إلى الحافظة.)'
 sApplyNote='ملاحظة: GameLoop يحتفظ بهذه القيم داخل إعداداته ولم أتمكن من تأكيد مكان تخزينها، لذلك لا تكتب الأداة ملفات خفية. وهي تعطيك القيم الدقيقة لتدخلها بنفسك.'
 sWmDone='تم ضبط شاشة أندرويد على {0} بكثافة {1}. قد يعيدها GameLoop للأصل عند إعادة التشغيل.'
 sWmResetDone='تمت إعادة حجم شاشة أندرويد للأصل.'
 sShaderNoDir='لم يتم العثور على مجلد GameLoop. استخدم "اختيار مجلد GameLoop" أولًا.'
 sShaderNone='لا يوجد مجلد ShaderCache.'
 sShaderRun='GameLoop يعمل الآن. أغلقه تمامًا ثم حاول مجددًا.'
 sShaderAsk='دليل GameLoop يقترح حذف هذا المجلد على الأجهزة الضعيفة:\n{0}\nهل تريد حذفه؟'
 sShaderDone='تم الحذف: {0}'
}
$S['fr'] += @{
 sMem='Mémoire (Go)'; sCores='Processeur (cœurs)'; sRes='Résolution de l''émulateur'; sDpi='DPI de l''écran'; sRender='Moteur de rendu'
 sAA='Anticrénelage'; sGameRes='Résolution du jeu'; sQuality='Qualité graphique'
 sGpu='Priorité à la carte graphique dédiée'; sVsync='Synchronisation verticale'
 sChecklist='Afficher / copier mes réglages'; sWm='Appliquer la taille d''écran (Android)'; sWmReset='Réinitialiser la taille d''écran'; sShader='Supprimer le cache des shaders'
 sYes='Oui'; sNo='Non'
 sRecDone='Réglages recommandés remplis pour ce PC (RAM {0} Go, {1} threads). Modifiez ce que vous voulez, puis cliquez sur « Afficher / copier mes réglages ».'
 sChkHdr='Saisissez ces valeurs dans GameLoop > Paramètres (icône à trois barres, en haut à droite), puis redémarrez GameLoop :'
 sCopied='(Copié dans le presse-papiers.)'
 sApplyNote='Remarque : GameLoop garde ces valeurs dans ses propres paramètres et je n''ai pas pu confirmer où ; cet outil n''écrit donc aucun fichier caché. Il vous donne les valeurs exactes à saisir.'
 sWmDone='Affichage Android réglé sur {0} à {1} dpi. GameLoop peut le réinitialiser au redémarrage.'
 sWmResetDone='Taille d''écran Android réinitialisée.'
 sShaderNoDir='Dossier GameLoop introuvable. Utilisez d''abord « Choisir le dossier GameLoop ».'
 sShaderNone='Aucun dossier ShaderCache trouvé.'
 sShaderRun='GameLoop est en cours d''exécution. Fermez-le complètement puis réessayez.'
 sShaderAsk='Le guide de GameLoop suggère de supprimer ce dossier sur les PC modestes :\n{0}\nLe supprimer ?'
 sShaderDone='Supprimé : {0}'
}
$S['es'] += @{
 sMem='Memoria (GB)'; sCores='Procesador (núcleos)'; sRes='Resolución del emulador'; sDpi='DPI de pantalla'; sRender='Motor de renderizado'
 sAA='Antialiasing'; sGameRes='Resolución del juego'; sQuality='Calidad gráfica'
 sGpu='Priorizar tarjeta gráfica dedicada'; sVsync='Sincronización vertical'
 sChecklist='Mostrar / copiar mis ajustes'; sWm='Aplicar tamaño de pantalla (Android)'; sWmReset='Restablecer tamaño de pantalla'; sShader='Borrar caché de shaders'
 sYes='Sí'; sNo='No'
 sRecDone='Se rellenaron los ajustes recomendados para este PC (RAM {0} GB, {1} hilos). Cambie lo que quiera y pulse «Mostrar / copiar mis ajustes».'
 sChkHdr='Introduzca estos valores en GameLoop > Ajustes (icono de tres barras, arriba a la derecha) y reinicie GameLoop:'
 sCopied='(Copiado al portapapeles.)'
 sApplyNote='Nota: GameLoop guarda estos valores en sus propios ajustes y no pude confirmar dónde, así que esta herramienta no escribe archivos ocultos. Le da los valores exactos para introducir.'
 sWmDone='Pantalla de Android ajustada a {0} a {1} dpi. GameLoop puede restablecerla al reiniciar.'
 sWmResetDone='Tamaño de pantalla de Android restablecido.'
 sShaderNoDir='No se encontró la carpeta de GameLoop. Use primero «Elegir carpeta de GameLoop».'
 sShaderNone='No se encontró ninguna carpeta ShaderCache.'
 sShaderRun='GameLoop está en ejecución. Ciérrelo por completo e inténtelo de nuevo.'
 sShaderAsk='La guía de GameLoop sugiere borrar esta carpeta en PC modestos:\n{0}\n¿Borrarla?'
 sShaderDone='Borrado: {0}'
}

function T {
    param($k)
    $v = $S[$script:lang][$k]
    if (-not $v) { $v = $S['en'][$k] }
    if ($args.Count -gt 0) { $v = $v -f $args }
    return $v
}

# ---- extra strings (sections, overlay, safety) ----
$S['en'] += @{
 tabEmu='GameLoop'; tabSys='Windows'; tabMon='Overlay'; tabSafe='Safety'
 eClean='Clean emulator cache'; eBackup='Backup game files'; eRestore='Restore last backup'; eSuggest='Suggest emulator settings'
 eSav='Replace Active.sav'; eAdvHdr='Advanced (at your own risk)'; chkAdv='I understand this can get my account banned'
 wClean='Clean Windows temp files'; wPerf='High performance mode'; wBalanced='Back to Balanced mode'; wGame='Enable Windows Game Mode'
 wKill='Close frozen apps'; wList='Show heavy apps'
 previewAsk='About {0:N0} MB of temporary files can be cleaned. Continue?'; cleanedWin='Windows temp files cleaned.'
 gameModeOn='Windows Game Mode enabled.'; balancedSet='Power plan set to Balanced.'
 gameRunning='The game is running. Close it first (safer for your account), then try again.'
 oTarget='App to watch:'; oAuto='(Auto)'; oFps='Show FPS (needs PresentMon.exe in the tool folder)'; oCorner='Corner:'
 oCorners='Top left|Top right|Bottom left|Bottom right'; oStart='Start overlay'; oStop='Stop overlay'; oRefresh='Refresh list'
 oStarted='Overlay started.'; oStopped='Overlay stopped.'
 oNoPM='FPS is off: put PresentMon.exe (official, from the PresentMon GitHub page) in the same folder as this tool.'
 oPmFail='PresentMon could not start. Run the tool as Administrator.'
 oNote='Shows over windowed / borderless apps (exclusive fullscreen hides it). It is a separate click-through window and does not touch the game.'
 safetyText='How this tool stays clean:\n- It never injects code into, reads the memory of, or hooks any game or emulator process.\n- It installs no driver and no background service. Everything stops when you close it (only exception: firewall block rules you create with the update-block button; the unblock button removes them).\n- It talks to the emulator only through ADB (the official Android debug bridge), and only when you press a button.\n- The overlay is a separate window. FPS comes from PresentMon (Windows ETW events), not from hooking the game.\n- Anti-cheat and game-protection processes are never listed, closed or touched.\n\nHonest limits:\n- Nobody can promise that an antivirus or an anti-cheat will never flag a tool. Game companies set their own rules.\n- Replacing game files (Active.sav) is the one feature that can get an account banned. It is hidden by default. Do not use it on an account you care about.\n- If Windows Defender flags the file, read the source (it is plain text) and you can report it as a false positive at microsoft.com/wdsi/filesubmission.\n- In ranked or competitive modes, keep the overlay off to be extra safe.\n- Risky actions (marked with (!)) always ask for your confirmation first. You are responsible for the result.'
}
$S['ar'] += @{
 tabEmu='GameLoop'; tabSys='ويندوز'; tabMon='مؤشرات الأداء'; tabSafe='الأمان'
 eClean='تنظيف كاش المحاكي'; eBackup='نسخ احتياطي لملفات اللعبة'; eRestore='استرجاع آخر نسخة'; eSuggest='اقتراح إعدادات المحاكي'
 eSav='استبدال Active.sav'; eAdvHdr='متقدّم (على مسؤوليتك)'; chkAdv='أفهم أن هذا قد يعرّض حسابي للحظر'
 wClean='تنظيف ملفات ويندوز المؤقتة'; wPerf='وضع الأداء العالي'; wBalanced='الرجوع للوضع المتوازن'; wGame='تفعيل وضع الألعاب في ويندوز'
 wKill='إغلاق البرامج المعلّقة'; wList='عرض البرامج الثقيلة'
 previewAsk='يمكن تنظيف حوالي {0:N0} ميجابايت من الملفات المؤقتة. هل تريد المتابعة؟'; cleanedWin='تم تنظيف ملفات ويندوز المؤقتة.'
 gameModeOn='تم تفعيل وضع الألعاب في ويندوز.'; balancedSet='تم ضبط خطة الطاقة على الوضع المتوازن.'
 gameRunning='اللعبة تعمل الآن. أغلقها أولًا (أأمن لحسابك) ثم حاول مجددًا.'
 oTarget='البرنامج المراقَب:'; oAuto='(تلقائي)'; oFps='عرض الفريمات (يحتاج PresentMon.exe في مجلد الأداة)'; oCorner='الزاوية:'
 oCorners='أعلى اليسار|أعلى اليمين|أسفل اليسار|أسفل اليمين'; oStart='تشغيل العرض'; oStop='إيقاف العرض'; oRefresh='تحديث القائمة'
 oStarted='تم تشغيل العرض.'; oStopped='تم إيقاف العرض.'
 oNoPM='الفريمات متوقفة: ضع PresentMon.exe (الرسمي من صفحة PresentMon على GitHub) في نفس مجلد الأداة.'
 oPmFail='تعذّر تشغيل PresentMon. شغّل الأداة كمسؤول.'
 oNote='يظهر فوق البرامج العادية أو ملء الشاشة بدون إطار (ملء الشاشة الحصري يخفيه). هو نافذة منفصلة لا تتفاعل مع الماوس ولا تلمس اللعبة.'
 safetyText='كيف تبقى الأداة نظيفة:\n- لا تحقن كودًا ولا تقرأ ذاكرة ولا تتصل (hook) بأي لعبة أو محاكي.\n- لا تثبّت تعريفًا (Driver) ولا خدمة في الخلفية. كل شيء يتوقف عند إغلاقها (الاستثناء الوحيد: قواعد حظر الجدار الناري التي تنشئها بزر حظر التحديث، ويزيلها زر السماح بالتحديث).\n- تتحدث مع المحاكي عبر ADB فقط (الجسر الرسمي لأندرويد)، وفقط عند ضغطك على زر.\n- العرض نافذة منفصلة. الفريمات تأتي من PresentMon (أحداث ETW في ويندوز) وليس من التدخل في اللعبة.\n- برامج الحماية من الغش وحماية الألعاب لا تُعرض ولا تُغلق ولا تُلمس أبدًا.\n\nحدود يجب أن تعرفها:\n- لا أحد يضمن أن مضاد فيروسات أو نظام حماية ألعاب لن يعتبر أداة ما مشبوهة. شركات الألعاب تضع قواعدها بنفسها.\n- استبدال ملفات اللعبة (Active.sav) هو الميزة الوحيدة التي قد تؤدي لحظر الحساب. وهي مخفية افتراضيًا. لا تستخدمها على حساب يهمك.\n- لو أشار Windows Defender للملف، اقرأ الكود (نص عادي) ويمكنك الإبلاغ عنه كإنذار خاطئ على microsoft.com/wdsi/filesubmission.\n- في الأوضاع التنافسية أو المصنّفة، أوقف العرض للأمان الإضافي.\n- الإجراءات الخطرة (المعلّمة بعلامة (!)) تطلب موافقتك دائمًا أولًا، وأنت المسؤول عن النتيجة.'
}
$S['fr'] += @{
 tabEmu='GameLoop'; tabSys='Windows'; tabMon='Overlay'; tabSafe='Sécurité'
 eClean='Vider le cache de l''émulateur'; eBackup='Sauvegarder les fichiers du jeu'; eRestore='Restaurer la dernière sauvegarde'; eSuggest='Suggérer les réglages'
 eSav='Remplacer Active.sav'; eAdvHdr='Avancé (à vos risques)'; chkAdv='Je comprends que cela peut faire bannir mon compte'
 wClean='Nettoyer les fichiers temporaires'; wPerf='Mode hautes performances'; wBalanced='Retour au mode Équilibré'; wGame='Activer le Mode Jeu de Windows'
 wKill='Fermer les applis bloquées'; wList='Applis gourmandes'
 previewAsk='Environ {0:N0} Mo de fichiers temporaires peuvent être nettoyés. Continuer ?'; cleanedWin='Fichiers temporaires Windows nettoyés.'
 gameModeOn='Mode Jeu de Windows activé.'; balancedSet='Mode d''alimentation : Équilibré.'
 gameRunning='Le jeu est en cours. Fermez-le d''abord (plus sûr pour votre compte), puis réessayez.'
 oTarget='Appli à surveiller :'; oAuto='(Auto)'; oFps='Afficher les FPS (PresentMon.exe requis dans le dossier de l''outil)'; oCorner='Coin :'
 oCorners='Haut gauche|Haut droite|Bas gauche|Bas droite'; oStart='Lancer l''overlay'; oStop='Arrêter l''overlay'; oRefresh='Actualiser la liste'
 oStarted='Overlay lancé.'; oStopped='Overlay arrêté.'
 oNoPM='FPS désactivés : placez PresentMon.exe (officiel, depuis la page GitHub de PresentMon) dans le même dossier que cet outil.'
 oPmFail='PresentMon n''a pas pu démarrer. Lancez l''outil en administrateur.'
 oNote='S''affiche au-dessus des applis en fenêtre ou sans bordure (le plein écran exclusif le masque). C''est une fenêtre séparée, insensible à la souris, qui ne touche pas au jeu.'
 safetyText='Pourquoi cet outil reste propre :\n- Il n''injecte jamais de code, ne lit pas la mémoire et ne s''accroche à aucun jeu ni émulateur.\n- Il n''installe ni pilote ni service en arrière-plan. Tout s''arrête à la fermeture (seule exception : les règles de blocage du pare-feu créées avec le bouton de blocage des mises à jour, supprimables avec le bouton de déblocage).\n- Il parle à l''émulateur uniquement via ADB (le pont de débogage officiel d''Android), et seulement quand vous cliquez.\n- L''overlay est une fenêtre séparée. Les FPS viennent de PresentMon (événements ETW de Windows), pas d''un accrochage au jeu.\n- Les processus anti-triche et de protection des jeux ne sont jamais listés, fermés ni touchés.\n\nLimites honnêtes :\n- Personne ne peut promettre qu''un antivirus ou un anti-triche ne signalera jamais un outil. Les éditeurs de jeux fixent leurs règles.\n- Remplacer des fichiers du jeu (Active.sav) est la seule fonction pouvant faire bannir un compte. Elle est masquée par défaut. Ne l''utilisez pas sur un compte important.\n- Si Windows Defender signale le fichier, lisez le code (texte simple) et vous pouvez le signaler comme faux positif sur microsoft.com/wdsi/filesubmission.\n- En mode classé ou compétitif, laissez l''overlay désactivé par prudence.\n- Les actions risquées (marquées (!)) demandent toujours votre confirmation d''abord. Vous êtes responsable du résultat.'
}
$S['es'] += @{
 tabEmu='GameLoop'; tabSys='Windows'; tabMon='Overlay'; tabSafe='Seguridad'
 eClean='Limpiar caché del emulador'; eBackup='Copia de los archivos del juego'; eRestore='Restaurar última copia'; eSuggest='Sugerir ajustes del emulador'
 eSav='Reemplazar Active.sav'; eAdvHdr='Avanzado (bajo su riesgo)'; chkAdv='Entiendo que esto puede causar el baneo de mi cuenta'
 wClean='Limpiar temporales de Windows'; wPerf='Modo de alto rendimiento'; wBalanced='Volver al modo Equilibrado'; wGame='Activar el Modo Juego de Windows'
 wKill='Cerrar apps bloqueadas'; wList='Apps que consumen más'
 previewAsk='Se pueden limpiar unos {0:N0} MB de archivos temporales. ¿Continuar?'; cleanedWin='Temporales de Windows limpiados.'
 gameModeOn='Modo Juego de Windows activado.'; balancedSet='Plan de energía: Equilibrado.'
 gameRunning='El juego está en ejecución. Ciérrelo primero (más seguro para su cuenta) e inténtelo de nuevo.'
 oTarget='App a vigilar:'; oAuto='(Auto)'; oFps='Mostrar FPS (requiere PresentMon.exe en la carpeta de la herramienta)'; oCorner='Esquina:'
 oCorners='Arriba izquierda|Arriba derecha|Abajo izquierda|Abajo derecha'; oStart='Iniciar overlay'; oStop='Detener overlay'; oRefresh='Actualizar lista'
 oStarted='Overlay iniciado.'; oStopped='Overlay detenido.'
 oNoPM='FPS desactivados: ponga PresentMon.exe (oficial, de la página de GitHub de PresentMon) en la misma carpeta que esta herramienta.'
 oPmFail='PresentMon no pudo iniciarse. Ejecute la herramienta como administrador.'
 oNote='Se muestra sobre apps en ventana o sin bordes (el pantalla completa exclusivo lo oculta). Es una ventana separada, sin interacción con el ratón, que no toca el juego.'
 safetyText='Cómo se mantiene limpia esta herramienta:\n- Nunca inyecta código, lee la memoria ni se engancha a ningún juego o emulador.\n- No instala controladores ni servicios en segundo plano. Todo se detiene al cerrarla (única excepción: las reglas de bloqueo del cortafuegos que cree con el botón de bloqueo de actualizaciones; el botón de desbloqueo las quita).\n- Habla con el emulador solo mediante ADB (el puente oficial de depuración de Android), y solo cuando pulsa un botón.\n- El overlay es una ventana separada. Los FPS vienen de PresentMon (eventos ETW de Windows), no de enganchar el juego.\n- Los procesos anti-trampas y de protección de juegos nunca se listan, cierran ni tocan.\n\nLímites honestos:\n- Nadie puede prometer que un antivirus o un anti-trampas nunca marcará una herramienta. Las empresas de juegos fijan sus reglas.\n- Reemplazar archivos del juego (Active.sav) es la única función que puede causar el baneo de una cuenta. Está oculta por defecto. No la use en una cuenta importante.\n- Si Windows Defender marca el archivo, lea el código (texto plano) y puede reportarlo como falso positivo en microsoft.com/wdsi/filesubmission.\n- En modos clasificatorios o competitivos, mantenga el overlay desactivado por seguridad.\n- Las acciones de riesgo (marcadas con (!)) siempre piden su confirmación primero. Usted es responsable del resultado.'
}

# ---- extra strings (profiles, logging) ----
$S['en'] += @{
 pHdr='Profiles:'; pSave='Save profile'; pLoad='Load profile'; pDelete='Delete profile'
 pName='Profile name (for example: GameLoop main):'; pSaved='Profile saved: {0}'; pLoaded='Profile loaded: {0}'; pDeleted='Profile deleted: {0}'
 pNone='Choose a saved profile first.'
 oLog='Save a log file (CSV) of temperature and FPS'; oOpenLogs='Open logs folder'; oLogOn='Logging to: {0}'
}
$S['ar'] += @{
 pHdr='البروفايلات:'; pSave='حفظ بروفايل'; pLoad='تحميل بروفايل'; pDelete='حذف بروفايل'
 pName='اسم البروفايل (مثال: GameLoop الأساسي):'; pSaved='تم حفظ البروفايل: {0}'; pLoaded='تم تحميل البروفايل: {0}'; pDeleted='تم حذف البروفايل: {0}'
 pNone='اختر بروفايل محفوظ أولًا.'
 oLog='حفظ ملف سجل (CSV) للحرارة والفريمات'; oOpenLogs='فتح مجلد السجلات'; oLogOn='التسجيل في: {0}'
}
$S['fr'] += @{
 pHdr='Profils :'; pSave='Enregistrer le profil'; pLoad='Charger le profil'; pDelete='Supprimer le profil'
 pName='Nom du profil (par exemple : GameLoop principal) :'; pSaved='Profil enregistré : {0}'; pLoaded='Profil chargé : {0}'; pDeleted='Profil supprimé : {0}'
 pNone='Choisissez d''abord un profil enregistré.'
 oLog='Enregistrer un journal (CSV) de la température et des FPS'; oOpenLogs='Ouvrir le dossier des journaux'; oLogOn='Journal dans : {0}'
}
$S['es'] += @{
 pHdr='Perfiles:'; pSave='Guardar perfil'; pLoad='Cargar perfil'; pDelete='Eliminar perfil'
 pName='Nombre del perfil (por ejemplo: GameLoop principal):'; pSaved='Perfil guardado: {0}'; pLoaded='Perfil cargado: {0}'; pDeleted='Perfil eliminado: {0}'
 pNone='Elija primero un perfil guardado.'
 oLog='Guardar un registro (CSV) de temperatura y FPS'; oOpenLogs='Abrir carpeta de registros'; oLogOn='Registrando en: {0}'
}

# ---- learn mode + adb hint strings ----
$S['en'] += @{
 lrnSnap='Learn: 1) snapshot'; lrnDiff='Learn: 2) what changed?'
 lrnTaken='Snapshot taken. Now change the GameLoop settings you want me to learn (use distinctive values and write down what you chose), save them there, then press "Learn: 2". A report file will be saved on your Desktop.'
 lrnNoSnap='Take a snapshot first (Learn: 1).'
 lrnHdr='Changes found since the snapshot (read-only scan; review before sharing):'
 lrnNone='No registry or settings-file changes found. GameLoop may keep this setting somewhere this tool cannot read.'
 adbHint='If it keeps failing: in GameLoop open Settings > Basic, turn on "adb Debugging", then restart GameLoop.'
}
$S['ar'] += @{
 lrnSnap='تعلّم: 1) لقطة'; lrnDiff='تعلّم: 2) ما الذي تغيّر؟'
 lrnTaken='تم أخذ اللقطة. الآن غيّر في GameLoop الإعدادات التي تريدني أن أتعلمها (استخدم قيمًا مميزة واكتب ما اخترته)، واحفظ، ثم اضغط "تعلّم: 2". سيُحفظ تقرير على سطح المكتب.'
 lrnNoSnap='خذ لقطة أولًا (تعلّم: 1).'
 lrnHdr='التغييرات منذ اللقطة (فحص للقراءة فقط، راجعها قبل مشاركتها):'
 lrnNone='لا توجد تغييرات في السجل أو ملفات الإعدادات. ربما يحفظ GameLoop هذا الإعداد في مكان لا تستطيع الأداة قراءته.'
 adbHint='لو استمر الفشل: افتح GameLoop > الإعدادات > الأساسي، فعّل "adb Debugging" ثم أعد تشغيل GameLoop.'
}
$S['fr'] += @{
 lrnSnap='Apprendre : 1) instantané'; lrnDiff='Apprendre : 2) qu''est-ce qui a changé ?'
 lrnTaken='Instantané pris. Changez maintenant dans GameLoop les réglages à apprendre (valeurs distinctives, notez vos choix), enregistrez, puis cliquez sur « Apprendre : 2 ». Un rapport sera enregistré sur le Bureau.'
 lrnNoSnap='Prenez d''abord un instantané (Apprendre : 1).'
 lrnHdr='Changements depuis l''instantané (lecture seule, à vérifier avant de partager) :'
 lrnNone='Aucun changement dans le registre ou les fichiers de réglages. GameLoop garde peut-être ce réglage dans un endroit illisible pour cet outil.'
 adbHint='Si cela échoue encore : dans GameLoop, ouvrez Paramètres > Basique, activez « adb Debugging », puis redémarrez GameLoop.'
}
$S['es'] += @{
 lrnSnap='Aprender: 1) captura'; lrnDiff='Aprender: 2) ¿qué cambió?'
 lrnTaken='Captura hecha. Ahora cambie en GameLoop los ajustes que quiere que aprenda (valores distintivos; anote lo que elija), guarde y pulse «Aprender: 2». Se guardará un informe en el Escritorio.'
 lrnNoSnap='Haga primero una captura (Aprender: 1).'
 lrnHdr='Cambios desde la captura (solo lectura; revíselos antes de compartirlos):'
 lrnNone='No hay cambios en el registro ni en archivos de ajustes. Puede que GameLoop guarde este ajuste en un lugar que la herramienta no puede leer.'
 adbHint='Si sigue fallando: en GameLoop abra Ajustes > Básico, active «adb Debugging» y reinicie GameLoop.'
}

# ---- update block, settings backup, learn report strings ----
$S['en'] += @{
 bBlockUpd='Block GameLoop auto-update'; bAllowUpd='Allow GameLoop updates again'; bSetBackup='Save settings backup'; bSetRestore='Restore settings backup (undo)'
 updNone='No separate updater program was found in the GameLoop folder, so nothing was blocked. GameLoop may update from inside its main program; this tool will not block that because it would also break the game store.'
 updBlocked='Blocked internet access for: {0}'; updAllowed='Removed {0} block rule(s). GameLoop can update again.'; updNoRules='This tool has no block rules to remove.'
 updFail='Could not change the firewall. Run the tool as Administrator.'
 setBackedUp='Settings backup saved: {0} ({1} registry file, {2} settings files). Game data was not touched.'
 setNoBackup='No settings backup found. Press "Save settings backup" first.'
 setAsk='Restore the settings saved on {0}? Current settings will be replaced. Games and game data are not touched.'
 setRestored='Settings restored from {0}. Start GameLoop again.'
 setRunning='GameLoop is running. Close GameLoop completely first, then try again.'
 learnSaved='Report saved: {0}'
}
$S['ar'] += @{
 bBlockUpd='حظر التحديث التلقائي لـ GameLoop'; bAllowUpd='السماح بتحديث GameLoop مجددًا'; bSetBackup='حفظ نسخة من الإعدادات'; bSetRestore='استرجاع نسخة الإعدادات (تراجع)'
 updNone='لم يتم العثور على برنامج تحديث منفصل في مجلد GameLoop، لذلك لم يتم حظر شيء. قد يحدّث GameLoop نفسه من داخل برنامجه الرئيسي، ولن تحظر الأداة ذلك لأنه سيعطّل متجر الألعاب أيضًا.'
 updBlocked='تم حظر الإنترنت عن: {0}'; updAllowed='تمت إزالة {0} من قواعد الحظر. يمكن لـ GameLoop التحديث مجددًا.'; updNoRules='لا توجد قواعد حظر من هذه الأداة لإزالتها.'
 updFail='تعذّر تعديل الجدار الناري. شغّل الأداة كمسؤول.'
 setBackedUp='تم حفظ نسخة الإعدادات: {0} (ملفات السجل: {1}، ملفات الإعدادات: {2}). لم يتم لمس بيانات الألعاب.'
 setNoBackup='لا توجد نسخة إعدادات. اضغط "حفظ نسخة من الإعدادات" أولًا.'
 setAsk='استرجاع الإعدادات المحفوظة بتاريخ {0}؟ سيتم استبدال الإعدادات الحالية. الألعاب وبياناتها لن تُلمس.'
 setRestored='تم استرجاع الإعدادات من {0}. شغّل GameLoop من جديد.'
 setRunning='GameLoop يعمل الآن. أغلقه تمامًا أولًا ثم حاول مجددًا.'
 learnSaved='تم حفظ التقرير: {0}'
}
$S['fr'] += @{
 bBlockUpd='Bloquer la mise à jour auto de GameLoop'; bAllowUpd='Autoriser à nouveau les mises à jour'; bSetBackup='Sauvegarder les réglages'; bSetRestore='Restaurer les réglages (annuler)'
 updNone='Aucun programme de mise à jour séparé trouvé dans le dossier GameLoop, rien n''a été bloqué. GameLoop peut se mettre à jour depuis son programme principal ; l''outil ne le bloque pas car cela casserait aussi la boutique de jeux.'
 updBlocked='Accès Internet bloqué pour : {0}'; updAllowed='{0} règle(s) de blocage supprimée(s). GameLoop peut se mettre à jour à nouveau.'; updNoRules='Cet outil n''a aucune règle de blocage à supprimer.'
 updFail='Impossible de modifier le pare-feu. Lancez l''outil en administrateur.'
 setBackedUp='Sauvegarde des réglages enregistrée : {0} ({1} fichier registre, {2} fichiers de réglages). Les données de jeu n''ont pas été touchées.'
 setNoBackup='Aucune sauvegarde de réglages. Cliquez d''abord sur « Sauvegarder les réglages ».'
 setAsk='Restaurer les réglages enregistrés le {0} ? Les réglages actuels seront remplacés. Les jeux et leurs données ne sont pas touchés.'
 setRestored='Réglages restaurés depuis {0}. Relancez GameLoop.'
 setRunning='GameLoop est en cours d''exécution. Fermez-le complètement, puis réessayez.'
 learnSaved='Rapport enregistré : {0}'
}
$S['es'] += @{
 bBlockUpd='Bloquear actualización automática de GameLoop'; bAllowUpd='Permitir actualizaciones de nuevo'; bSetBackup='Guardar copia de ajustes'; bSetRestore='Restaurar copia de ajustes (deshacer)'
 updNone='No se encontró un programa de actualización separado en la carpeta de GameLoop, por lo que no se bloqueó nada. GameLoop puede actualizarse desde su programa principal; la herramienta no lo bloquea porque también rompería la tienda de juegos.'
 updBlocked='Acceso a Internet bloqueado para: {0}'; updAllowed='Se quitaron {0} regla(s) de bloqueo. GameLoop puede actualizarse de nuevo.'; updNoRules='Esta herramienta no tiene reglas de bloqueo que quitar.'
 updFail='No se pudo modificar el cortafuegos. Ejecute la herramienta como administrador.'
 setBackedUp='Copia de ajustes guardada: {0} ({1} archivo de registro, {2} archivos de ajustes). No se tocaron los datos de los juegos.'
 setNoBackup='No hay copia de ajustes. Pulse primero «Guardar copia de ajustes».'
 setAsk='¿Restaurar los ajustes guardados el {0}? Los ajustes actuales se reemplazarán. Los juegos y sus datos no se tocan.'
 setRestored='Ajustes restaurados desde {0}. Inicie GameLoop de nuevo.'
 setRunning='GameLoop está en ejecución. Ciérrelo por completo e inténtelo de nuevo.'
 learnSaved='Informe guardado: {0}'
}

# ---- risk warnings (user accepts responsibility) ----
$S['en'] += @{
 riskTitle='Risk warning'; riskAgree='I understand the risk and accept responsibility'; riskCancel='Cancel'
 riskRemember='Do not ask again until I close the tool'
 riskFoot='This tool and its author are not responsible for any loss, ban or suspension. You use this feature at your own risk.'
 riskSav='DANGER: replacing Active.sav changes a game file. Game protection may treat this as cheating, and your account can be banned or suspended. A backup of the original is taken first, but a ban cannot be undone. Do not use this on an account you care about.'
 riskGameFiles='WARNING: this writes files into the game data folder. If the backup was modified, or the game protection dislikes it, your account can be banned or suspended.'
 riskDisplay='WARNING: this changes the emulator screen size and DPI, which the game can read. Some games react to unusual values. It can be reversed with the reset button, but a ban cannot be undone.'
 riskFps='WARNING: the FPS counter uses a separate monitoring program (PresentMon). It does not touch the game, but some game protections may react to overlays or monitoring tools. Avoid it in ranked or competitive modes.'
 riskUpd='WARNING: blocking updates keeps an old GameLoop version. Games may refuse to run on an outdated emulator, and old versions may miss security fixes. You can unblock at any time.'
}
$S['ar'] += @{
 riskTitle='تحذير من المخاطر'; riskAgree='أفهم المخاطرة وأتحمّل المسؤولية'; riskCancel='إلغاء'
 riskRemember='لا تسألني مرة أخرى حتى أغلق الأداة'
 riskFoot='هذه الأداة وصاحبها غير مسؤولين عن أي خسارة أو حظر أو إيقاف للحساب. استخدامك لهذه الميزة على مسؤوليتك الكاملة.'
 riskSav='خطر: استبدال Active.sav يعدّل ملفًا من ملفات اللعبة. قد تعتبره حماية اللعبة غشًا، وقد يُحظر حسابك أو يُوقف. يتم أخذ نسخة من الأصلي أولًا، لكن الحظر لا يمكن التراجع عنه. لا تستخدمه على حساب يهمك.'
 riskGameFiles='تحذير: هذا يكتب ملفات داخل مجلد بيانات اللعبة. إذا تم تعديل النسخة الاحتياطية أو لم تقبله حماية اللعبة، قد يُحظر حسابك أو يُوقف.'
 riskDisplay='تحذير: هذا يغيّر حجم شاشة المحاكي وكثافتها (DPI) التي تستطيع اللعبة قراءتها. بعض الألعاب تتفاعل مع القيم غير المعتادة. يمكن التراجع بزر الإعادة، لكن الحظر لا يمكن التراجع عنه.'
 riskFps='تحذير: عدّاد الفريمات يستخدم برنامج مراقبة منفصل (PresentMon). لا يلمس اللعبة، لكن بعض حمايات الألعاب قد تتفاعل مع العرض أو أدوات المراقبة. تجنبه في الأوضاع التنافسية.'
 riskUpd='تحذير: حظر التحديث يُبقي نسخة قديمة من GameLoop. قد ترفض الألعاب العمل على محاكي قديم، وقد تفتقد النسخ القديمة إصلاحات أمنية. يمكنك إلغاء الحظر في أي وقت.'
}
$S['fr'] += @{
 riskTitle='Avertissement de risque'; riskAgree='Je comprends le risque et j''assume la responsabilité'; riskCancel='Annuler'
 riskRemember='Ne plus demander jusqu''à la fermeture de l''outil'
 riskFoot='Cet outil et son auteur déclinent toute responsabilité en cas de perte, bannissement ou suspension. Vous utilisez cette fonction à vos propres risques.'
 riskSav='DANGER : remplacer Active.sav modifie un fichier du jeu. La protection du jeu peut y voir de la triche et votre compte peut être banni ou suspendu. Une sauvegarde de l''original est faite avant, mais un bannissement est irréversible. Ne l''utilisez pas sur un compte important.'
 riskGameFiles='ATTENTION : cela écrit des fichiers dans le dossier de données du jeu. Si la sauvegarde a été modifiée, ou si la protection du jeu n''aime pas cela, votre compte peut être banni ou suspendu.'
 riskDisplay='ATTENTION : cela change la taille d''écran et le DPI de l''émulateur, que le jeu peut lire. Certains jeux réagissent aux valeurs inhabituelles. C''est réversible avec le bouton de réinitialisation, mais un bannissement est irréversible.'
 riskFps='ATTENTION : le compteur de FPS utilise un programme de surveillance séparé (PresentMon). Il ne touche pas au jeu, mais certaines protections peuvent réagir aux overlays ou outils de surveillance. Évitez-le en mode classé ou compétitif.'
 riskUpd='ATTENTION : bloquer les mises à jour garde une ancienne version de GameLoop. Les jeux peuvent refuser de fonctionner sur un émulateur obsolète, et les anciennes versions peuvent manquer de correctifs de sécurité. Vous pouvez débloquer à tout moment.'
}
$S['es'] += @{
 riskTitle='Advertencia de riesgo'; riskAgree='Entiendo el riesgo y asumo la responsabilidad'; riskCancel='Cancelar'
 riskRemember='No volver a preguntar hasta cerrar la herramienta'
 riskFoot='Esta herramienta y su autor no se hacen responsables de pérdidas, baneos ni suspensiones. Usted usa esta función bajo su propio riesgo.'
 riskSav='PELIGRO: reemplazar Active.sav modifica un archivo del juego. La protección del juego puede considerarlo trampa y su cuenta puede ser baneada o suspendida. Antes se hace una copia del original, pero un baneo no se puede deshacer. No lo use en una cuenta que le importe.'
 riskGameFiles='ADVERTENCIA: esto escribe archivos en la carpeta de datos del juego. Si la copia fue modificada, o si la protección del juego lo rechaza, su cuenta puede ser baneada o suspendida.'
 riskDisplay='ADVERTENCIA: esto cambia el tamaño de pantalla y el DPI del emulador, que el juego puede leer. Algunos juegos reaccionan a valores inusuales. Es reversible con el botón de restablecer, pero un baneo no se puede deshacer.'
 riskFps='ADVERTENCIA: el contador de FPS usa un programa de monitoreo aparte (PresentMon). No toca el juego, pero algunas protecciones pueden reaccionar a overlays o herramientas de monitoreo. Evítelo en modos clasificatorios o competitivos.'
 riskUpd='ADVERTENCIA: bloquear las actualizaciones mantiene una versión antigua de GameLoop. Los juegos pueden negarse a funcionar en un emulador desactualizado y las versiones antiguas pueden carecer de correcciones de seguridad. Puede desbloquear en cualquier momento.'
}

# ---- GameLoop sub-section names ----
$S['en'] += @{ subSet='Settings'; subData='Cache & game data'; subUpd='Updates & backup'; subLrn='Learn' }
$S['ar'] += @{ subSet='الإعدادات'; subData='الكاش وبيانات اللعبة'; subUpd='التحديث والنسخ'; subLrn='تعلّم' }
$S['fr'] += @{ subSet='Réglages'; subData='Cache et données de jeu'; subUpd='Mises à jour et sauvegarde'; subLrn='Apprendre' }
$S['es'] += @{ subSet='Ajustes'; subData='Caché y datos del juego'; subUpd='Actualizaciones y copia'; subLrn='Aprender' }
$S['en'] += @{ subStat='Status'; bGlCheck='Check GameLoop and my PC'; bOvGl='Show temp & FPS over GameLoop'; stFolder='GameLoop folder'; stRunning='GameLoop is running'; stYes='Yes'; stNo='No' }
$S['ar'] += @{ subStat='الحالة'; bGlCheck='فحص GameLoop وجهازي'; bOvGl='عرض الحرارة والفريمات فوق GameLoop'; stFolder='مجلد GameLoop'; stRunning='GameLoop يعمل الآن'; stYes='نعم'; stNo='لا' }
$S['fr'] += @{ subStat='État'; bGlCheck='Vérifier GameLoop et mon PC'; bOvGl='Afficher températures et FPS sur GameLoop'; stFolder='Dossier GameLoop'; stRunning='GameLoop est en cours'; stYes='Oui'; stNo='Non' }
$S['es'] += @{ subStat='Estado'; bGlCheck='Comprobar GameLoop y mi PC'; bOvGl='Mostrar temperatura y FPS sobre GameLoop'; stFolder='Carpeta de GameLoop'; stRunning='GameLoop está en ejecución'; stYes='Sí'; stNo='No' }

# ---- restore point strings ----
$S['en'] += @{
 rpChk='Create a restore point before system changes'; bRPNow='Create restore point now'; bRPOpen='Open System Restore (undo)'
 rpCreating='Creating a Windows restore point (can take up to a minute)...'
 rpOk='Restore point created. You can undo system changes from System Restore.'
 rpRecent='A restore point was already created in the last 24 hours (Windows allows one per day by default). Using it.'
 rpFail='Could not create a restore point. System Protection may be off, or the tool is not running as Administrator.'
 rpContinue='No restore point could be created. Continue with the change anyway?'
 rpEnableAsk='System Protection may be turned off for this drive. Turn it on and try again? (This is a Windows setting and uses some disk space.)'
}
$S['ar'] += @{
 rpChk='إنشاء نقطة استعادة قبل تغييرات النظام'; bRPNow='إنشاء نقطة استعادة الآن'; bRPOpen='فتح استعادة النظام (تراجع)'
 rpCreating='جاري إنشاء نقطة استعادة في ويندوز (قد تستغرق حتى دقيقة)...'
 rpOk='تم إنشاء نقطة الاستعادة. يمكنك التراجع عن تغييرات النظام من استعادة النظام.'
 rpRecent='توجد نقطة استعادة أُنشئت خلال آخر 24 ساعة (ويندوز يسمح بواحدة يوميًا افتراضيًا). سيتم الاعتماد عليها.'
 rpFail='تعذّر إنشاء نقطة استعادة. ربما حماية النظام متوقفة، أو الأداة لا تعمل كمسؤول.'
 rpContinue='تعذّر إنشاء نقطة استعادة. هل تريد المتابعة بالتغيير على أي حال؟'
 rpEnableAsk='قد تكون حماية النظام متوقفة لهذا القرص. هل تريد تشغيلها والمحاولة مجددًا؟ (إعداد في ويندوز ويستهلك بعض المساحة.)'
}
$S['fr'] += @{
 rpChk='Créer un point de restauration avant les modifications système'; bRPNow='Créer un point de restauration'; bRPOpen='Ouvrir Restauration du système (annuler)'
 rpCreating='Création d''un point de restauration Windows (jusqu''à une minute)...'
 rpOk='Point de restauration créé. Vous pouvez annuler les changements système depuis la Restauration du système.'
 rpRecent='Un point de restauration a déjà été créé dans les dernières 24 heures (Windows en autorise un par jour par défaut). Il sera utilisé.'
 rpFail='Impossible de créer un point de restauration. La protection du système est peut-être désactivée, ou l''outil n''est pas lancé en administrateur.'
 rpContinue='Aucun point de restauration n''a pu être créé. Continuer la modification quand même ?'
 rpEnableAsk='La protection du système est peut-être désactivée pour ce lecteur. L''activer et réessayer ? (Paramètre Windows, utilise un peu d''espace disque.)'
}
$S['es'] += @{
 rpChk='Crear un punto de restauración antes de cambios del sistema'; bRPNow='Crear punto de restauración ahora'; bRPOpen='Abrir Restaurar sistema (deshacer)'
 rpCreating='Creando un punto de restauración de Windows (puede tardar hasta un minuto)...'
 rpOk='Punto de restauración creado. Puede deshacer los cambios del sistema desde Restaurar sistema.'
 rpRecent='Ya se creó un punto de restauración en las últimas 24 horas (Windows permite uno al día por defecto). Se usará ese.'
 rpFail='No se pudo crear un punto de restauración. Puede que la protección del sistema esté desactivada o que la herramienta no se ejecute como administrador.'
 rpContinue='No se pudo crear un punto de restauración. ¿Continuar con el cambio de todos modos?'
 rpEnableAsk='Puede que la protección del sistema esté desactivada para esta unidad. ¿Activarla e intentarlo de nuevo? (Es un ajuste de Windows y usa algo de espacio en disco.)'
}

# ---- Defender exclusions (not a full disable - see chat explanation) ----
$S['en'] += @{
 bDefExclude='Exclude game/emulator folders from scanning'; bDefUnexclude='Remove those exclusions'
 bDefOpen='Open Windows Security settings'
 riskDefExclude='This stops Windows Defender from scanning the GameLoop folder and this tool''s own folder, to reduce false alarms and slowdowns. Anything placed in an excluded folder (by you or by something else) will not be scanned. Only do this for folders you trust.'
 defExcluded='Excluded from scanning: {0}'; defNoneToExclude='GameLoop folder was not found, so only this tool''s own folder was excluded.'
 defUnexcluded='Removed {0} exclusion(s) created by this tool.'; defNoExclusions='No exclusions created by this tool were found.'
 defFail='Could not change Defender settings (Tamper Protection may be on, or the tool is not running as Administrator).'
 defOpenFail='Could not open Windows Security. Open it yourself from the Start menu.'
}
$S['ar'] += @{
 bDefExclude='استثناء مجلدات اللعبة/المحاكي من الفحص'; bDefUnexclude='إلغاء هذه الاستثناءات'
 bDefOpen='فتح إعدادات حماية ويندوز'
 riskDefExclude='هذا يمنع Windows Defender من فحص مجلد GameLoop ومجلد هذه الأداة نفسها، لتقليل الإنذارات الكاذبة والبطء. أي شيء يوضع داخل مجلد مستثنى (منك أو من غيرك) لن يتم فحصه. افعل هذا فقط لمجلدات تثق بها.'
 defExcluded='تم الاستثناء من الفحص: {0}'; defNoneToExclude='لم يتم العثور على مجلد GameLoop، فتم استثناء مجلد هذه الأداة فقط.'
 defUnexcluded='تمت إزالة {0} من الاستثناءات التي أنشأتها هذه الأداة.'; defNoExclusions='لا توجد استثناءات أنشأتها هذه الأداة.'
 defFail='تعذّر تعديل إعدادات Defender (ربما Tamper Protection مفعّلة، أو الأداة لا تعمل كمسؤول).'
 defOpenFail='تعذّر فتح حماية ويندوز. افتحها بنفسك من قائمة ابدأ.'
}
$S['fr'] += @{
 bDefExclude='Exclure les dossiers du jeu/émulateur de l''analyse'; bDefUnexclude='Supprimer ces exclusions'
 bDefOpen='Ouvrir les paramètres de Sécurité Windows'
 riskDefExclude='Ceci empêche Windows Defender d''analyser le dossier de GameLoop et le dossier de cet outil, pour réduire les fausses alertes et les ralentissements. Tout ce qui est placé dans un dossier exclu (par vous ou autre chose) ne sera pas analysé. Ne faites cela que pour des dossiers de confiance.'
 defExcluded='Exclu de l''analyse : {0}'; defNoneToExclude='Dossier GameLoop introuvable ; seul le dossier de cet outil a été exclu.'
 defUnexcluded='{0} exclusion(s) créée(s) par cet outil supprimée(s).'; defNoExclusions='Aucune exclusion créée par cet outil n''a été trouvée.'
 defFail='Impossible de modifier les paramètres de Defender (la protection contre les falsifications est peut-être activée, ou l''outil n''est pas lancé en administrateur).'
 defOpenFail='Impossible d''ouvrir Sécurité Windows. Ouvrez-le vous-même depuis le menu Démarrer.'
}
$S['es'] += @{
 bDefExclude='Excluir carpetas del juego/emulador del análisis'; bDefUnexclude='Quitar esas exclusiones'
 bDefOpen='Abrir la configuración de Seguridad de Windows'
 riskDefExclude='Esto impide que Windows Defender analice la carpeta de GameLoop y la carpeta de esta herramienta, para reducir falsas alarmas y lentitud. Todo lo que se coloque en una carpeta excluida (por usted o por otra cosa) no será analizado. Hágalo solo con carpetas de confianza.'
 defExcluded='Excluido del análisis: {0}'; defNoneToExclude='No se encontró la carpeta de GameLoop; solo se excluyó la carpeta de esta herramienta.'
 defUnexcluded='Se quitaron {0} exclusión(es) creada(s) por esta herramienta.'; defNoExclusions='No se encontraron exclusiones creadas por esta herramienta.'
 defFail='No se pudieron cambiar los ajustes de Defender (puede que la protección contra alteraciones esté activada, o que la herramienta no se ejecute como administrador).'
 defOpenFail='No se pudo abrir Seguridad de Windows. Ábralo usted mismo desde el menú Inicio.'
}

# ---- prepare-for-gaming + temperature alert strings ----
$S['en'] += @{
 bPrep='Prepare my PC for gaming'; bUnprep='Revert everything back to normal'
 prepDone='Done: high performance + Game Mode on, overlay started. Pick any extra apps to close from the list above if you want.'
 unprepDone='Reverted: Balanced mode, Game Mode off, overlay stopped.'
 gameModeOff='Windows Game Mode turned off.'
 oTempAlert='Alert if temperature is too high'; oTempThr='Threshold (deg C):'
 tAlertFired='[!] High temperature: {0} deg C (threshold {1} deg C)'
}
$S['ar'] += @{
 bPrep='جهّز جهازي للعب'; bUnprep='رجّع كل حاجة زي ما كانت'
 prepDone='تم: وضع الأداء العالي + وضع الألعاب مفعّلان، وتم تشغيل العرض. اختر أي برامج إضافية تريد إغلاقها من القائمة أعلاه لو احتجت.'
 unprepDone='تم الرجوع: الوضع المتوازن، وضع الألعاب متوقف، وتم إيقاف العرض.'
 gameModeOff='تم إيقاف وضع الألعاب في ويندوز.'
 oTempAlert='تنبيه لو ارتفعت الحرارة'; oTempThr='الحد الأقصى (درجة مئوية):'
 tAlertFired='[!] حرارة مرتفعة: {0} درجة مئوية (الحد {1} درجة)'
}
$S['fr'] += @{
 bPrep='Préparer mon PC pour jouer'; bUnprep='Tout remettre comme avant'
 prepDone='Fait : mode hautes performances + Mode Jeu activés, overlay lancé. Choisissez d''éventuelles applis à fermer dans la liste ci-dessus si besoin.'
 unprepDone='Réinitialisé : mode Équilibré, Mode Jeu désactivé, overlay arrêté.'
 gameModeOff='Mode Jeu de Windows désactivé.'
 oTempAlert='Alerter si la température est trop élevée'; oTempThr='Seuil (deg C) :'
 tAlertFired='[!] Température élevée : {0} deg C (seuil {1} deg C)'
}
$S['es'] += @{
 bPrep='Preparar mi PC para jugar'; bUnprep='Revertir todo a la normalidad'
 prepDone='Hecho: modo de alto rendimiento + Modo Juego activados, overlay iniciado. Elija apps adicionales para cerrar en la lista de arriba si lo necesita.'
 unprepDone='Revertido: modo Equilibrado, Modo Juego desactivado, overlay detenido.'
 gameModeOff='Modo Juego de Windows desactivado.'
 oTempAlert='Avisar si la temperatura es demasiado alta'; oTempThr='Umbral (deg C):'
 tAlertFired='[!] Temperatura alta: {0} deg C (umbral {1} deg C)'
}

# ---- smooth gameplay (priority, GPU preference, Game Bar DVR) ----
$S['en'] += @{
 bSmooth='Smooth gameplay (reduce stutter)'; bSmoothUndo='Undo smoothing'
 smoothDone='Done for {0} process(es): raised priority, set GPU to High performance, turned off Xbox Game Bar background recording.'
 smoothUndone='Smoothing settings reverted.'; emuNotRunning='GameLoop is not running. Start it first.'
}
$S['ar'] += @{
 bSmooth='سلاسة اللعب (تقليل التقطيع)'; bSmoothUndo='التراجع عن السلاسة'
 smoothDone='تم لـ {0} عملية: رفع الأولوية، وضبط كارت الشاشة على الأداء العالي، وإيقاف تسجيل Xbox Game Bar في الخلفية.'
 smoothUndone='تم التراجع عن إعدادات السلاسة.'; emuNotRunning='GameLoop غير شغّال. شغّله أولًا.'
}
$S['fr'] += @{
 bSmooth='Fluidité de jeu (réduire les saccades)'; bSmoothUndo='Annuler la fluidité'
 smoothDone='Fait pour {0} processus : priorité augmentée, GPU réglé sur hautes performances, enregistrement en arrière-plan Xbox Game Bar désactivé.'
 smoothUndone='Réglages de fluidité annulés.'; emuNotRunning='GameLoop n''est pas en cours. Lancez-le d''abord.'
}
$S['es'] += @{
 bSmooth='Fluidez de juego (reducir tirones)'; bSmoothUndo='Deshacer fluidez'
 smoothDone='Hecho para {0} proceso(s): prioridad elevada, GPU en alto rendimiento, grabación en segundo plano de Xbox Game Bar desactivada.'
 smoothUndone='Ajustes de fluidez revertidos.'; emuNotRunning='GameLoop no está en ejecución. Inícielo primero.'
}

# ---- Chrome policy fix, revert-all, checked apps, startup manager, bench compare ----
$S['en'] += @{
 bChromeFix='Fix "blocked by your organization" (Chrome)'; chromeAsk='This removes the Chrome management policy placed by a previous owner/organization (HKLM/HKCU ...\Policies\Google\Chrome). A backup (.reg) is saved first. Continue?'
 chromeDone='Chrome policy removed. Backup saved: {0}. Restart Chrome.'; chromeNone='No Chrome management policy was found on this PC.'
 bRevertAll='Undo all optimizations (back to default)'
 revertDone='Reverted: power plan, Game Mode, GPU preference, Game Bar recording, Defender exclusions, blocked updates.'
 closeChecked='Close checked apps'; noneChecked='No apps checked.'
 bStartList='Scan startup programs'; bStartDisable='Disable checked'; bStartRestore='Restore all disabled'
 startDisabled='Disabled {0} startup item(s). They will not start with Windows until you restore them.'
 startRestored='Restored {0} startup item(s).'; startNone='Nothing checked.'; startNoBackup='No disabled items to restore.'
 bBenchSave='Save as baseline'; benchSaved='Baseline saved.'; benchNone='No baseline saved yet. Run the test once, then press "Save as baseline".'
 benchCompareHdr='--- Compared to baseline ---'
}
$S['ar'] += @{
 bChromeFix='إصلاح "حظرت مؤسستك هذا الإجراء" (كروم)'; chromeAsk='هذا سيزيل سياسة إدارة كروم التي وضعها المالك أو المؤسسة السابقة (HKLM/HKCU ...\Policies\Google\Chrome). سيتم حفظ نسخة احتياطية (.reg) أولًا. هل تريد المتابعة؟'
 chromeDone='تم إزالة سياسة كروم. النسخة الاحتياطية: {0}. أعد تشغيل كروم.'; chromeNone='لم يتم العثور على أي سياسة إدارة لكروم على هذا الجهاز.'
 bRevertAll='التراجع عن كل التحسينات (الوضع الافتراضي)'
 revertDone='تم التراجع عن: خطة الطاقة، وضع الألعاب، تفضيل كارت الشاشة، تسجيل Game Bar، استثناءات Defender، حظر التحديثات.'
 closeChecked='إغلاق البرامج المحددة'; noneChecked='لم يتم تحديد أي برنامج.'
 bStartList='فحص برامج بدء التشغيل'; bStartDisable='تعطيل المحدد'; bStartRestore='استرجاع كل المعطّل'
 startDisabled='تم تعطيل {0} من برامج بدء التشغيل. لن تعمل مع ويندوز حتى تسترجعها.'
 startRestored='تم استرجاع {0} من برامج بدء التشغيل.'; startNone='لم يتم تحديد أي شيء.'; startNoBackup='لا يوجد عناصر معطّلة لاسترجاعها.'
 bBenchSave='حفظ كقيمة أساس'; benchSaved='تم حفظ القيمة الأساسية.'; benchNone='لا توجد قيمة أساسية محفوظة. شغّل الفحص مرة، ثم اضغط "حفظ كقيمة أساس".'
 benchCompareHdr='--- مقارنة بالقيمة الأساسية ---'
}
$S['fr'] += @{
 bChromeFix='Corriger « bloqué par votre organisation » (Chrome)'; chromeAsk='Ceci supprime la politique de gestion Chrome mise en place par un propriétaire/organisation précédent (HKLM/HKCU ...\Policies\Google\Chrome). Une sauvegarde (.reg) est faite d''abord. Continuer ?'
 chromeDone='Politique Chrome supprimée. Sauvegarde : {0}. Redémarrez Chrome.'; chromeNone='Aucune politique de gestion Chrome trouvée sur ce PC.'
 bRevertAll='Annuler toutes les optimisations (valeurs par défaut)'
 revertDone='Annulé : plan d''alimentation, Mode Jeu, préférence GPU, enregistrement Game Bar, exclusions Defender, mises à jour bloquées.'
 closeChecked='Fermer les applis cochées'; noneChecked='Aucune appli cochée.'
 bStartList='Analyser les programmes au démarrage'; bStartDisable='Désactiver les cochés'; bStartRestore='Restaurer tout ce qui est désactivé'
 startDisabled='{0} élément(s) de démarrage désactivé(s). Ils ne démarreront plus avec Windows jusqu''à ce que vous les restauriez.'
 startRestored='{0} élément(s) de démarrage restauré(s).'; startNone='Rien de coché.'; startNoBackup='Aucun élément désactivé à restaurer.'
 bBenchSave='Enregistrer comme référence'; benchSaved='Référence enregistrée.'; benchNone='Aucune référence enregistrée. Lancez le test une fois, puis cliquez sur « Enregistrer comme référence ».'
 benchCompareHdr='--- Comparé à la référence ---'
}
$S['es'] += @{
 bChromeFix='Arreglar "bloqueado por su organización" (Chrome)'; chromeAsk='Esto elimina la política de gestión de Chrome puesta por un propietario/organización anterior (HKLM/HKCU ...\Policies\Google\Chrome). Primero se guarda una copia (.reg). ¿Continuar?'
 chromeDone='Política de Chrome eliminada. Copia guardada: {0}. Reinicie Chrome.'; chromeNone='No se encontró ninguna política de gestión de Chrome en este PC.'
 bRevertAll='Deshacer todas las optimizaciones (valores predeterminados)'
 revertDone='Revertido: plan de energía, Modo Juego, preferencia de GPU, grabación de Game Bar, exclusiones de Defender, actualizaciones bloqueadas.'
 closeChecked='Cerrar apps marcadas'; noneChecked='Ninguna app marcada.'
 bStartList='Escanear programas de inicio'; bStartDisable='Desactivar marcados'; bStartRestore='Restaurar todo lo desactivado'
 startDisabled='Se desactivaron {0} elemento(s) de inicio. No se iniciarán con Windows hasta que los restaure.'
 startRestored='Se restauraron {0} elemento(s) de inicio.'; startNone='Nada marcado.'; startNoBackup='No hay elementos desactivados para restaurar.'
 bBenchSave='Guardar como línea base'; benchSaved='Línea base guardada.'; benchNone='No hay línea base guardada. Ejecute la prueba una vez y pulse «Guardar como línea base».'
 benchCompareHdr='--- Comparado con la línea base ---'
}

# ---- turning the script into "a program": version, shortcut, update check ----
$S['en'] += @{
 subAbout='About & updates'; aboutVersion='Version'; bShortcut='Create a Desktop shortcut'
 shortcutDone='Shortcut created on the Desktop.'; shortcutFail='Could not create the shortcut.'
 bCheckUpdate='Check for updates'
 updSetupNeeded='Update checking is not set up yet: no GitHub link has been added. See the chat for the one step needed.'
 updAvail='A new version is available: {0} (you have {1}). Opening the download page.'
 updLatest='You already have the latest version ({0}).'
 updCheckFail='Could not check for updates (no internet, or the link is wrong).'
}
$S['ar'] += @{
 subAbout='عن الأداة والتحديثات'; aboutVersion='النسخة'; bShortcut='إنشاء اختصار على سطح المكتب'
 shortcutDone='تم إنشاء الاختصار على سطح المكتب.'; shortcutFail='تعذّر إنشاء الاختصار.'
 bCheckUpdate='التحقق من وجود تحديث'
 updSetupNeeded='التحقق من التحديثات لم يُضبط بعد: لم تتم إضافة رابط GitHub. راجع الشات للخطوة المطلوبة.'
 updAvail='يوجد إصدار أحدث: {0} (لديك {1}). جاري فتح صفحة التنزيل.'
 updLatest='لديك بالفعل أحدث إصدار ({0}).'
 updCheckFail='تعذّر التحقق من التحديثات (لا يوجد إنترنت، أو الرابط غير صحيح).'
}
$S['fr'] += @{
 subAbout='À propos et mises à jour'; aboutVersion='Version'; bShortcut='Créer un raccourci sur le Bureau'
 shortcutDone='Raccourci créé sur le Bureau.'; shortcutFail='Impossible de créer le raccourci.'
 bCheckUpdate='Vérifier les mises à jour'
 updSetupNeeded='La vérification des mises à jour n''est pas encore configurée : aucun lien GitHub ajouté. Voir le chat pour l''étape nécessaire.'
 updAvail='Une nouvelle version est disponible : {0} (vous avez {1}). Ouverture de la page de téléchargement.'
 updLatest='Vous avez déjà la dernière version ({0}).'
 updCheckFail='Impossible de vérifier les mises à jour (pas d''internet, ou lien incorrect).'
}
$S['es'] += @{
 subAbout='Acerca de y actualizaciones'; aboutVersion='Versión'; bShortcut='Crear acceso directo en el Escritorio'
 shortcutDone='Acceso directo creado en el Escritorio.'; shortcutFail='No se pudo crear el acceso directo.'
 bCheckUpdate='Buscar actualizaciones'
 updSetupNeeded='La búsqueda de actualizaciones aún no está configurada: no se añadió ningún enlace de GitHub. Vea el chat para el paso necesario.'
 updAvail='Hay una nueva versión disponible: {0} (tiene {1}). Abriendo la página de descarga.'
 updLatest='Ya tiene la última versión ({0}).'
 updCheckFail='No se pudo comprobar actualizaciones (sin internet, o el enlace es incorrecto).'
}

# ================= Benchmark engine (C#) =================
$benchSrc = @'
using System;
using System.Diagnostics;
using System.IO;
using System.Threading;
public static class Bench {
    static double Work(int ms) {
        Stopwatch sw = Stopwatch.StartNew();
        double x = 1.0; long n = 0;
        while (sw.ElapsedMilliseconds < ms) {
            for (int i = 1; i <= 100000; i++) { x = x * 1.0000001 + Math.Sqrt(i); if (x > 1e12) x = 1.0; }
            n += 100000;
        }
        if (x == -1.0) Console.Write("");
        return n / sw.Elapsed.TotalSeconds / 1e6;
    }
    public static double Single(int ms) { return Work(ms); }
    public static double Multi(int ms, int threads) {
        double[] r = new double[threads];
        Thread[] t = new Thread[threads];
        for (int i = 0; i < threads; i++) {
            int k = i;
            t[i] = new Thread(new ThreadStart(delegate() { r[k] = Work(ms); }));
            t[i].Start();
        }
        double sum = 0;
        for (int i = 0; i < threads; i++) { t[i].Join(); sum += r[i]; }
        return sum;
    }
    public static double Mem(int mb) {
        byte[] a = new byte[mb * 1024 * 1024];
        byte[] b = new byte[mb * 1024 * 1024];
        new Random(1).NextBytes(a);
        int rounds = 8;
        Stopwatch sw = Stopwatch.StartNew();
        for (int i = 0; i < rounds; i++) Buffer.BlockCopy(a, 0, b, 0, a.Length);
        sw.Stop();
        return (double)a.Length * rounds / (1024.0 * 1024.0 * 1024.0) / sw.Elapsed.TotalSeconds;
    }
    public static double[] Disk(string path, int mb) {
        byte[] buf = new byte[1024 * 1024];
        new Random(2).NextBytes(buf);
        Stopwatch sw = Stopwatch.StartNew();
        using (FileStream fs = new FileStream(path, FileMode.Create, FileAccess.Write, FileShare.None, 1 << 20, FileOptions.WriteThrough)) {
            for (int i = 0; i < mb; i++) fs.Write(buf, 0, buf.Length);
            fs.Flush(true);
        }
        double w = mb / sw.Elapsed.TotalSeconds;
        sw.Restart();
        using (FileStream fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.None, 1 << 20, FileOptions.SequentialScan)) {
            while (fs.Read(buf, 0, buf.Length) > 0) { }
        }
        double r = mb / sw.Elapsed.TotalSeconds;
        File.Delete(path);
        return new double[] { w, r };
    }
}
'@

# ================= System info =================
function Get-DeviceType {
    $cs  = Get-CimInstance Win32_ComputerSystem
    $ct  = @((Get-CimInstance Win32_SystemEnclosure -ErrorAction SilentlyContinue).ChassisTypes)
    $bat = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue
    if ($cs.Model -match 'Virtual|VMware|KVM|QEMU' -or $cs.Manufacturer -match 'VMware|QEMU|Xen|innotek|Parallels') { return 'iVm' }
    foreach ($c in $ct) { if (@(8,9,10,11,14,30,31,32) -contains [int]$c) { return 'iLaptop' } }
    if ($cs.PCSystemType -eq 2) { return 'iLaptop' }
    foreach ($c in $ct) { if ([int]$c -eq 13) { return 'iAio' } }
    foreach ($c in $ct) { if (@(3,4,5,6,7,15,16,24,35,36) -contains [int]$c) { return 'iDesktop' } }
    if ($bat) { return 'iLaptop' }
    return 'iDesktop'
}

function Collect-Info {
    $i  = [ordered]@{}
    $cs = Get-CimInstance Win32_ComputerSystem
    $os = Get-CimInstance Win32_OperatingSystem
    $cpus = @(Get-CimInstance Win32_Processor)
    $i.Type   = Get-DeviceType
    $i.Model  = ("{0} {1}" -f $cs.Manufacturer, $cs.Model).Trim()
    $i.OS     = "{0} (build {1}, {2})" -f $os.Caption, $os.BuildNumber, $os.OSArchitecture
    $up = (Get-Date) - $os.LastBootUpTime
    $i.Uptime = "{0}d {1}h {2}m" -f $up.Days, $up.Hours, $up.Minutes
    $i.CpuName = ($cpus[0].Name -replace '\s+', ' ').Trim()
    $i.Cores   = ($cpus | Measure-Object NumberOfCores -Sum).Sum
    $i.Threads = ($cpus | Measure-Object NumberOfLogicalProcessors -Sum).Sum
    $i.Mhz     = $cpus[0].MaxClockSpeed
    $i.Virt    = [bool]$cpus[0].VirtualizationFirmwareEnabled
    $i.RamGB   = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
    $i.FreeGB  = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
    $typeMap = @{ 20='DDR'; 21='DDR2'; 24='DDR3'; 26='DDR4'; 34='DDR5'; 35='LPDDR5' }
    $mods = @()
    foreach ($m in @(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue)) {
        $spd = if ($m.ConfiguredClockSpeed) { $m.ConfiguredClockSpeed } else { $m.Speed }
        $tp  = $typeMap[[int]$m.SMBIOSMemoryType]
        $mods += ("{0} GB {1} {2} MHz" -f [math]::Round($m.Capacity / 1GB), $tp, $spd).Replace('  ', ' ')
    }
    $i.RamMods = $mods
    $gpus = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch 'Basic|Remote|Virtual' })
    if ($gpus.Count -eq 0) { $gpus = @(Get-CimInstance Win32_VideoController) }
    $i.Gpus = @()
    foreach ($g in $gpus) {
        $vram = if ($g.AdapterRAM) { [math]::Round($g.AdapterRAM / 1GB, 1) } else { 0 }
        $vtxt = if ($vram -ge 3.9) { '4+ GB' } elseif ($vram -gt 0) { "$vram GB" } else { '?' }
        $i.Gpus += ("{0} | VRAM {1} | driver {2}" -f $g.Name, $vtxt, $g.DriverVersion)
    }
    $i.GpuNames = ($gpus | ForEach-Object { $_.Name }) -join ' / '
    $i.DedicatedGpu = [bool]($i.GpuNames -match 'NVIDIA|GeForce|Radeon RX|Radeon Pro|Arc\(TM\) A|Arc A')
    $scr = $gpus | Where-Object { $_.CurrentHorizontalResolution } | Select-Object -First 1
    $i.Screen = if ($scr) { "{0}x{1} @ {2} Hz" -f $scr.CurrentHorizontalResolution, $scr.CurrentVerticalResolution, $scr.CurrentRefreshRate } else { '?' }
    $i.Board = ""
    try {
        $bb = Get-CimInstance Win32_BaseBoard; $bios = Get-CimInstance Win32_BIOS
        $i.Board = "{0} {1} | BIOS {2}" -f $bb.Manufacturer, $bb.Product, $bios.SMBIOSBIOSVersion
    } catch {}
    # disks
    $i.Disks = @(); $i.DiskHealth = @(); $i.SysDisk = 'Unknown'
    try {
        $pds = @(Get-PhysicalDisk -ErrorAction Stop)
        foreach ($d in $pds) {
            $kind = if ($d.BusType -eq 'NVMe') { 'NVMe SSD' } elseif ($d.MediaType -eq 'SSD') { 'SSD' } elseif ($d.MediaType -eq 'HDD') { 'HDD' } else { $d.MediaType }
            $i.Disks += ("{0} | {1} | {2} GB" -f $d.FriendlyName, $kind, [math]::Round($d.Size / 1GB))
            $i.DiskHealth += ("{0}: {1}" -f $d.FriendlyName, $d.HealthStatus)
        }
        $dn = (Get-Partition -DriveLetter $env:SystemDrive.Substring(0,1) -ErrorAction Stop).DiskNumber
        $sp = $pds | Where-Object { $_.DeviceId -eq "$dn" } | Select-Object -First 1
        if ($sp) {
            if ($sp.BusType -eq 'NVMe' -or $sp.MediaType -eq 'SSD') { $i.SysDisk = 'SSD' }
            elseif ($sp.MediaType -eq 'HDD') { $i.SysDisk = 'HDD' }
        }
    } catch {
        foreach ($d in @(Get-CimInstance Win32_DiskDrive)) { $i.Disks += ("{0} | {1} GB" -f $d.Model, [math]::Round($d.Size / 1GB)) }
    }
    $ld = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'" -ErrorAction SilentlyContinue
    $i.SysFreeGB = if ($ld) { [math]::Round($ld.FreeSpace / 1GB, 1) } else { 0 }
    # battery
    $i.Battery = $null; $i.BatWear = $null
    $bat = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue
    if ($bat) {
        $i.Battery = "{0}%" -f $bat.EstimatedChargeRemaining
        try {
            $full   = (Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction Stop).FullChargedCapacity | Select-Object -First 1
            $design = (Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction Stop).DesignedCapacity | Select-Object -First 1
            if ($design -gt 0) { $i.BatWear = [math]::Round(100 - ($full / $design * 100), 1) }
        } catch {}
    }
    # network
    $i.Net = @()
    try {
        foreach ($n in @(Get-NetAdapter -Physical -ErrorAction Stop | Where-Object { $_.Status -eq 'Up' })) {
            $i.Net += ("{0} | {1}" -f $n.InterfaceDescription, $n.LinkSpeed)
        }
    } catch {}
    $script:info = $i
    return $i
}

function Get-Info { if (-not $script:info) { Collect-Info | Out-Null }; return $script:info }

function Format-Info($i) {
    $L = New-Object System.Collections.ArrayList
    $on = if ($i.Virt) { T 'iOn' } else { T 'iOff' }
    [void]$L.Add(("{0}: {1}" -f (T 'iDevice'), (T $i.Type)))
    [void]$L.Add(("{0}: {1}" -f (T 'iModel'), $i.Model))
    [void]$L.Add(("{0}: {1}" -f (T 'iOS'), $i.OS))
    [void]$L.Add(("{0}: {1}" -f (T 'iUptime'), $i.Uptime))
    [void]$L.Add(("{0}: {1}" -f (T 'iBoard'), $i.Board))
    [void]$L.Add('')
    [void]$L.Add(("{0}: {1}" -f (T 'iCpu'), $i.CpuName))
    [void]$L.Add(("    {0} cores / {1} threads / {2} MHz" -f $i.Cores, $i.Threads, $i.Mhz))
    [void]$L.Add(("{0}: {1}" -f (T 'iVirt'), $on))
    [void]$L.Add('')
    [void]$L.Add(("{0}: {1} GB ({2} GB {3})" -f (T 'iRam'), $i.RamGB, $i.FreeGB, (T 'iFree')))
    foreach ($m in $i.RamMods) { [void]$L.Add("    - $m") }
    [void]$L.Add('')
    [void]$L.Add(("{0}:" -f (T 'iGpu')))
    foreach ($g in $i.Gpus) { [void]$L.Add("    - $g") }
    [void]$L.Add(("{0}: {1}" -f (T 'iScreen'), $i.Screen))
    [void]$L.Add('')
    [void]$L.Add(("{0}:" -f (T 'iDisk')))
    foreach ($d in $i.Disks) { [void]$L.Add("    - $d") }
    [void]$L.Add(("    {0}: {1} GB {2}" -f $env:SystemDrive, $i.SysFreeGB, (T 'iFree')))
    [void]$L.Add('')
    if ($i.Battery) {
        $w = if ($null -ne $i.BatWear) { " | {0} {1}%" -f (T 'iWear'), $i.BatWear } else { '' }
        [void]$L.Add(("{0}: {1}{2}" -f (T 'iBattery'), $i.Battery, $w))
    } else { [void]$L.Add(("{0}: {1}" -f (T 'iBattery'), (T 'iNone'))) }
    [void]$L.Add(("{0}:" -f (T 'iNet')))
    foreach ($n in $i.Net) { [void]$L.Add("    - $n") }
    return ($L -join "`r`n")
}

# ================= UI =================
$here = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path $MyInvocation.MyCommand.Path }
$form = New-Object System.Windows.Forms.Form
$form.Size = New-Object System.Drawing.Size(790, 740)
$form.StartPosition = 'CenterScreen'
$mono = New-Object System.Drawing.Font('Consolas', 9)

function New-Btn($parent, $x, $y, $w, $h) {
    $b = New-Object System.Windows.Forms.Button
    $b.Location = New-Object System.Drawing.Point($x, $y)
    $b.Size = New-Object System.Drawing.Size($w, $h)
    $parent.Controls.Add($b); return $b
}
function New-Lbl($parent, $x, $y) {
    $l = New-Object System.Windows.Forms.Label
    $l.AutoSize = $true; $l.Location = New-Object System.Drawing.Point($x, $y)
    $parent.Controls.Add($l); return $l
}
function New-Chk($parent, $x, $y) {
    $c = New-Object System.Windows.Forms.CheckBox
    $c.AutoSize = $true; $c.Location = New-Object System.Drawing.Point($x, $y)
    $parent.Controls.Add($c); return $c
}
function New-Box($parent, $x, $y, $w, $h) {
    $t = New-Object System.Windows.Forms.TextBox
    $t.Multiline = $true; $t.ReadOnly = $true; $t.ScrollBars = 'Vertical'; $t.Font = $mono
    $t.Location = New-Object System.Drawing.Point($x, $y); $t.Size = New-Object System.Drawing.Size($w, $h)
    $parent.Controls.Add($t); return $t
}

# top bar: language only
$lblLang = New-Lbl $form 10 15
$cmbLang = New-Object System.Windows.Forms.ComboBox
$cmbLang.DropDownStyle = 'DropDownList'; $cmbLang.Location = New-Object System.Drawing.Point(75, 12); $cmbLang.Width = 110
[void]$cmbLang.Items.AddRange(@('English', ([string]::Join('', [char[]](0x0627,0x0644,0x0639,0x0631,0x0628,0x064A,0x0629))), 'Français', 'Español'))
$form.Controls.Add($cmbLang)
$langCodes = @('en','ar','fr','es')

# tabs (one section each)
$tabs = New-Object System.Windows.Forms.TabControl
$tabs.Location = New-Object System.Drawing.Point(10, 45); $tabs.Size = New-Object System.Drawing.Size(755, 420)
$tabs.Multiline = $true
$tabEmu  = New-Object System.Windows.Forms.TabPage
$tabSys  = New-Object System.Windows.Forms.TabPage
$tabMon  = New-Object System.Windows.Forms.TabPage
$tabInfo = New-Object System.Windows.Forms.TabPage
$tabTest = New-Object System.Windows.Forms.TabPage
$tabSafe = New-Object System.Windows.Forms.TabPage
$tabs.TabPages.AddRange(@($tabEmu, $tabSys, $tabMon, $tabInfo, $tabTest, $tabSafe))
$form.Controls.Add($tabs)
$tabSys.AutoScroll = $true

# --- GameLoop section (everything about the emulator lives here) ---
$lblPkg = New-Lbl $tabEmu 5 14
$cmbPkg = New-Object System.Windows.Forms.ComboBox
$cmbPkg.Location = New-Object System.Drawing.Point(75, 10); $cmbPkg.Width = 175
[void]$cmbPkg.Items.AddRange(@('com.tencent.ig','com.tencent.tmgp.pubgmhd','com.pubg.krmobile','com.vng.pubgmobile'))
$cmbPkg.SelectedIndex = 0; $tabEmu.Controls.Add($cmbPkg)
$lblPort = New-Lbl $tabEmu 265 14
$txtPort = New-Object System.Windows.Forms.TextBox
$txtPort.Text = '5555'; $txtPort.Location = New-Object System.Drawing.Point(335, 10); $txtPort.Width = 50
$tabEmu.Controls.Add($txtPort)
$btnFindAdb = New-Btn $tabEmu 400 6 220 30

# sub-sections inside the GameLoop tab
$sub = New-Object System.Windows.Forms.TabControl
$sub.Location = New-Object System.Drawing.Point(0, 44); $sub.Size = New-Object System.Drawing.Size(745, 345)
$subStat = New-Object System.Windows.Forms.TabPage
$subSet  = New-Object System.Windows.Forms.TabPage
$subData = New-Object System.Windows.Forms.TabPage
$subUpd  = New-Object System.Windows.Forms.TabPage
$subLrn  = New-Object System.Windows.Forms.TabPage
$sub.TabPages.AddRange(@($subStat, $subSet, $subData, $subUpd, $subLrn))
$tabEmu.Controls.Add($sub)

function New-Combo($parent, $x, $y, $w, $items) {
    $c = New-Object System.Windows.Forms.ComboBox
    $c.DropDownStyle = 'DropDownList'
    $c.Location = New-Object System.Drawing.Point($x, $y); $c.Width = $w
    [void]$c.Items.AddRange($items); $c.SelectedIndex = 0
    $parent.Controls.Add($c); return $c
}

# page: Status
$btnGlCheck   = New-Btn $subStat 5   8 230 38
$btnOvGl      = New-Btn $subStat 245 8 300 38
$txtGlStatus  = New-Box $subStat 5 56 730 255

# page: Settings
$lblMem    = New-Lbl $subSet 5   10; $cmbMem    = New-Combo $subSet 5   28 170 @('2 GB','3 GB','4 GB','6 GB','8 GB','10 GB')
$lblCores  = New-Lbl $subSet 190 10; $cmbCores  = New-Combo $subSet 190 28 170 @('2','4','6','8')
$lblRes    = New-Lbl $subSet 375 10; $cmbRes    = New-Combo $subSet 375 28 170 @('960x540','1280x720','1600x900','1920x1080')
$lblDpi    = New-Lbl $subSet 560 10; $cmbDpi    = New-Combo $subSet 560 28 170 @('160','240','320')
$lblRender = New-Lbl $subSet 5   56; $cmbRender = New-Combo $subSet 5   74 170 @('Auto','OpenGL+','DirectX+')
$lblAA     = New-Lbl $subSet 190 56; $cmbAA     = New-Combo $subSet 190 74 170 @('Off','Balanced (2x MSAA)','Ultra (4x MSAA)')
$lblGameRes= New-Lbl $subSet 375 56; $cmbGameRes= New-Combo $subSet 375 74 170 @('SD 720P','HD 1080P','FHD 2K')
$lblQuality= New-Lbl $subSet 560 56; $cmbQuality= New-Combo $subSet 560 74 170 @('Auto','Smooth','Balanced','HD')
$cmbMem.SelectedIndex = 2; $cmbCores.SelectedIndex = 1; $cmbRes.SelectedIndex = 1; $cmbDpi.SelectedIndex = 1; $cmbGameRes.SelectedIndex = 1
$chkGpu   = New-Chk $subSet 5   104
$chkVsync = New-Chk $subSet 330 104
$btnChecklist = New-Btn $subSet 5   132 178 44
$btnWm        = New-Btn $subSet 190 132 178 44
$btnWmReset   = New-Btn $subSet 375 132 178 44
$btnShader    = New-Btn $subSet 560 132 178 44
$btnSuggest   = New-Btn $subSet 5   184 230 40
$lblProf = New-Lbl $subSet 5 246
$cmbProf = New-Object System.Windows.Forms.ComboBox
$cmbProf.DropDownStyle = 'DropDownList'; $cmbProf.Location = New-Object System.Drawing.Point(90, 242); $cmbProf.Width = 190
$subSet.Controls.Add($cmbProf)
$btnPSave = New-Btn $subSet 290 238 135 34
$btnPLoad = New-Btn $subSet 430 238 135 34
$btnPDel  = New-Btn $subSet 570 238 135 34
$btnSmooth     = New-Btn $subSet 5   290 360 44
$btnSmoothUndo = New-Btn $subSet 375 290 360 44

# page: Cache and game data
$btnClean   = New-Btn $subData 5   10 178 44
$btnBackup  = New-Btn $subData 190 10 178 44
$btnRestore = New-Btn $subData 375 10 178 44
$lblAdv = New-Lbl $subData 5 80
$lblAdv.ForeColor = [System.Drawing.Color]::Firebrick
$chkAdv = New-Chk $subData 5 104
$btnSav = New-Btn $subData 5 134 230 40
$btnSav.Enabled = $false

# page: Updates and settings backup
$btnBlockUpd  = New-Btn $subUpd 5   10 178 44
$btnAllowUpd  = New-Btn $subUpd 190 10 178 44
$btnSetBackup = New-Btn $subUpd 375 10 178 44
$btnSetRestore= New-Btn $subUpd 560 10 178 44

# page: Learn
$btnSnap = New-Btn $subLrn 5   10 200 40
$btnDiff = New-Btn $subLrn 210 10 200 40

# --- Windows section ---
$btnWClean   = New-Btn $tabSys 5   10 178 40
$btnWPerf    = New-Btn $tabSys 190 10 178 40
$btnWBal     = New-Btn $tabSys 375 10 178 40
$btnWGame    = New-Btn $tabSys 560 10 178 40
$btnKill     = New-Btn $tabSys 5   56 178 40
$btnList     = New-Btn $tabSys 190 56 178 40
$btnRPNow    = New-Btn $tabSys 375 56 178 40
$btnRPOpen   = New-Btn $tabSys 560 56 178 40
$chkRP = New-Chk $tabSys 5 102; $chkRP.Checked = $true
$list = New-Object System.Windows.Forms.CheckedListBox
$list.CheckOnClick = $true
$list.Location = New-Object System.Drawing.Point(5, 130); $list.Size = New-Object System.Drawing.Size(733, 205)
$tabSys.Controls.Add($list)
$btnCloseSel = New-Btn $tabSys 5 345 220 36
$btnDefExclude   = New-Btn $tabSys 5   392 240 40
$btnDefUnexclude = New-Btn $tabSys 255 392 240 40
$btnDefOpen      = New-Btn $tabSys 505 392 230 40
$btnPrep   = New-Btn $tabSys 5   445 360 46
$btnUnprep = New-Btn $tabSys 375 445 358 46
$btnChromeFix = New-Btn $tabSys 5   500 360 44
$btnRevertAll = New-Btn $tabSys 375 500 358 44
$btnStartList = New-Btn $tabSys 5   556 240 38
$btnStartDisable = New-Btn $tabSys 250 556 240 38
$btnStartRestore = New-Btn $tabSys 495 556 240 38
$list2 = New-Object System.Windows.Forms.CheckedListBox
$list2.CheckOnClick = $true
$list2.Location = New-Object System.Drawing.Point(5, 600); $list2.Size = New-Object System.Drawing.Size(733, 170)
$tabSys.Controls.Add($list2)

# --- Overlay section ---
$lblTarget = New-Lbl $tabMon 5 14
$cmbTarget = New-Object System.Windows.Forms.ComboBox
$cmbTarget.Location = New-Object System.Drawing.Point(120, 10); $cmbTarget.Width = 230
$tabMon.Controls.Add($cmbTarget)
$btnTRefresh = New-Btn $tabMon 360 6 160 30
$chkFps = New-Chk $tabMon 5 52
$lblCorner = New-Lbl $tabMon 5 92
$cmbCorner = New-Object System.Windows.Forms.ComboBox
$cmbCorner.DropDownStyle = 'DropDownList'; $cmbCorner.Location = New-Object System.Drawing.Point(120, 88); $cmbCorner.Width = 180
$tabMon.Controls.Add($cmbCorner)
$btnMon = New-Btn $tabMon 5 130 220 42
$chkLog = New-Chk $tabMon 240 141
$btnLogs = New-Btn $tabMon 5 180 220 32
$chkTAlert = New-Chk $tabMon 5 170
$lblTThr = New-Lbl $tabMon 5 196
$txtTThr = New-Object System.Windows.Forms.TextBox
$txtTThr.Text = '85'; $txtTThr.Location = New-Object System.Drawing.Point(150, 192); $txtTThr.Width = 50
$tabMon.Controls.Add($txtTThr)
$txtMonNote = New-Box $tabMon 5 225 733 90
$txtMonNote.ScrollBars = 'None'

# --- System info / health test / safety ---
$btnRefresh = New-Btn $tabInfo 5 5 160 32
$txtInfo = New-Box $tabInfo 5 45 733 335
$btnTest = New-Btn $tabTest 5 5 180 32
$btnSave = New-Btn $tabTest 192 5 160 32
$btnBenchSave = New-Btn $tabTest 362 5 180 32
$prog = New-Object System.Windows.Forms.ProgressBar
$prog.Location = New-Object System.Drawing.Point(5, 45); $prog.Size = New-Object System.Drawing.Size(733, 20)
$tabTest.Controls.Add($prog)
$txtTest = New-Box $tabTest 5 72 733 308
$lblAbout = New-Lbl $tabSafe 5 5
$btnShortcut = New-Btn $tabSafe 5 28 260 36
$btnCheckUpdate = New-Btn $tabSafe 275 28 260 36
$txtSafe = New-Box $tabSafe 5 72 733 308

# --- shared log ---
$log = New-Box $form 10 475 755 215
function Log($m) { $log.AppendText("$m`r`n"); [System.Windows.Forms.Application]::DoEvents() }

function Apply-Lang {
    $rtl = ($script:lang -eq 'ar')
    $form.RightToLeft = $(if ($rtl) { 'Yes' } else { 'No' })
    $form.RightToLeftLayout = $rtl
    $tabs.RightToLeftLayout = $rtl
    $sub.RightToLeftLayout = $rtl
    $form.Text = (T 'title') + " v$ToolVersion"
    $lblLang.Text = T 'lang'
    $tabEmu.Text = T 'tabEmu'; $subStat.Text = T 'subStat'; $btnGlCheck.Text = T 'bGlCheck'; $btnOvGl.Text = T 'bOvGl'; $subSet.Text = T 'subSet'; $subData.Text = T 'subData'; $subUpd.Text = T 'subUpd'; $subLrn.Text = T 'subLrn'; $tabSys.Text = T 'tabSys'; $tabMon.Text = T 'tabMon'
    $tabInfo.Text = T 'tabInfo'; $tabTest.Text = T 'tabTest'; $tabSafe.Text = T 'tabSafe'
    # emulator
    $lblPkg.Text = T 'pkg'; $lblPort.Text = T 'port'; $btnFindAdb.Text = T 'chooseFolder'
    $btnClean.Text = T 'eClean'; $btnBackup.Text = T 'eBackup'; $btnRestore.Text = '(!) ' + (T 'eRestore'); $btnSuggest.Text = T 'eSuggest'; $btnSmooth.Text = T 'bSmooth'; $btnSmoothUndo.Text = T 'bSmoothUndo'
    $lblAdv.Text = T 'eAdvHdr'; $chkAdv.Text = T 'chkAdv'; $btnSav.Text = '(!) ' + (T 'eSav')
    $btnSnap.Text = T 'lrnSnap'; $btnDiff.Text = T 'lrnDiff'
    $btnBlockUpd.Text = '(!) ' + (T 'bBlockUpd'); $btnAllowUpd.Text = T 'bAllowUpd'; $btnSetBackup.Text = T 'bSetBackup'; $btnSetRestore.Text = T 'bSetRestore'
    $lblMem.Text = T 'sMem'; $lblCores.Text = T 'sCores'; $lblRes.Text = T 'sRes'; $lblDpi.Text = T 'sDpi'
    $lblRender.Text = T 'sRender'; $lblAA.Text = T 'sAA'; $lblGameRes.Text = T 'sGameRes'; $lblQuality.Text = T 'sQuality'
    $chkGpu.Text = T 'sGpu'; $chkVsync.Text = T 'sVsync'
    $btnChecklist.Text = T 'sChecklist'; $btnWm.Text = '(!) ' + (T 'sWm'); $btnWmReset.Text = T 'sWmReset'; $btnShader.Text = T 'sShader'
    # windows
    $btnWClean.Text = T 'wClean'; $btnWPerf.Text = T 'wPerf'; $btnWBal.Text = T 'wBalanced'; $btnWGame.Text = T 'wGame'; $btnRPNow.Text = T 'bRPNow'; $btnRPOpen.Text = T 'bRPOpen'; $chkRP.Text = T 'rpChk'
    $btnDefExclude.Text = '(!) ' + (T 'bDefExclude'); $btnDefUnexclude.Text = T 'bDefUnexclude'; $btnDefOpen.Text = T 'bDefOpen'
    $btnPrep.Text = T 'bPrep'; $btnUnprep.Text = T 'bUnprep'
    $btnChromeFix.Text = T 'bChromeFix'; $btnRevertAll.Text = T 'bRevertAll'
    $btnStartList.Text = T 'bStartList'; $btnStartDisable.Text = T 'bStartDisable'; $btnStartRestore.Text = T 'bStartRestore'
    $btnKill.Text = T 'wKill'; $btnList.Text = T 'wList'; $btnCloseSel.Text = T 'closeChecked'
    # overlay
    $lblTarget.Text = T 'oTarget'; $btnTRefresh.Text = T 'oRefresh'; $chkFps.Text = '(!) ' + (T 'oFps'); $lblCorner.Text = T 'oCorner'
    $idx = $cmbCorner.SelectedIndex; if ($idx -lt 0) { $idx = 1 }
    $cmbCorner.Items.Clear(); [void]$cmbCorner.Items.AddRange(((T 'oCorners') -split '\|')); $cmbCorner.SelectedIndex = $idx
    $btnMon.Text = $(if ($script:ov) { T 'oStop' } else { T 'oStart' })
    $txtMonNote.Text = T 'oNote'
    $chkLog.Text = T 'oLog'; $btnLogs.Text = T 'oOpenLogs'
    $chkTAlert.Text = T 'oTempAlert'; $lblTThr.Text = T 'oTempThr'
    $lblProf.Text = T 'pHdr'; $btnPSave.Text = T 'pSave'; $btnPLoad.Text = T 'pLoad'; $btnPDel.Text = T 'pDelete'
    Refresh-Targets
    # info / test / safety
    $btnRefresh.Text = T 'refresh'; $btnTest.Text = T 'runTest'; $btnSave.Text = T 'saveReport'; $btnBenchSave.Text = T 'bBenchSave'
    $lblAbout.Text = (T 'aboutVersion') + ": $ToolVersion"; $btnShortcut.Text = T 'bShortcut'; $btnCheckUpdate.Text = T 'bCheckUpdate'
    $txtSafe.Text = (T 'safetyText').Replace('\n', "`r`n")
    if ($script:info -and $txtInfo.Text) { $txtInfo.Text = Format-Info $script:info }
}

# ================= ADB helpers =================
function Search-AdbIn($dir) {
    if ($dir -and (Test-Path $dir)) {
        $f = Get-ChildItem $dir -Recurse -Depth 6 -Filter adb.exe -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($f) { return $f.FullName }
    }
    return $null
}

function Find-Adb {
    if (Test-Path $cfgFile) {
        $p = (Get-Content $cfgFile -Raw).Trim()
        if ($p -and (Test-Path $p)) { return $p }
    }
    $dirs = New-Object System.Collections.ArrayList
    foreach ($n in $emuProcs) {
        Get-Process -Name $n -ErrorAction SilentlyContinue | ForEach-Object {
            try {
                $d = Split-Path $_.Path -Parent
                [void]$dirs.Add($d)
                $par = Split-Path $d -Parent
                if ((Split-Path $par -Leaf) -match 'TxGameAssistant|GameLoop|Tencent') { [void]$dirs.Add($par) }
            } catch {}
        }
    }
    $keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    Get-ItemProperty $keys -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -match 'GameLoop|Tencent Gaming Buddy|TxGameAssistant' } | ForEach-Object {
            if ($_.InstallLocation) { [void]$dirs.Add($_.InstallLocation) }
            if ($_.UninstallString) { try { [void]$dirs.Add((Split-Path ($_.UninstallString -replace '"','') -Parent)) } catch {} }
        }
    foreach ($dr in (Get-PSDrive -PSProvider FileSystem)) {
        foreach ($s in 'Program Files\TxGameAssistant','Program Files (x86)\TxGameAssistant','TxGameAssistant',
                       'Games\TxGameAssistant','Program Files\GameLoop','GameLoop') {
            $c = Join-Path $dr.Root $s
            if (Test-Path $c) { [void]$dirs.Add($c) }
        }
    }
    foreach ($d in ($dirs | Where-Object { $_ } | Select-Object -Unique)) {
        $r = Search-AdbIn $d
        if ($r) { return $r }
    }
    return $null
}

function Pick-Adb {
    $fd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fd.Description = 'GameLoop folder  (Cancel = pick adb.exe directly)'
    if ($fd.ShowDialog() -eq 'OK') {
        $r = Search-AdbIn $fd.SelectedPath
        if ($r) { $script:adb = $r; Set-Content $cfgFile $r; return }
    }
    $d = New-Object System.Windows.Forms.OpenFileDialog
    $d.Filter = 'adb.exe|adb.exe'; $d.Title = 'adb.exe'
    if ($d.ShowDialog() -eq 'OK') { $script:adb = $d.FileName; Set-Content $cfgFile $d.FileName }
}

function Get-CandidatePorts {
    $ports = New-Object System.Collections.ArrayList
    if ($txtPort.Text -match '^\d+$') { [void]$ports.Add([int]$txtPort.Text) }
    $ids = @(Get-Process -Name $emuProcs -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
    if ($ids.Count -gt 0) {
        Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
            Where-Object { $ids -contains $_.OwningProcess -and $_.LocalPort -ge 5000 } |
            ForEach-Object { [void]$ports.Add([int]$_.LocalPort) }
    }
    foreach ($p in 5555,5554,5556,5557,5558,5565,5575,5585,7555,21503,62001) { [void]$ports.Add($p) }
    return ($ports | Select-Object -Unique)
}

function Test-Serial($s) {
    $out = ((& $script:adb -s $s shell echo ok 2>&1) -join '').Trim()
    return ($out -eq 'ok')
}

function Ensure-Adb {
    if (-not $script:adb) { $script:adb = Find-Adb }
    if (-not $script:adb) { Log (T 'autoFail'); Pick-Adb }
    if (-not $script:adb) { Log (T 'adbNone'); return $false }
    & $script:adb start-server 2>&1 | Out-Null
    $devs = (& $script:adb devices 2>&1) | Where-Object { $_ -match "`tdevice$" } |
            ForEach-Object { ($_ -split "`t")[0] } | Where-Object { $_ -match '^(127\.0\.0\.1|emulator-)' }
    foreach ($s in $devs) {
        if (Test-Serial $s) { $script:serial = $s; Log (T 'connected' $s); return $true }
    }
    foreach ($p in (Get-CandidatePorts)) {
        $s = "127.0.0.1:$p"
        Log (T 'trying' $p)
        & $script:adb connect $s 2>&1 | Out-Null
        if (Test-Serial $s) {
            $script:serial = $s; $txtPort.Text = "$p"
            Log (T 'connected' $s); return $true
        }
    }
    Log (T 'noEmu')
    Log (T 'adbHint')
    return $false
}
function Adb { & $script:adb -s $script:serial @args 2>&1 }
function Save-Dir { "/sdcard/Android/data/$($cmbPkg.Text)/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved" }
function Test-GameRunning {
    $o = ((Adb shell "pidof $($cmbPkg.Text)") -join '').Trim()
    return ($o -match '^\d+')
}

# ================= Emulator section =================
$btnFindAdb.Add_Click({
    Pick-Adb
    Log ("adb: " + $(if ($script:adb) { $script:adb } else { '-' }))
})

$btnClean.Add_Click({
    if (Ensure-Adb) {
        Adb shell pm trim-caches 999G | Out-Null
        Log (T 'trimmed')
    }
})

$btnBackup.Add_Click({
    if (-not (Ensure-Adb)) { return }
    $dest = Join-Path $backupRoot (Get-Date -Format 'yyyyMMdd_HHmmss')
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    foreach ($sub in 'SaveGames','Config') {
        Log (T 'backingUp' $sub)
        Adb pull "$(Save-Dir)/$sub" $dest | ForEach-Object { Log $_ }
    }
    Log (T 'backupSaved' $dest)
})

$btnRestore.Add_Click({
    if (-not (Ensure-Adb)) { return }
    if (Test-GameRunning) { Log (T 'gameRunning'); return }
    if (-not (Confirm-Risk 'riskGameFiles')) { return }
    $last = Get-ChildItem $backupRoot -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^\d{8}_' } |
            Sort-Object Name -Descending | Select-Object -First 1
    if (-not $last) { Log (T 'noBackup'); return }
    foreach ($sub in 'SaveGames','Config') {
        $src = Join-Path $last.FullName $sub
        if (Test-Path $src) { Adb push $src "$(Save-Dir)/" | ForEach-Object { Log $_ } }
    }
    Log (T 'restored' $last.Name)
})

function Set-Combo($cmb, $val) {
    $v = "$val"
    for ($k = 0; $k -lt $cmb.Items.Count; $k++) {
        if ("$($cmb.Items[$k])" -eq $v) { $cmb.SelectedIndex = $k; return }
    }
}
function Yes-No($b) { if ($b) { T 'sYes' } else { T 'sNo' } }

function Apply-Recommended {
    $i = Get-Info
    $ram = [double]$i.RamGB
    if     ($ram -le 5)  { $mem = '2 GB'; $co = 2 }
    elseif ($ram -le 10) { $mem = '4 GB'; $co = 4 }
    elseif ($ram -le 20) { $mem = '6 GB'; $co = 6 }
    else                 { $mem = '8 GB'; $co = 8 }
    $maxCo = [math]::Max(2, [int]$i.Cores)
    $co = @(2,4,6,8 | Where-Object { $_ -le $co -and $_ -le $maxCo }) | Select-Object -Last 1
    if (-not $co) { $co = 2 }
    $dedic  = [bool]$i.DedicatedGpu
    $weak   = (-not $dedic) -or ($ram -le 5)
    $strong = $dedic -and ($ram -ge 15) -and ($i.GpuNames -match 'RTX|RX 6|RX 7|GTX 10[6-8]0|GTX 16')
    if ($weak)        { $res = '1280x720';  $dpi = '240'; $gres = 'SD 720P';  $q = 'Smooth' }
    elseif ($strong)  { $res = '1920x1080'; $dpi = '320'; $gres = 'FHD 2K';   $q = 'HD' }
    else              { $res = '1600x900';  $dpi = '240'; $gres = 'HD 1080P'; $q = 'Balanced' }
    $render = if ($dedic) { 'DirectX+' } else { 'OpenGL+' }
    $aa = if ($weak -or $render -eq 'OpenGL+') { 'Off' } else { 'Balanced (2x MSAA)' }
    Set-Combo $cmbMem $mem;     Set-Combo $cmbCores "$co"
    Set-Combo $cmbRes $res;     Set-Combo $cmbDpi $dpi
    Set-Combo $cmbRender $render; Set-Combo $cmbAA $aa
    Set-Combo $cmbGameRes $gres;  Set-Combo $cmbQuality $q
    $chkGpu.Checked = $dedic; $chkVsync.Checked = $false
    Log (T 'sRecDone' $i.RamGB $i.Threads)
}

$btnSuggest.Add_Click({
    $i = Get-Info
    Log (T 'sugHdr' $i.RamGB $i.CpuName $i.Threads $i.GpuNames)
    Apply-Recommended
    Log (T 'sugNote')
})

function Get-Checklist {
    $L = @(
        ("{0}: {1}" -f (T 'sMem'), $cmbMem.Text),
        ("{0}: {1}" -f (T 'sCores'), $cmbCores.Text),
        ("{0}: {1}" -f (T 'sRes'), $cmbRes.Text),
        ("{0}: {1}" -f (T 'sDpi'), $cmbDpi.Text),
        ("{0}: {1}" -f (T 'sRender'), $cmbRender.Text),
        ("{0}: {1}" -f (T 'sAA'), $cmbAA.Text),
        ("{0}: {1}" -f (T 'sGameRes'), $cmbGameRes.Text),
        ("{0}: {1}" -f (T 'sQuality'), $cmbQuality.Text),
        ("{0}: {1}" -f (T 'sGpu'), (Yes-No $chkGpu.Checked)),
        ("{0}: {1}" -f (T 'sVsync'), (Yes-No $chkVsync.Checked))
    )
    return ($L -join "`r`n")
}

$btnChecklist.Add_Click({
    $t = Get-Checklist
    Log (T 'sChkHdr'); Log $t; Log (T 'sApplyNote')
    try { [System.Windows.Forms.Clipboard]::SetText($t); Log (T 'sCopied') } catch {}
})

$btnWm.Add_Click({
    if (-not (Ensure-Adb)) { return }
    if (Test-GameRunning) { Log (T 'gameRunning'); return }
    if (-not (Confirm-Risk 'riskDisplay')) { return }
    Adb shell wm size "$($cmbRes.Text)" | ForEach-Object { Log $_ }
    Adb shell wm density "$($cmbDpi.Text)" | ForEach-Object { Log $_ }
    Log (T 'sWmDone' $cmbRes.Text $cmbDpi.Text)
})

$btnWmReset.Add_Click({
    if (-not (Ensure-Adb)) { return }
    Adb shell wm size reset | ForEach-Object { Log $_ }
    Adb shell wm density reset | ForEach-Object { Log $_ }
    Log (T 'sWmResetDone')
})

function Find-GameLoopRoot {
    try {
        $ip = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Tencent\MobileGamePC\AppMarket' -ErrorAction Stop).InstallPath
        if ($ip) { $r = Split-Path $ip -Parent; if (Test-Path $r) { return $r } }
    } catch {}
    if (-not $script:adb) { $script:adb = Find-Adb }
    if ($script:adb) {
        $d = Split-Path $script:adb -Parent
        while ($d -and (Split-Path $d -Leaf)) {
            if ((Split-Path $d -Leaf) -eq 'TxGameAssistant') { return $d }
            $d = Split-Path $d -Parent
        }
    }
    foreach ($dr in (Get-PSDrive -PSProvider FileSystem)) {
        foreach ($sub in 'Program Files\TxGameAssistant','Program Files (x86)\TxGameAssistant','TxGameAssistant') {
            $c = Join-Path $dr.Root $sub
            if (Test-Path $c) { return $c }
        }
    }
    return $null
}

$btnShader.Add_Click({
    $root = Find-GameLoopRoot
    if (-not $root) { Log (T 'sShaderNoDir'); return }
    if (@(Get-Process -Name $emuProcs -ErrorAction SilentlyContinue).Count -gt 0) { Log (T 'sShaderRun'); return }
    $dirs = @(Get-ChildItem $root -Directory -Recurse -Depth 3 -Filter 'ShaderCache' -ErrorAction SilentlyContinue)
    if ($dirs.Count -eq 0) { Log (T 'sShaderNone'); return }
    foreach ($d in $dirs) {
        $msg = (T 'sShaderAsk' $d.FullName).Replace('\n', "`n")
        if ([System.Windows.Forms.MessageBox]::Show($msg, (T 'title'), 'YesNo', 'Question') -eq 'Yes') {
            Remove-Item $d.FullName -Recurse -Force -ErrorAction SilentlyContinue
            Log (T 'sShaderDone' $d.FullName)
        }
    }
})

# ---- Risk confirmation: dangerous actions always ask first; the user accepts responsibility ----
$script:riskOk = @{}
function Confirm-Risk($key, $canRemember = $true) {
    if ($script:riskOk[$key]) { return $true }
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = T 'riskTitle'
    $dlg.StartPosition = 'CenterParent'; $dlg.FormBorderStyle = 'FixedDialog'
    $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false
    $dlg.Size = New-Object System.Drawing.Size(540, 340)
    $dlg.RightToLeft = $form.RightToLeft; $dlg.RightToLeftLayout = $form.RightToLeftLayout
    $icon = New-Object System.Windows.Forms.PictureBox
    $icon.Image = [System.Drawing.SystemIcons]::Warning.ToBitmap()
    $icon.SizeMode = 'AutoSize'; $icon.Location = New-Object System.Drawing.Point(15, 15)
    $dlg.Controls.Add($icon)
    $txt = New-Object System.Windows.Forms.TextBox
    $txt.Multiline = $true; $txt.ReadOnly = $true; $txt.BorderStyle = 'None'; $txt.BackColor = $dlg.BackColor
    $txt.ScrollBars = 'Vertical'
    $txt.Location = New-Object System.Drawing.Point(70, 15); $txt.Size = New-Object System.Drawing.Size(445, 190)
    $txt.Text = ((T $key) + "`r`n`r`n" + (T 'riskFoot'))
    $dlg.Controls.Add($txt)
    $chk = $null
    if ($canRemember) {
        $chk = New-Object System.Windows.Forms.CheckBox
        $chk.AutoSize = $true; $chk.Text = T 'riskRemember'
        $chk.Location = New-Object System.Drawing.Point(70, 212)
        $dlg.Controls.Add($chk)
    }
    $ok = New-Object System.Windows.Forms.Button
    $ok.Text = T 'riskAgree'; $ok.DialogResult = 'OK'
    $ok.Location = New-Object System.Drawing.Point(70, 248); $ok.Size = New-Object System.Drawing.Size(280, 36)
    $no = New-Object System.Windows.Forms.Button
    $no.Text = T 'riskCancel'; $no.DialogResult = 'Cancel'
    $no.Location = New-Object System.Drawing.Point(360, 248); $no.Size = New-Object System.Drawing.Size(155, 36)
    $dlg.Controls.Add($ok); $dlg.Controls.Add($no)
    $dlg.AcceptButton = $no; $dlg.CancelButton = $no
    $res = $dlg.ShowDialog($form)
    $agreed = ($res -eq 'OK')
    if ($agreed -and $chk -and $chk.Checked) { $script:riskOk[$key] = $true }
    $dlg.Dispose()
    return $agreed
}

# ---- Learn where GameLoop keeps its settings (read-only: registry values + small settings files) ----
$skipPath = 'log|cache|crash|temp|report|TGBDownloader|AOW_Rootfs|AppWorking|ProgramData\\TxGameAssistant|\.obb|\.vdi|\.vmdk|\.img'
$script:snap = $null
$script:learn = New-Object System.Collections.ArrayList
function LL($m) { [void]$script:learn.Add("$m"); Log $m }
function Short($v) { if ($v.Length -gt 90) { return $v.Substring(0, 90) + '...' } else { return $v } }

function Get-RegSnap {
    $h = @{}
    foreach ($p in 'HKCU:\Software\Tencent','HKLM:\SOFTWARE\Tencent','HKLM:\SOFTWARE\WOW6432Node\Tencent') {
        if (-not (Test-Path $p)) { continue }
        $keys = @(Get-Item $p -ErrorAction SilentlyContinue) + @(Get-ChildItem $p -Recurse -ErrorAction SilentlyContinue)
        foreach ($k in $keys) {
            if ($k.Name -match 'Beacon') { continue }
            foreach ($n in $k.GetValueNames()) {
                if ($n -match 'token|guid|machineid|openid|abtest|Last_Sid') { continue }
                try {
                    $v = $k.GetValue($n)
                    if ($v -is [byte[]]) { $v = [BitConverter]::ToString($v) } elseif ($v -is [string[]]) { $v = $v -join ';' }
                    $h["$($k.Name)|$n"] = ("[{0}] {1}" -f $k.GetValueKind($n), $v)
                } catch {}
            }
        }
    }
    return $h
}

function Get-LearnRoots {
    $roots = @("$env:LOCALAPPDATA\Tencent", "$env:APPDATA\Tencent", "$env:ProgramData\Tencent")
    $gl = Find-GameLoopRoot; if ($gl) { $roots += $gl }
    return $roots
}

function Get-FileSnap {
    $h = @{}
    foreach ($r in (Get-LearnRoots)) {
        if (-not (Test-Path $r)) { continue }
        $files = @(Get-ChildItem $r -Recurse -File -Depth 3 -ErrorAction SilentlyContinue |
            Where-Object { $_.Length -le 256KB -and $_.Extension -match '^\.(ini|json|cfg|conf|xml|txt|config)$' -and $_.FullName.Substring($r.Length) -notmatch $skipPath } |
            Select-Object -First 400)
        foreach ($f in $files) { try { $h[$f.FullName] = [System.IO.File]::ReadAllText($f.FullName) } catch {} }
    }
    return $h
}

$btnSnap.Add_Click({
    $form.Cursor = 'WaitCursor'
    try { $script:snap = @{ Reg = (Get-RegSnap); Files = (Get-FileSnap) } } finally { $form.Cursor = 'Default' }
    Log (T 'lrnTaken')
})

$btnDiff.Add_Click({
    if (-not $script:snap) { Log (T 'lrnNoSnap'); return }
    $form.Cursor = 'WaitCursor'
    try {
        $script:learn.Clear(); $found = 0
        LL (T 'lrnHdr')
        $now = Get-RegSnap
        foreach ($k in $now.Keys) {
            if (-not $script:snap.Reg.ContainsKey($k)) { LL ("[reg+] {0} = {1}" -f $k, (Short $now[$k])); $found++ }
            elseif ($script:snap.Reg[$k] -ne $now[$k]) { LL ("[reg~] {0} : {1} -> {2}" -f $k, (Short $script:snap.Reg[$k]), (Short $now[$k])); $found++ }
        }
        foreach ($k in $script:snap.Reg.Keys) { if (-not $now.ContainsKey($k)) { LL "[reg-] $k"; $found++ } }
        $nowFiles = Get-FileSnap
        foreach ($p in $nowFiles.Keys) {
            $old = $script:snap.Files[$p]
            if ($null -eq $old) { LL "[file+] $p"; $found++ }
            elseif ($old -ne $nowFiles[$p]) {
                LL "[file~] $p"; $found++
                $d = @(Compare-Object ($old -split "`r?`n") ($nowFiles[$p] -split "`r?`n") |
                       Where-Object { "$($_.InputObject)" -notmatch 'token|passw|secret|openid|ticket|cookie' } | Select-Object -First 40)
                foreach ($x in $d) {
                    $sign = if ($x.SideIndicator -eq '=>') { '+' } else { '-' }
                    LL ("    {0} {1}" -f $sign, (Short "$($x.InputObject)"))
                }
            }
        }
        if ($found -eq 0) { Log (T 'lrnNone') }
        else {
            $path = Join-Path ([Environment]::GetFolderPath('Desktop')) ("EG_GHOSTS_learn_" + (Get-Date -Format 'yyyyMMdd_HHmm') + ".txt")
            Set-Content -Path $path -Value ($script:learn -join "`r`n") -Encoding UTF8
            Log (T 'learnSaved' $path)
        }
    } finally { $form.Cursor = 'Default' }
})

# ---- Block / allow GameLoop auto-update (Windows Firewall, reversible) ----
$fwPrefix = 'EG_GHOSTS_BlockUpdate'
function Find-UpdaterExes {
    $root = Find-GameLoopRoot
    if (-not $root) { return @() }
    return @(Get-ChildItem $root -Recurse -Depth 6 -Filter *.exe -ErrorAction SilentlyContinue |
             Where-Object { $_.Name -match 'update|upgrade' -and $_.FullName -notmatch 'AOW_Rootfs|AppWorking' })
}
$btnBlockUpd.Add_Click({
    $files = @(Find-UpdaterExes)
    if ($files.Count -eq 0) { Log (T 'updNone'); return }
    if (-not (Confirm-Risk 'riskUpd')) { return }
    if (-not (Ensure-RestorePoint)) { return }
    foreach ($f in $files) {
        $name = "$fwPrefix - $($f.FullName)"
        try {
            if (-not (Get-NetFirewallRule -DisplayName $name -ErrorAction SilentlyContinue)) {
                New-NetFirewallRule -DisplayName $name -Direction Outbound -Program $f.FullName -Action Block -Profile Any -ErrorAction Stop | Out-Null
            }
            Log (T 'updBlocked' $f.FullName)
        } catch { Log (T 'updFail'); return }
    }
})
$btnAllowUpd.Add_Click({
    $r = @(Get-NetFirewallRule -DisplayName "$fwPrefix*" -ErrorAction SilentlyContinue)
    if ($r.Count -eq 0) { Log (T 'updNoRules'); return }
    try { $r | Remove-NetFirewallRule -ErrorAction Stop; Log (T 'updAllowed' $r.Count) } catch { Log (T 'updFail') }
})

# ---- Save / restore GameLoop settings (never touches games or game data) ----
$setBackupRoot = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'EG_GHOSTS_SettingsBackups'
$settingRoots = @(
    @{ Id = 'LOCAL';   Path = "$env:LOCALAPPDATA\Tencent" },
    @{ Id = 'ROAMING'; Path = "$env:APPDATA\Tencent" }
)
function Test-GLRunning { return (@(Get-Process -Name $emuProcs -ErrorAction SilentlyContinue).Count -gt 0) }

$btnSetBackup.Add_Click({
    $dest = Join-Path $setBackupRoot (Get-Date -Format 'yyyyMMdd_HHmmss')
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    $regFile = Join-Path $dest 'hkcu_MobileGamePC.reg'
    & reg.exe export 'HKCU\Software\Tencent\MobileGamePC' $regFile /y 2>&1 | Out-Null
    $nReg = if (Test-Path $regFile) { 1 } else { 0 }
    $nFiles = 0
    foreach ($r in $settingRoots) {
        if (-not (Test-Path $r.Path)) { continue }
        $files = @(Get-ChildItem $r.Path -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Length -le 512KB -and $_.Extension -match '^\.(ini|json|cfg|conf|xml|config)$' -and $_.FullName.Substring($r.Path.Length) -notmatch $skipPath })
        foreach ($f in $files) {
            $rel = $f.FullName.Substring($r.Path.Length).TrimStart('\')
            $to = Join-Path (Join-Path $dest "files\$($r.Id)") $rel
            New-Item -ItemType Directory -Force -Path (Split-Path $to -Parent) | Out-Null
            Copy-Item $f.FullName $to -Force -ErrorAction SilentlyContinue
            if (Test-Path $to) { $nFiles++ }
        }
    }
    Log (T 'setBackedUp' $dest $nReg $nFiles)
})

$btnSetRestore.Add_Click({
    if (Test-GLRunning) { Log (T 'setRunning'); return }
    $last = Get-ChildItem $setBackupRoot -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if (-not $last) { Log (T 'setNoBackup'); return }
    if ([System.Windows.Forms.MessageBox]::Show((T 'setAsk' $last.Name), (T 'title'), 'YesNo', 'Question') -ne 'Yes') { return }
    if (-not (Ensure-RestorePoint)) { return }
    $regFile = Join-Path $last.FullName 'hkcu_MobileGamePC.reg'
    if (Test-Path $regFile) { & reg.exe import $regFile 2>&1 | Out-Null }
    foreach ($r in $settingRoots) {
        $src = Join-Path $last.FullName "files\$($r.Id)"
        if (-not (Test-Path $src)) { continue }
        foreach ($f in @(Get-ChildItem $src -Recurse -File -ErrorAction SilentlyContinue)) {
            $rel = $f.FullName.Substring($src.Length).TrimStart('\')
            $to = Join-Path $r.Path $rel
            New-Item -ItemType Directory -Force -Path (Split-Path $to -Parent) | Out-Null
            Copy-Item $f.FullName $to -Force -ErrorAction SilentlyContinue
        }
    }
    Log (T 'setRestored' $last.Name)
})

# advanced (off by default)
$chkAdv.Add_CheckedChanged({ $btnSav.Enabled = $chkAdv.Checked })
$btnSav.Add_Click({
    if (-not (Ensure-Adb)) { return }
    if (Test-GameRunning) { Log (T 'gameRunning'); return }
    $d = New-Object System.Windows.Forms.OpenFileDialog
    $d.Filter = 'sav files|*.sav|All files|*.*'
    if ($d.ShowDialog() -ne 'OK') { return }
    if (-not (Confirm-Risk 'riskSav' $false)) { return }
    $dest = Join-Path $backupRoot ("before_sav_" + (Get-Date -Format 'yyyyMMdd_HHmmss'))
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Adb pull "$(Save-Dir)/SaveGames/Active.sav" $dest | ForEach-Object { Log $_ }
    Adb push $d.FileName "$(Save-Dir)/SaveGames/Active.sav" | ForEach-Object { Log $_ }
    Log (T 'savDone' $dest)
})

# ---- Startup programs: scan / disable (checked) / restore (reversible, mirrors Task Manager) ----
$startBackup = Join-Path $env:APPDATA 'EG_GHOSTS_startup_backup.json'
$script:startItems = @{}
function Get-StartupApprovedKey($runKeyPath) {
    if ($runKeyPath -match '^HKLM') { $base = 'HKLM:\SOFTWARE' } else { $base = 'HKCU:\SOFTWARE' }
    if ($runKeyPath -match 'WOW6432Node') { $base = "$base\WOW6432Node" }
    return "$base\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
}
$btnStartList.Add_Click({
    $list2.Items.Clear(); $script:startItems = @{}
    foreach ($it in @(Get-CimInstance Win32_StartupCommand -ErrorAction SilentlyContinue)) {
        $loc = "$($it.Location)"
        $kind = if ($loc -match 'Startup Folder') { 'folder' } else { 'registry' }
        $key = $null
        if ($kind -eq 'registry') {
            $key = if ($loc -match '^HKLM') { "HKLM:\$($loc -replace '^HKLM\\','')" } else { "HKCU:\$($loc -replace '^HKCU\\','')" }
        }
        $t = "{0}  -  {1}" -f $it.Name, $it.Command
        [void]$list2.Items.Add($t, $false)
        $script:startItems[$t] = @{ Name = $it.Name; Kind = $kind; Key = $key; Path = $it.Location }
    }
})
$btnStartDisable.Add_Click({
    $sel = @($list2.CheckedItems)
    if ($sel.Count -eq 0) { Log (T 'startNone'); return }
    $backup = @()
    if (Test-Path $startBackup) { try { $backup = @(Get-Content $startBackup -Raw | ConvertFrom-Json) } catch { $backup = @() } }
    $n = 0
    foreach ($t in $sel) {
        $it = $script:startItems["$t"]
        if (-not $it) { continue }
        if ($it.Kind -eq 'registry') {
            $ak = Get-StartupApprovedKey $it.Key
            try {
                if (-not (Test-Path $ak)) { New-Item -Path $ak -Force | Out-Null }
                $val = New-Object byte[] 12; $val[0] = 3
                Set-ItemProperty -Path $ak -Name $it.Name -Value $val -Type Binary -Force
                $backup += @{ Name = $it.Name; Kind = 'registry'; Key = $ak }
                $n++
            } catch {}
        } else {
            try {
                $lnk = Get-ChildItem -Path @(
                    [Environment]::GetFolderPath('Startup'), [Environment]::GetFolderPath('CommonStartup')
                ) -Filter "$($it.Name)*.lnk" -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($lnk) {
                    New-Item -ItemType Directory -Force -Path $startBackupDir | Out-Null
                    $dest = Join-Path $startBackupDir $lnk.Name
                    Move-Item $lnk.FullName $dest -Force
                    $backup += @{ Name = $it.Name; Kind = 'folder'; From = $dest; To = $lnk.FullName }
                    $n++
                }
            } catch {}
        }
    }
    Set-Content -Path $startBackup -Value ($backup | ConvertTo-Json -Depth 4)
    Log (T 'startDisabled' $n)
    $btnStartList.PerformClick()
})
$btnStartRestore.Add_Click({
    if (-not (Test-Path $startBackup)) { Log (T 'startNoBackup'); return }
    $backup = @(); try { $backup = @(Get-Content $startBackup -Raw | ConvertFrom-Json) } catch {}
    if ($backup.Count -eq 0) { Log (T 'startNoBackup'); return }
    $n = 0
    foreach ($b in $backup) {
        if ($b.Kind -eq 'registry') {
            try {
                $val = New-Object byte[] 12; $val[0] = 2
                Set-ItemProperty -Path $b.Key -Name $b.Name -Value $val -Type Binary -Force
                $n++
            } catch {}
        } else {
            try { if (Test-Path $b.From) { Move-Item $b.From $b.To -Force; $n++ } } catch {}
        }
    }
    Remove-Item $startBackup -Force -ErrorAction SilentlyContinue
    Log (T 'startRestored' $n)
    $btnStartList.PerformClick()
})

# ================= GameLoop > Status =================
function Show-GLStatus {
    $form.Cursor = 'WaitCursor'
    try {
        $i = Get-Info
        $L = New-Object System.Collections.ArrayList
        $root = Find-GameLoopRoot
        $adbp = if ($script:adb) { $script:adb } else { Find-Adb }
        [void]$L.Add(("{0}: {1}" -f (T 'stFolder'), $(if ($root) { $root } else { '-' })))
        [void]$L.Add(("{0}: {1}" -f (T 'stRunning'), $(if (Test-GLRunning) { T 'stYes' } else { T 'stNo' })))
        [void]$L.Add(("ADB: {0}" -f $(if ($adbp) { $adbp } else { '-' })))
        [void]$L.Add('')
        [void]$L.Add((T 'tReady'))
        $plan = (powercfg /getactivescheme) -join ' '
        $checks = @(
            @{ ok = $i.Virt;                    t = (T 'rVirt') },
            @{ ok = ($i.RamGB -ge 7.5);         t = (T 'rRam') },
            @{ ok = ($i.Threads -ge 4);         t = (T 'rCpu') },
            @{ ok = ($i.SysDisk -eq 'SSD');     t = (T 'rSsd') },
            @{ ok = $i.DedicatedGpu;            t = (T 'rGpu') },
            @{ ok = ($i.SysFreeGB -ge 20);      t = (T 'rSpace') },
            @{ ok = ($plan -match '8c5e7fda|e9a42b02'); t = (T 'rPower') }
        )
        $good = 0
        foreach ($c in $checks) { if ($c.ok) { $good++ }; [void]$L.Add(("{0} {1}" -f (Mark $c.ok), $c.t)) }
        [void]$L.Add(("[i] " + (T 'rFree' $i.FreeGB)))
        [void]$L.Add(("=> {0}/{1}" -f $good, $checks.Count))
        $txtGlStatus.Text = ($L -join "`r`n")
    } finally { $form.Cursor = 'Default' }
}
$btnGlCheck.Add_Click({ Show-GLStatus })
$btnOvGl.Add_Click({
    $cmbTarget.SelectedIndex = 0
    if (-not $script:ov) { Start-Overlay }
})

# ================= Windows section =================

# ---- Smooth gameplay: process priority + per-app GPU preference + Game Bar DVR off (all reversible) ----
function Get-EmuExePaths {
    return @(Get-Process -Name $emuProcs -ErrorAction SilentlyContinue | ForEach-Object { $_.Path } | Where-Object { $_ } | Select-Object -Unique)
}
$btnSmooth.Add_Click({
    $procs = @(Get-Process -Name $emuProcs -ErrorAction SilentlyContinue)
    if ($procs.Count -eq 0) { Log (T 'emuNotRunning'); return }
    if (-not (Ensure-RestorePoint)) { return }
    foreach ($p in $procs) { try { $p.PriorityClass = 'High' } catch {} }
    $gk = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreference'
    if (-not (Test-Path $gk)) { New-Item -Path $gk -Force | Out-Null }
    foreach ($e in (Get-EmuExePaths)) { try { Set-ItemProperty -Path $gk -Name $e -Value 'GpuPreference=2;' -Type String -Force } catch {} }
    try {
        $k1 = 'HKCU:\System\GameConfigStore'; if (-not (Test-Path $k1)) { New-Item -Path $k1 -Force | Out-Null }
        Set-ItemProperty -Path $k1 -Name 'GameDVR_Enabled' -Value 0 -Type DWord
        $k2 = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; if (-not (Test-Path $k2)) { New-Item -Path $k2 -Force | Out-Null }
        Set-ItemProperty -Path $k2 -Name 'AppCaptureEnabled' -Value 0 -Type DWord
    } catch {}
    Log (T 'smoothDone' $procs.Count)
})
$btnSmoothUndo.Add_Click({
    $gk = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreference'
    foreach ($e in (Get-EmuExePaths)) { Remove-ItemProperty -Path $gk -Name $e -ErrorAction SilentlyContinue }
    try {
        Set-ItemProperty -Path 'HKCU:\System\GameConfigStore' -Name 'GameDVR_Enabled' -Value 1 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' -Name 'AppCaptureEnabled' -Value 1 -Type DWord -ErrorAction SilentlyContinue
    } catch {}
    Log (T 'smoothUndone')
})

# ---- Version, update check (manual, safe), Desktop shortcut ----
$ToolVersion = '1.0.0'
# Replace these two with your own GitHub repo once created (see chat for the one-time steps):
$updateVersionUrl = ''   # e.g. 'https://raw.githubusercontent.com/USERNAME/REPO/main/version.txt'
$updateReleaseUrl = ''   # e.g. 'https://github.com/USERNAME/REPO/releases/latest'

$btnCheckUpdate.Add_Click({
    if (-not $updateVersionUrl) { Log (T 'updSetupNeeded'); return }
    try {
        $latest = (Invoke-WebRequest -Uri $updateVersionUrl -UseBasicParsing -TimeoutSec 8).Content.Trim()
        if ([version]$latest -gt [version]$ToolVersion) {
            Log (T 'updAvail' $latest $ToolVersion)
            if ($updateReleaseUrl) { Start-Process $updateReleaseUrl }
        } else { Log (T 'updLatest' $ToolVersion) }
    } catch { Log (T 'updCheckFail') }
})

$btnShortcut.Add_Click({
    try {
        $ws = New-Object -ComObject WScript.Shell
        $lnk = $ws.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'EG GHOSTS.lnk'))
        $bat = Join-Path $here 'Run_EG_GHOSTS.bat'
        $lnk.TargetPath = $bat
        $lnk.WorkingDirectory = $here
        $lnk.IconLocation = 'imageres.dll,109'
        $lnk.Description = 'EG GHOSTS'
        $lnk.Save()
        Log (T 'shortcutDone')
    } catch { Log (T 'shortcutFail') }
})

# ---- Fix Chrome "blocked by your organization" (removes leftover management policy) ----
$btnChromeFix.Add_Click({
    if (-not (Ensure-RestorePoint)) { return }
    if ([System.Windows.Forms.MessageBox]::Show((T 'chromeAsk'), (T 'title'), 'YesNo', 'Warning') -ne 'Yes') { return }
    $targets = @('HKLM:\SOFTWARE\Policies\Google\Chrome', 'HKCU:\SOFTWARE\Policies\Google\Chrome')
    $bdir = Join-Path $backupRoot ("chrome_policy_" + (Get-Date -Format 'yyyyMMdd_HHmmss'))
    New-Item -ItemType Directory -Force -Path $bdir | Out-Null
    $found = 0
    foreach ($t in $targets) {
        if (Test-Path $t) {
            $found++
            $regRoot = $t -replace '^HKLM:', 'HKEY_LOCAL_MACHINE' -replace '^HKCU:', 'HKEY_CURRENT_USER'
            $file = Join-Path $bdir (($t -replace '[:\\]', '_') + '.reg')
            & reg.exe export $regRoot $file /y 2>&1 | Out-Null
            Remove-Item -Path $t -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    if ($found -gt 0) { gpupdate /force 2>&1 | Out-Null; Log (T 'chromeDone' $bdir) } else { Log (T 'chromeNone') }
})

# ---- Undo all reversible optimizations at once ----
$btnRevertAll.Add_Click({
    powercfg /setactive SCHEME_BALANCED 2>&1 | Out-Null
    try {
        $k = 'HKCU:\Software\Microsoft\GameBar'
        if (Test-Path $k) { Set-ItemProperty -Path $k -Name 'AutoGameModeEnabled' -Value 0 -Type DWord -ErrorAction SilentlyContinue }
    } catch {}
    $gk = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreference'
    foreach ($e in (Get-EmuExePaths)) { Remove-ItemProperty -Path $gk -Name $e -ErrorAction SilentlyContinue }
    try {
        Set-ItemProperty -Path 'HKCU:\System\GameConfigStore' -Name 'GameDVR_Enabled' -Value 1 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' -Name 'AppCaptureEnabled' -Value 1 -Type DWord -ErrorAction SilentlyContinue
    } catch {}
    $r = @(Get-NetFirewallRule -DisplayName "$fwPrefix*" -ErrorAction SilentlyContinue)
    if ($r.Count -gt 0) { $r | Remove-NetFirewallRule -ErrorAction SilentlyContinue }
    $exPaths = Get-DefExcludePaths
    try { foreach ($p in $exPaths) { Remove-MpPreference -ExclusionPath $p -ErrorAction SilentlyContinue } } catch {}
    if ($script:ov) { Stop-Overlay }
    Log (T 'revertDone')
})

# ---- One-click prepare for gaming / revert ----
$btnPrep.Add_Click({
    if (-not (Ensure-RestorePoint)) { return }
    powercfg /setactive SCHEME_MIN 2>&1 | Out-Null
    Log (T 'powerSet')
    try {
        $k = 'HKCU:\Software\Microsoft\GameBar'
        if (-not (Test-Path $k)) { New-Item -Path $k -Force | Out-Null }
        Set-ItemProperty -Path $k -Name 'AutoGameModeEnabled' -Value 1 -Type DWord
        Set-ItemProperty -Path $k -Name 'AllowAutoGameMode' -Value 1 -Type DWord
        Log (T 'gameModeOn')
    } catch { Log $_.Exception.Message }
    $btnList.PerformClick()
    if (-not $script:ov) { Start-Overlay }
    Log (T 'prepDone')
})
$btnUnprep.Add_Click({
    powercfg /setactive SCHEME_BALANCED 2>&1 | Out-Null
    Log (T 'balancedSet')
    try {
        $k = 'HKCU:\Software\Microsoft\GameBar'
        if (Test-Path $k) { Set-ItemProperty -Path $k -Name 'AutoGameModeEnabled' -Value 0 -Type DWord -ErrorAction SilentlyContinue }
        Log (T 'gameModeOff')
    } catch {}
    if ($script:ov) { Stop-Overlay; Log (T 'oStopped') }
    Log (T 'unprepDone')
})

# ---- Defender exclusions for game/emulator folders (reversible; not a full disable) ----
function Get-DefExcludePaths {
    $p = New-Object System.Collections.ArrayList
    [void]$p.Add($here)
    $gl = Find-GameLoopRoot
    if ($gl) { [void]$p.Add($gl) }
    return $p
}
$btnDefExclude.Add_Click({
    if (-not (Confirm-Risk 'riskDefExclude')) { return }
    $paths = Get-DefExcludePaths
    try {
        foreach ($p in $paths) { Add-MpPreference -ExclusionPath $p -ErrorAction Stop }
        Log (T 'defExcluded' ($paths -join '; '))
        if ($paths.Count -eq 1) { Log (T 'defNoneToExclude') }
    } catch { Log (T 'defFail') }
})
$btnDefUnexclude.Add_Click({
    $paths = Get-DefExcludePaths
    try {
        $cur = @((Get-MpPreference -ErrorAction Stop).ExclusionPath)
        $toRemove = @($cur | Where-Object { $paths -contains $_ })
        if ($toRemove.Count -eq 0) { Log (T 'defNoExclusions'); return }
        foreach ($p in $toRemove) { Remove-MpPreference -ExclusionPath $p -ErrorAction SilentlyContinue }
        Log (T 'defUnexcluded' $toRemove.Count)
    } catch { Log (T 'defFail') }
})
$btnDefOpen.Add_Click({
    try { Start-Process 'windowsdefender:' } catch { try { Start-Process 'ms-settings:windowsdefender' } catch { Log (T 'defOpenFail') } }
})

# ---- Windows restore point before system changes ----
$script:rpDone = $false
function New-RestorePoint {
    $desc = "EG GHOSTS - " + (Get-Date -Format 'yyyy-MM-dd HH:mm')
    for ($try = 1; $try -le 2; $try++) {
        $w = $null
        try {
            Checkpoint-Computer -Description $desc -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop -WarningVariable w -WarningAction SilentlyContinue
            if ("$w" -match '1440') { return 'recent' }
            return 'ok'
        } catch {
            if ($try -eq 1) {
                $ask = [System.Windows.Forms.MessageBox]::Show((T 'rpEnableAsk'), (T 'title'), 'YesNo', 'Question')
                if ($ask -eq 'Yes') {
                    try { Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction Stop; continue } catch { return 'fail' }
                }
            }
            return 'fail'
        }
    }
    return 'fail'
}

function Ensure-RestorePoint {
    if (-not $chkRP.Checked -or $script:rpDone) { return $true }
    Log (T 'rpCreating')
    $form.Cursor = 'WaitCursor'
    try { $r = New-RestorePoint } finally { $form.Cursor = 'Default' }
    if ($r -eq 'ok')     { Log (T 'rpOk');     $script:rpDone = $true; return $true }
    if ($r -eq 'recent') { Log (T 'rpRecent'); $script:rpDone = $true; return $true }
    Log (T 'rpFail')
    $go = [System.Windows.Forms.MessageBox]::Show((T 'rpContinue'), (T 'title'), 'YesNo', 'Warning', 'Button2')
    if ($go -eq 'Yes') { $script:rpDone = $true; return $true }
    return $false
}

$btnRPNow.Add_Click({
    Log (T 'rpCreating')
    $form.Cursor = 'WaitCursor'
    try { $r = New-RestorePoint } finally { $form.Cursor = 'Default' }
    if ($r -eq 'ok')         { Log (T 'rpOk');     $script:rpDone = $true }
    elseif ($r -eq 'recent') { Log (T 'rpRecent'); $script:rpDone = $true }
    else                     { Log (T 'rpFail') }
})
$btnRPOpen.Add_Click({ try { Start-Process rstrui.exe } catch { Log $_.Exception.Message } })

function Get-TempSizeMB {
    $t = 0.0
    foreach ($p in @($env:TEMP, "$env:SystemRoot\Temp")) {
        if (Test-Path $p) {
            $s = (Get-ChildItem $p -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
            $t += [double]$s
        }
    }
    return ($t / 1MB)
}

$btnWClean.Add_Click({
    Log (T 'cleaning')
    $mb = Get-TempSizeMB
    if ([System.Windows.Forms.MessageBox]::Show((T 'previewAsk' $mb), (T 'title'), 'YesNo', 'Question') -ne 'Yes') { return }
    foreach ($p in @($env:TEMP, "$env:SystemRoot\Temp")) {
        if (Test-Path $p) { Get-ChildItem $p -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue }
    }
    Log (T 'cleanedWin')
})

$btnWPerf.Add_Click({
    if (-not (Ensure-RestorePoint)) { return }
    powercfg /setactive SCHEME_MIN 2>&1 | Out-Null
    Log (T 'powerSet')
    Log (T 'startupHdr')
    Get-CimInstance Win32_StartupCommand | ForEach-Object { Log "  - $($_.Name)" }
    Start-Process taskmgr
})

$btnWBal.Add_Click({
    if (-not (Ensure-RestorePoint)) { return }
    powercfg /setactive SCHEME_BALANCED 2>&1 | Out-Null
    Log (T 'balancedSet')
})

$btnWGame.Add_Click({
    if (-not (Ensure-RestorePoint)) { return }
    try {
        $k = 'HKCU:\Software\Microsoft\GameBar'
        if (-not (Test-Path $k)) { New-Item -Path $k -Force | Out-Null }
        Set-ItemProperty -Path $k -Name 'AutoGameModeEnabled' -Value 1 -Type DWord
        Set-ItemProperty -Path $k -Name 'AllowAutoGameMode' -Value 1 -Type DWord
        Log (T 'gameModeOn')
    } catch { Log $_.Exception.Message }
})

$btnKill.Add_Click({
    $hung = Get-Process | Where-Object { $_.MainWindowHandle -ne 0 -and -not $_.Responding }
    if (-not $hung) { Log (T 'noFrozen'); return }
    foreach ($p in $hung) {
        if ($protected -contains $p.ProcessName.ToLower()) { continue }
        Log (T 'closing' $p.ProcessName); Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
    }
})

$script:procMap = @{}
$btnList.Add_Click({
    $list.Items.Clear(); $script:procMap = @{}
    Get-Process | Where-Object { $protected -notcontains $_.ProcessName.ToLower() } |
        Sort-Object WorkingSet64 -Descending | Select-Object -First 15 | ForEach-Object {
            $t = "{0}  (PID {1})  -  {2:N0} MB" -f $_.ProcessName, $_.Id, ($_.WorkingSet64 / 1MB)
            [void]$list.Items.Add($t, $false); $script:procMap[$t] = $_.Id
        }
})

$btnCloseSel.Add_Click({
    $sel = @($list.CheckedItems)
    if ($sel.Count -eq 0) { Log (T 'noneChecked'); return }
    foreach ($t in $sel) {
        $id = $script:procMap["$t"]
        if ($id) { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue; Log (T 'closedSel' "$t") }
    }
    $btnList.PerformClick()
})

# ================= Overlay section (temp + FPS) =================
$overlaySrc = @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Windows.Forms;

public class OverlayForm : Form {
    public Label Lbl;
    public OverlayForm() {
        FormBorderStyle = FormBorderStyle.None;
        ShowInTaskbar = false;
        TopMost = true;
        StartPosition = FormStartPosition.Manual;
        BackColor = Color.Black;
        Opacity = 0.75;
        AutoSize = true;
        AutoSizeMode = AutoSizeMode.GrowAndShrink;
        Lbl = new Label();
        Lbl.AutoSize = true;
        Lbl.ForeColor = Color.Lime;
        Lbl.BackColor = Color.Black;
        Lbl.Font = new Font("Consolas", 11f, FontStyle.Bold);
        Lbl.Padding = new Padding(6);
        Controls.Add(Lbl);
    }
    protected override bool ShowWithoutActivation { get { return true; } }
    protected override CreateParams CreateParams {
        get {
            CreateParams cp = base.CreateParams;
            cp.ExStyle |= 0x08000000 | 0x00000080 | 0x00000020;
            return cp;
        }
    }
}

public class FpsCounter {
    Process p;
    Dictionary<string, long> counts = new Dictionary<string, long>();
    object lk = new object();
    DateTime last = DateTime.UtcNow;
    public string Target = "";
    public string BestApp = "";
    public double BestFps = 0;
    static string[] skip = new string[] { "dwm.exe", "explorer.exe", "presentmon", "searchhost.exe", "shellexperiencehost.exe",
        "startmenuexperiencehost.exe", "textinputhost.exe", "applicationframehost.exe", "powershell.exe" };

    public bool Start(string exe, string args) {
        try {
            ProcessStartInfo si = new ProcessStartInfo(exe, args);
            si.UseShellExecute = false;
            si.RedirectStandardOutput = true;
            si.CreateNoWindow = true;
            p = new Process();
            p.StartInfo = si;
            p.OutputDataReceived += OnLine;
            p.Start();
            p.BeginOutputReadLine();
            return true;
        } catch { return false; }
    }
    void OnLine(object s, DataReceivedEventArgs e) {
        if (e.Data == null) return;
        int i = e.Data.IndexOf(',');
        if (i <= 0) return;
        string app = e.Data.Substring(0, i);
        if (app == "Application") return;
        string low = app.ToLowerInvariant();
        if (Target.Length > 0) { if (low != Target.ToLowerInvariant()) return; }
        else { foreach (string k in skip) { if (low.StartsWith(k)) return; } }
        lock (lk) { long c; counts.TryGetValue(app, out c); counts[app] = c + 1; }
    }
    public void Update() {
        lock (lk) {
            double dt = (DateTime.UtcNow - last).TotalSeconds;
            if (dt < 0.5) return;
            string best = ""; double bf = 0;
            foreach (KeyValuePair<string, long> kv in counts) {
                double f = kv.Value / dt;
                if (f > bf) { bf = f; best = kv.Key; }
            }
            BestApp = best; BestFps = bf;
            counts.Clear(); last = DateTime.UtcNow;
        }
    }
    public void Stop() { try { if (p != null && !p.HasExited) p.Kill(); } catch { } }
}
'@

$script:ov = $null; $script:fps = $null; $script:ovTimer = $null; $script:pcCpu = $null; $script:nvsmi = $null; $script:tAlerted = $false

function Refresh-Targets {
    $cmbTarget.Items.Clear()
    [void]$cmbTarget.Items.Add((T 'oAuto'))
    $names = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } |
               ForEach-Object { $_.ProcessName + '.exe' }) + @('AndroidEmulatorEx.exe','aow_exe.exe')
    foreach ($n in ($names | Sort-Object -Unique)) { [void]$cmbTarget.Items.Add($n) }
    $cmbTarget.SelectedIndex = 0
}
$btnTRefresh.Add_Click({ Refresh-Targets })

function Get-CpuTemp {
    try {
        $c = (Get-Counter '\Thermal Zone Information(*)\Temperature' -ErrorAction Stop).CounterSamples
        $k = ($c | Measure-Object CookedValue -Maximum).Maximum
        if ($k -gt 200) { return [math]::Round($k - 273.15) }
    } catch {}
    try {
        $z = Get-CimInstance -Namespace root/wmi -ClassName MSAcpi_ThermalZoneTemperature -ErrorAction Stop | Select-Object -First 1
        $t = [math]::Round($z.CurrentTemperature / 10 - 273.15)
        if ($t -gt 0 -and $t -lt 150) { return $t }
    } catch {}
    return $null
}

function Get-GpuInfo {
    $r = @{ Temp = $null; Util = $null }
    if ($null -eq $script:nvsmi) {
        $c = Get-Command nvidia-smi -ErrorAction SilentlyContinue
        $alt = "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe"
        $script:nvsmi = if ($c) { $c.Source } elseif (Test-Path $alt) { $alt } else { '' }
    }
    if ($script:nvsmi) {
        try {
            $o = (& $script:nvsmi --query-gpu=temperature.gpu,utilization.gpu --format=csv,noheader,nounits 2>$null | Select-Object -First 1)
            $p = "$o" -split ','
            $r.Temp = [int]$p[0].Trim(); $r.Util = [int]$p[1].Trim()
        } catch {}
    } else {
        try {
            $s = (Get-Counter '\GPU Engine(*engtype_3D)\Utilization Percentage' -ErrorAction Stop).CounterSamples
            $u = ($s | Measure-Object CookedValue -Sum).Sum
            $r.Util = [math]::Min(100, [math]::Round($u))
        } catch {}
    }
    return $r
}

function Place-Overlay {
    $wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea; $m = 10
    $w = $script:ov.Width; $h = $script:ov.Height
    switch ($cmbCorner.SelectedIndex) {
        0 { $x = $wa.Left + $m;      $y = $wa.Top + $m }
        1 { $x = $wa.Right - $w - $m; $y = $wa.Top + $m }
        2 { $x = $wa.Left + $m;      $y = $wa.Bottom - $h - $m }
        default { $x = $wa.Right - $w - $m; $y = $wa.Bottom - $h - $m }
    }
    $script:ov.Location = New-Object System.Drawing.Point($x, $y)
}

function Update-Overlay {
    if (-not $script:ov) { return }
    try {
        $deg = [string][char]0x00B0
        $cpu = [math]::Round($script:pcCpu.NextValue())
        $ct  = Get-CpuTemp
        $g   = Get-GpuInfo
        $os  = Get-CimInstance Win32_OperatingSystem
        $ramPct = [math]::Round(100 - ($os.FreePhysicalMemory / $os.TotalVisibleMemorySize * 100))
        $ctx = if ($null -ne $ct) { "$ct${deg}C" } else { 'n/a' }
        $gtx = if ($null -ne $g.Temp) { "$($g.Temp)${deg}C" } else { 'n/a' }
        $gut = if ($null -ne $g.Util) { "$($g.Util)%" } else { 'n/a' }
        $lines = @("CPU $cpu%  $ctx", "GPU $gut  $gtx", "RAM $ramPct%")
        if ($chkTAlert.Checked) {
            $thr = 85; [void][int]::TryParse($txtTThr.Text, [ref]$thr)
            $hot = (($null -ne $ct -and $ct -ge $thr) -or ($null -ne $g.Temp -and $g.Temp -ge $thr))
            if ($hot) {
                $script:ov.Lbl.ForeColor = [System.Drawing.Color]::Red
                if (-not $script:tAlerted) {
                    $script:tAlerted = $true
                    $hv = [math]::Max(($(if ($null -ne $ct) { $ct } else { 0 })), ($(if ($null -ne $g.Temp) { $g.Temp } else { 0 })))
                    Log (T 'tAlertFired' $hv $thr)
                    try { [System.Media.SystemSounds]::Exclamation.Play() } catch {}
                }
            } else { $script:ov.Lbl.ForeColor = [System.Drawing.Color]::Lime; $script:tAlerted = $false }
        } else { $script:ov.Lbl.ForeColor = [System.Drawing.Color]::Lime }
        if ($script:fps) {
            $script:fps.Update()
            if ($script:fps.BestFps -gt 0) { $lines += ("FPS {0:N0}  ({1})" -f $script:fps.BestFps, $script:fps.BestApp) }
            else { $lines += 'FPS --' }
        }
        if ($script:logFile) {
            $fv = ''; $fa = ''
            if ($script:fps -and $script:fps.BestFps -gt 0) { $fv = [math]::Round($script:fps.BestFps); $fa = $script:fps.BestApp }
            $row = "{0},{1},{2},{3},{4},{5},{6},{7}" -f (Get-Date -Format 'HH:mm:ss'), $cpu, $ct, $g.Util, $g.Temp, $ramPct, $fv, $fa
            Add-Content -Path $script:logFile -Value $row
        }
        $script:ov.Lbl.Text = ($lines -join "`n")
        Place-Overlay
    } catch {}
}

function Stop-Overlay {
    if ($script:ovTimer) { $script:ovTimer.Stop(); $script:ovTimer.Dispose(); $script:ovTimer = $null }
    if ($script:fps) { $script:fps.Stop(); $script:fps = $null }
    if ($script:ov) { $script:ov.Close(); $script:ov.Dispose(); $script:ov = $null }
    $script:logFile = $null
    $btnMon.Text = T 'oStart'
}

function Start-Overlay {
    if (-not ('OverlayForm' -as [type])) {
        Add-Type -TypeDefinition $overlaySrc -ReferencedAssemblies System.Windows.Forms, System.Drawing
    }
    $script:pcCpu = New-Object System.Diagnostics.PerformanceCounter('Processor', '% Processor Time', '_Total')
    [void]$script:pcCpu.NextValue()
    $script:ov = New-Object OverlayForm
    $script:ov.Lbl.Text = '...'
    $script:ov.Show()
    if ($chkFps.Checked -and (Confirm-Risk 'riskFps')) {
        $pm = Get-ChildItem $here -Filter 'PresentMon*.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $pm) { Log (T 'oNoPM') }
        else {
            $help = ''
            try { $help = ((& $pm.FullName --help 2>&1) | Out-String) } catch {}
            $pmArgs = if ($help -match '--output_stdout|--process_name') { '--output_stdout --stop_existing_session' } else { '-output_stdout -stop_existing_session' }
            $fc = New-Object FpsCounter
            $tg = $cmbTarget.Text.Trim()
            if ($cmbTarget.SelectedIndex -gt 0 -or ($tg -and $tg -ne (T 'oAuto'))) { $fc.Target = $tg }
            if ($fc.Start($pm.FullName, $pmArgs)) { $script:fps = $fc } else { Log (T 'oPmFail') }
        }
    }
    $script:logFile = $null
    $script:tAlerted = $false
    if ($chkLog.Checked) {
        if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Force -Path $logDir | Out-Null }
        $script:logFile = Join-Path $logDir ("overlay_" + (Get-Date -Format 'yyyyMMdd_HHmmss') + ".csv")
        Set-Content -Path $script:logFile -Value 'time,cpu_pct,cpu_temp_c,gpu_pct,gpu_temp_c,ram_pct,fps,app' -Encoding UTF8
        Log (T 'oLogOn' $script:logFile)
    }
    $script:ovTimer = New-Object System.Windows.Forms.Timer
    $script:ovTimer.Interval = 3000
    $script:ovTimer.Add_Tick({ Update-Overlay })
    $script:ovTimer.Start()
    $btnMon.Text = T 'oStop'
    Update-Overlay
    Log (T 'oStarted')
}

$btnMon.Add_Click({
    if ($script:ov) { Stop-Overlay; Log (T 'oStopped') } else { Start-Overlay }
})
$form.Add_FormClosing({ Stop-Overlay })

# ================= System info tab =================
function Show-Info {
    $form.Cursor = 'WaitCursor'
    try { $txtInfo.Text = Format-Info (Collect-Info) } finally { $form.Cursor = 'Default' }
}
$btnRefresh.Add_Click({ Show-Info })
$tabs.Add_SelectedIndexChanged({ if ($tabs.SelectedTab -eq $tabInfo -and -not $txtInfo.Text) { Show-Info } })

# ================= Full health test =================
$script:report = New-Object System.Collections.ArrayList
function Out-T($m) {
    $txtTest.AppendText("$m`r`n"); [void]$script:report.Add("$m")
    [System.Windows.Forms.Application]::DoEvents()
}
function Mark($ok) { if ($ok) { '[OK]' } else { '[!!]' } }
function Get-Verdict($mbps) { if ($mbps -ge 1000) { T 'spExc' } elseif ($mbps -ge 300) { T 'spGood' } else { T 'spSlow' } }
function Count-Events($filter) {
    try { return @(Get-WinEvent -FilterHashtable $filter -MaxEvents 500 -ErrorAction Stop).Count } catch { return 0 }
}

function Run-Test {
    $btnTest.Enabled = $false; $txtTest.Clear(); $script:report.Clear(); $prog.Value = 0
    try {
        Out-T (T 'tStart'); Out-T ''
        $i = Collect-Info
        Out-T (Format-Info $i); Out-T ''
        $prog.Value = 10

        $benchOk = $true
        try { if (-not ('Bench' -as [type])) { Add-Type -TypeDefinition $benchSrc } }
        catch { $benchOk = $false; Out-T ("Benchmark engine error: " + $_.Exception.Message) }

        if ($benchOk) {
            $s = [Bench]::Single(3000)
            Out-T ("{0}: {1:N0}" -f (T 'tCpu1'), $s); $prog.Value = 30
            $m = [Bench]::Multi(3000, [int]$i.Threads)
            Out-T ("{0}: {1:N0}  (x{2:N1})" -f (T 'tCpuM'), $m, ($m / $s)); $prog.Value = 50
            $mem = [Bench]::Mem(128)
            Out-T ("{0}: {1:N1} GB/s" -f (T 'tMem'), $mem); $prog.Value = 60
            if ($i.SysFreeGB -gt 2) {
                $r = [Bench]::Disk((Join-Path $env:TEMP 'gltool_disk.tmp'), 512)
                Out-T ("{0}: {1:N0} MB/s  [{2}]" -f (T 'tDiskW'), $r[0], (Get-Verdict $r[0]))
                Out-T ("{0}: {1:N0} MB/s  [{2}]" -f (T 'tDiskR'), $r[1], (Get-Verdict $r[1]))
            } else { Out-T (T 'tDiskSkip') }
            $script:lastBench = @{ Single = $s; Multi = $m; Mem = $mem; DiskW = $(if ($i.SysFreeGB -gt 2) { $r[0] } else { $null }); DiskR = $(if ($i.SysFreeGB -gt 2) { $r[1] } else { $null }) }
        }
        $prog.Value = 75

        try {
            $pr = Test-Connection 8.8.8.8 -Count 4 -ErrorAction Stop
            $avg = ($pr | ForEach-Object { if ($null -ne $_.ResponseTime) { $_.ResponseTime } else { $_.Latency } } | Measure-Object -Average).Average
            Out-T ("{0}: {1:N0} ms" -f (T 'tPing'), $avg)
        } catch { Out-T (T 'tPingFail') }
        $prog.Value = 85

        Out-T ''; Out-T (T 'tHealth')
        foreach ($h in $i.DiskHealth) { Out-T ("{0} {1}: {2}" -f (Mark ($h -match 'Healthy')), (T 'tDiskHealth'), $h) }
        if ($null -ne $i.BatWear) { Out-T ("{0} {1}: {2}%" -f (Mark ($i.BatWear -lt 40)), (T 'tBatWear'), $i.BatWear) }
        $since = (Get-Date).AddDays(-7)
        $errs  = Count-Events @{ LogName = 'System'; Level = 1,2; StartTime = $since }
        $whea  = Count-Events @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-WHEA-Logger'; StartTime = $since }
        $crash = Count-Events @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-Kernel-Power'; Id = 41; StartTime = $since }
        Out-T ("{0} {1}: {2}" -f (Mark ($errs -le 30)), (T 'tErrors'), $errs)
        Out-T ("{0} {1}: {2}" -f (Mark ($whea -eq 0)), (T 'tWhea'), $whea)
        Out-T ("{0} {1}: {2}" -f (Mark ($crash -eq 0)), (T 'tCrash'), $crash)
        $prog.Value = 95

        Out-T ''; Out-T (T 'tReady')
        $plan = (powercfg /getactivescheme) -join ' '
        $checks = @(
            @{ ok = $i.Virt;                    t = (T 'rVirt') },
            @{ ok = ($i.RamGB -ge 7.5);         t = (T 'rRam') },
            @{ ok = ($i.Threads -ge 4);         t = (T 'rCpu') },
            @{ ok = ($i.SysDisk -eq 'SSD');     t = (T 'rSsd') },
            @{ ok = $i.DedicatedGpu;            t = (T 'rGpu') },
            @{ ok = ($i.SysFreeGB -ge 20);      t = (T 'rSpace') },
            @{ ok = ($plan -match '8c5e7fda|e9a42b02'); t = (T 'rPower') }
        )
        $good = 0
        foreach ($c in $checks) { if ($c.ok) { $good++ }; Out-T ("{0} {1}" -f (Mark $c.ok), $c.t) }
        Out-T ("[i] " + (T 'rFree' $i.FreeGB))
        Out-T ("=> {0}/{1}" -f $good, $checks.Count)
        if ($script:benchBaseline -and $script:lastBench) {
            Out-T ''; Out-T (T 'benchCompareHdr')
            $b = $script:benchBaseline; $c = $script:lastBench
            function _d($old, $new) { if (-not $old -or -not $new -or $old -eq 0) { return '' }; $p = (($new - $old) / $old) * 100; return (" ({0}{1:N0}%)" -f $(if ($p -ge 0) { '+' } else { '' }), $p) }
            Out-T ((T 'tCpu1') + ": {0:N0} -> {1:N0}{2}" -f $b.Single, $c.Single, (_d $b.Single $c.Single))
            Out-T ((T 'tCpuM') + ": {0:N0} -> {1:N0}{2}" -f $b.Multi, $c.Multi, (_d $b.Multi $c.Multi))
            Out-T ((T 'tMem') + ": {0:N1} -> {1:N1} GB/s{2}" -f $b.Mem, $c.Mem, (_d $b.Mem $c.Mem))
            if ($b.DiskW -and $c.DiskW) { Out-T ((T 'tDiskW') + ": {0:N0} -> {1:N0} MB/s{2}" -f $b.DiskW, $c.DiskW, (_d $b.DiskW $c.DiskW)) }
        }
        $prog.Value = 100
        Out-T ''; Out-T (T 'tDone')
    } finally { $btnTest.Enabled = $true }
}
$btnTest.Add_Click({ Run-Test })
$script:benchBaseline = $null
$btnBenchSave.Add_Click({
    if (-not $script:lastBench) { Log (T 'benchNone'); return }
    $script:benchBaseline = $script:lastBench
    Log (T 'benchSaved')
})

$btnSave.Add_Click({
    if ($script:report.Count -eq 0) { return }
    $path = Join-Path ([Environment]::GetFolderPath('Desktop')) ("EG_GHOSTS_Report_" + (Get-Date -Format 'yyyyMMdd_HHmm') + ".txt")
    Set-Content -Path $path -Value ($script:report -join "`r`n") -Encoding UTF8
    Log (T 'reportSaved' $path)
})


# ================= Profiles =================
function Get-ProfileNames {
    if (Test-Path $profDir) { return @(Get-ChildItem $profDir -Filter *.json | ForEach-Object { $_.BaseName }) }
    return @()
}
function Refresh-Profiles {
    $cur = $cmbProf.Text
    $cmbProf.Items.Clear()
    foreach ($n in (Get-ProfileNames)) { [void]$cmbProf.Items.Add($n) }
    if ($cur -and $cmbProf.Items.Contains($cur)) { $cmbProf.Text = $cur }
}
function Read-Text($prompt) {
    $f = New-Object System.Windows.Forms.Form
    $f.Text = T 'title'; $f.Size = New-Object System.Drawing.Size(420, 150)
    $f.StartPosition = 'CenterParent'; $f.FormBorderStyle = 'FixedDialog'; $f.MaximizeBox = $false; $f.MinimizeBox = $false
    $f.RightToLeft = $form.RightToLeft
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $prompt; $l.AutoSize = $true; $l.Location = New-Object System.Drawing.Point(10, 12); $f.Controls.Add($l)
    $tb = New-Object System.Windows.Forms.TextBox
    $tb.Location = New-Object System.Drawing.Point(10, 40); $tb.Width = 380; $f.Controls.Add($tb)
    $ok = New-Object System.Windows.Forms.Button
    $ok.Text = 'OK'; $ok.Location = New-Object System.Drawing.Point(10, 72); $ok.DialogResult = 'OK'; $f.Controls.Add($ok)
    $f.AcceptButton = $ok
    if ($f.ShowDialog($form) -eq 'OK') { return $tb.Text.Trim() }
    return ''
}
$btnPSave.Add_Click({
    $name = Read-Text (T 'pName')
    if (-not $name) { return }
    $safe = ($name -replace '[\\/:*?"<>|]', '_')
    if (-not (Test-Path $profDir)) { New-Item -ItemType Directory -Force -Path $profDir | Out-Null }
    $o = @{ pkg = $cmbPkg.Text; port = $txtPort.Text; adb = $script:adb; corner = $cmbCorner.SelectedIndex
            fps = $chkFps.Checked; log = $chkLog.Checked; target = $cmbTarget.Text
            emu = @{ mem = $cmbMem.Text; cores = $cmbCores.Text; res = $cmbRes.Text; dpi = $cmbDpi.Text; render = $cmbRender.Text
                     aa = $cmbAA.Text; gres = $cmbGameRes.Text; quality = $cmbQuality.Text; gpu = $chkGpu.Checked; vsync = $chkVsync.Checked } }
    $o | ConvertTo-Json -Depth 4 | Set-Content -Path (Join-Path $profDir "$safe.json") -Encoding UTF8
    Refresh-Profiles; $cmbProf.Text = $safe
    Log (T 'pSaved' $safe)
})
$btnPLoad.Add_Click({
    $n = $cmbProf.Text
    $f = Join-Path $profDir "$n.json"
    if (-not $n -or -not (Test-Path $f)) { Log (T 'pNone'); return }
    $o = Get-Content $f -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($o.pkg) { $cmbPkg.Text = $o.pkg }
    if ($o.port) { $txtPort.Text = "$($o.port)" }
    if ($o.adb -and (Test-Path $o.adb)) { $script:adb = $o.adb; Set-Content $cfgFile $o.adb }
    if ($null -ne $o.corner -and [int]$o.corner -ge 0) { $cmbCorner.SelectedIndex = [int]$o.corner }
    $chkFps.Checked = [bool]$o.fps; $chkLog.Checked = [bool]$o.log
    if ($o.target) { $cmbTarget.Text = $o.target }
    if ($o.emu) {
        Set-Combo $cmbMem $o.emu.mem; Set-Combo $cmbCores $o.emu.cores; Set-Combo $cmbRes $o.emu.res; Set-Combo $cmbDpi $o.emu.dpi
        Set-Combo $cmbRender $o.emu.render; Set-Combo $cmbAA $o.emu.aa; Set-Combo $cmbGameRes $o.emu.gres; Set-Combo $cmbQuality $o.emu.quality
        $chkGpu.Checked = [bool]$o.emu.gpu; $chkVsync.Checked = [bool]$o.emu.vsync
    }
    Log (T 'pLoaded' $n)
})
$btnPDel.Add_Click({
    $n = $cmbProf.Text
    $f = Join-Path $profDir "$n.json"
    if (-not $n -or -not (Test-Path $f)) { Log (T 'pNone'); return }
    Remove-Item $f -Force
    $cmbProf.Text = ''; Refresh-Profiles
    Log (T 'pDeleted' $n)
})

$btnLogs.Add_Click({
    if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Force -Path $logDir | Out-Null }
    Start-Process $logDir
})


# ================= Language switching & start =================
$script:initLang = $true
$cmbLang.Add_SelectedIndexChanged({
    if ($script:initLang) { return }
    $script:lang = $langCodes[$cmbLang.SelectedIndex]
    try { Set-Content $langFile $script:lang } catch {}
    Apply-Lang
})
if (Test-Path $langFile) {
    $saved = (Get-Content $langFile -Raw).Trim()
    if ($langCodes -contains $saved) { $script:lang = $saved }
}
$cmbLang.SelectedIndex = [array]::IndexOf($langCodes, $script:lang)
$script:initLang = $false
Refresh-Profiles
Apply-Lang
Log (T 'ready')
[void]$form.ShowDialog()
